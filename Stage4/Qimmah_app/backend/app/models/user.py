import hashlib
import re
import secrets
from datetime import datetime, timedelta, timezone

from flask_jwt_extended import create_access_token, create_refresh_token
from werkzeug.security import check_password_hash, generate_password_hash

from app.errors import APIError
from app.extensions import db
from app.services.email_service import send_otp_email
from app.services.content_filter import check_clean

EMAIL_PATTERN = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
NAME_PATTERN = re.compile(r"^[a-zA-Z\u0621-\u063A\u0641-\u0652 ]+$")
USERNAME_PATTERN = re.compile(r"^[a-z][a-z0-9_]{2,29}$")
MIN_PASSWORD_LENGTH = 8
OTP_LIFETIME = timedelta(minutes=10)
OTP_MAX_ATTEMPTS = 5
RESEND_WAIT = timedelta(minutes=1)
MAX_PASSWORD_LENGTH = 128
# Pending registrations are deleted this long after their code expires.
PENDING_LIFETIME = timedelta(hours=1)


def _now():
    """Current UTC time without timezone info (MySQL DATETIME has none)."""
    return datetime.now(timezone.utc).replace(tzinfo=None)


def _text(value):
    """Return the value if it is a string, otherwise an empty string."""
    return value if isinstance(value, str) else ""


class _OtpMixin:
    """Shared OTP logic for User (password reset) and PendingUser (sign up)."""

    def _new_otp(self):
        """Create a new 6-digit code, store only its hash, return the plain code."""
        code = f"{secrets.randbelow(1_000_000):06d}"
        self.otp_code_hash = generate_password_hash(code)
        self.otp_expires_at = _now() + OTP_LIFETIME
        self.otp_attempts = 0
        return code


class PendingUser(_OtpMixin, db.Model):
    """Sign-up waiting for email confirmation. Moved to users only after the OTP."""
    __tablename__ = "pending_users"

    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    username = db.Column(db.String(30), nullable=True)
    email = db.Column(db.String(255), unique=True, nullable=False)
    password = db.Column(db.String(255), nullable=False)
    otp_code_hash = db.Column("otpCodeHash", db.String(255))
    otp_expires_at = db.Column("otpExpiresAt", db.DateTime)
    otp_attempts = db.Column("otpAttempts", db.Integer, nullable=False, default=0)
    privacy_accepted_at = db.Column(db.DateTime, nullable=True)

    def to_dict(self):
        """Same shape as User.to_dict(), so the API response does not change."""
        return {"id": self.id, "name": self.name, "username": self.username,
                "email": self.email, "role": "user",
                "privacy_accepted": self.privacy_accepted_at is not None}

    @classmethod
    def purge_expired(cls):
        """Delete pending sign-ups whose code expired more than PENDING_LIFETIME ago."""
        cutoff = _now() - PENDING_LIFETIME
        cls.query.filter(cls.otp_expires_at < cutoff).delete(synchronize_session=False)
        db.session.commit()


class User(_OtpMixin, db.Model):
    """A registered user (UML: User). Admin inherits from it."""
    __tablename__ = "users"

    # ---------- Attributes ----------
        # ---------- Attributes ----------
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    username = db.Column(db.String(30), unique=True, nullable=True)
    username_changed = db.Column("usernameChanged", db.Boolean, nullable=False,
                                 default=False, server_default=db.false())
    email = db.Column(db.String(255), unique=True, nullable=False)
    password = db.Column(db.String(255), nullable=False)
    role = db.Column(db.Enum("user", "admin"), nullable=False, default="user")
    is_verified = db.Column("isVerified", db.Boolean, nullable=False, default=False)
    otp_code_hash = db.Column("otpCodeHash", db.String(255))
    otp_expires_at = db.Column("otpExpiresAt", db.DateTime)
    otp_attempts = db.Column("otpAttempts", db.Integer, nullable=False, default=0)
    is_suspended = db.Column("isSuspended", db.Boolean, nullable=False, default=False)
    privacy_accepted_at = db.Column(db.DateTime, nullable=True)
    # هايكر: مستخدم عادي + يقدر يضيف مسارات (الأدمن يعطيه الصلاحية)
    can_add_trails = db.Column("canAddTrails", db.Boolean, nullable=False,
                               default=False, server_default=db.false())
    avatar = db.Column(db.String(500), nullable=True)  # "avatar:5" أو رابط صورة

    # UML: Admin inherits from User (the role column says which one)
    __mapper_args__ = {"polymorphic_on": role, "polymorphic_identity": "user"}

    # ---------- Helpers ----------
    def to_dict(self):
        """The user object returned by the API (password and OTP never included)."""
        return {"id": self.id, "name": self.name, "username": self.username,
                "can_change_username": not self.username_changed,
                "email": self.email, "role": self.role,
                "privacy_accepted": self.privacy_accepted_at is not None,
                "avatar": self.avatar,
                "can_add_trails": bool(self.can_add_trails)}

    def create_token(self):
        """JWT valid for 24 hours (set in config.py), with the role inside."""
        return create_access_token(identity=str(self.id),
                                   additional_claims={"role": self.role})
    def password_version(self):
        """Changes with the password, so old refresh tokens stop working."""
        return hashlib.sha256(self.password.encode()).hexdigest()[:16]

    def create_refresh_token(self):
        """JWT valid for 30 days, only usable on /api/auth/refresh."""
        return create_refresh_token(identity=str(self.id),
                                    additional_claims={"pv": self.password_version()})
    
    @staticmethod
    def _clean_email(email):
        return _text(email).strip().lower()

    @staticmethod
    def _generate_username():
        """A free username like user_483920, for accounts that did not pick one."""
        while True:
            username = f"user_{secrets.randbelow(1_000_000):06d}"
            if User.query.filter_by(username=username).first() is None:
                return username

    @classmethod
    def _get_by_email(cls, email):
        user = User.query.filter_by(email=cls._clean_email(email)).first()
        if user is None:
            raise APIError("Account not found", 404)
        return user

    @classmethod
    def _get_pending(cls, email):
        pending = PendingUser.query.filter_by(email=cls._clean_email(email)).first()
        if pending is None:
            raise APIError("Registration not found or expired, please register again", 404)
        return pending

    # ---------- Methods (UML) ----------
    @classmethod
    def register(cls, name, email, password, username=None,
                 privacy_accepted=None):
        """UML: register() — save the sign-up as pending and send a code.
        Nothing is added to the users table until the code is confirmed."""
        name = _text(name).strip()
        email = cls._clean_email(email)
        password = _text(password)
        # Optional for now, so older app versions can still sign up.
        username = _text(username).strip().lower() or None
        if not name:
            raise APIError("Name is required", 400)
        if not NAME_PATTERN.match(name):
            raise APIError("Name can only contain letters", 400)
        check_clean(name)
        if username:
            if not USERNAME_PATTERN.fullmatch(username):
                raise APIError("Username must be 3-30 letters, numbers or _ and start with a letter", 400)
            check_clean(username)
        if not EMAIL_PATTERN.match(email):
            raise APIError("Invalid email", 400)
        cls._validate_password(password)

        PendingUser.purge_expired()

        existing = User.query.filter_by(email=email).first()
        if existing and existing.is_verified:
            raise APIError("Email already registered", 409)
        if username and User.query.filter_by(username=username).first():
            raise APIError("Username already taken", 409)
        if existing:
            # Old unverified row from before pending_users existed.
            db.session.delete(existing)
            db.session.flush()

        pending = PendingUser.query.filter_by(email=email).first()
        if pending is None:
            pending = PendingUser(email=email)
            db.session.add(pending)
        pending.name = name
        pending.username = username
        pending.password = generate_password_hash(password)
        pending.privacy_accepted_at = _now() if privacy_accepted is True else None

        code = pending._new_otp()
        db.session.commit()
        send_otp_email(pending.email, code)
        return pending

    @classmethod
    def verify_email(cls, email, code):
        """UML: verifyEmail() — check the code; on success create the real
        user and return (user, token)."""
        email = cls._clean_email(email)
        if User.query.filter_by(email=email).first():
            raise APIError("Email already verified", 400)

        pending = cls._get_pending(email)
        if pending.otp_attempts >= OTP_MAX_ATTEMPTS:
            raise APIError("Too many wrong attempts, request a new code", 429)
        if not pending.otp_code_hash or _now() > pending.otp_expires_at:
            raise APIError("Code expired, request a new code", 400)
        if not check_password_hash(pending.otp_code_hash, _text(code).strip()):
            pending.otp_attempts += 1
            db.session.commit()
            raise APIError("Wrong verification code", 400)

        if pending.username and User.query.filter_by(username=pending.username).first():
            raise APIError("Username already taken, please register again", 409)

        user = User(name=pending.name, email=pending.email,
                    username=pending.username or cls._generate_username(),
                    password=pending.password, is_verified=True,
                    privacy_accepted_at=pending.privacy_accepted_at)
        db.session.add(user)
        db.session.delete(pending)
        db.session.commit()
        return user, user.create_token()

    @classmethod
    def resend_code(cls, email):
        """UML: resendCode() — new code, at most once per minute."""
        email = cls._clean_email(email)
        if User.query.filter_by(email=email).first():
            raise APIError("Email already verified", 409)

        pending = cls._get_pending(email)
        if pending.otp_expires_at:
            sent_at = pending.otp_expires_at - OTP_LIFETIME
            if _now() < sent_at + RESEND_WAIT:
                raise APIError("Please wait a minute before requesting a new code", 429)
        code = pending._new_otp()
        db.session.commit()
        send_otp_email(pending.email, code)

    @classmethod
    def login(cls, identifier, password):
        """UML: login() — by email or username; on success return (user, token)."""
        identifier = _text(identifier).strip().lower()
        user = None
        if "@" in identifier:  # usernames can't contain @
            user = User.query.filter_by(email=identifier).first()
        elif identifier:
            user = User.query.filter_by(username=identifier).first()
        if user is None or not check_password_hash(user.password, _text(password)):
            raise APIError("Invalid email, username or password", 401)
        if not user.is_verified:
            raise APIError("Email not verified", 403)
        if user.is_suspended:
            raise APIError("Account suspended", 403)
        return user, user.create_token()

    def logout(self):
        """UML: logout() — done in the app: it deletes the JWT from the device.
        The server keeps no session, so there is nothing to do here."""
        return None

    def update_name(self, name):
        """Edit profile — change the user's name (email can't be changed)."""
        name = _text(name).strip()
        if not name:
            raise APIError("Name is required", 400)
        if not NAME_PATTERN.match(name):
            raise APIError("Name can only contain letters", 400)

        self.name = check_clean(name)
        db.session.commit()
        return self

    def change_username(self, username):
        """Change the username. Allowed only once per account."""
        if self.username_changed:
            raise APIError("Username can only be changed once", 403)
        username = _text(username).strip().lower()
        if not USERNAME_PATTERN.fullmatch(username):
            raise APIError("Username must be 3-30 letters, numbers or _ "
                           "and start with a letter", 400)
        if username == self.username:
            raise APIError("This is already your username", 400)
        check_clean(username)
        if User.query.filter_by(username=username).first():
            raise APIError("Username already taken", 409)

        self.username = username
        self.username_changed = True
        db.session.commit()
        return self

    def accept_privacy(self):
        """Save when the user accepted the privacy policy (server time)."""
        self.privacy_accepted_at = _now()
        db.session.commit()
        return self

    def set_preset_avatar(self, number):
        """Use one of the 16 avatars inside the app. Returns the old value."""
        if type(number) is not int or not 1 <= number <= 16:
            raise APIError("avatar must be a number from 1 to 16", 400)
        return self.save_avatar(f"avatar:{number}")

    def save_avatar(self, value):
        """Save the new picture and return the old one (to delete its file)."""
        old = self.avatar
        self.avatar = value
        db.session.commit()
        return old

    # These work once Review, Favorite and CompletedTrail are built.
    def view_favorites(self):
        """UML: viewFavorites()."""
        from app.models import Favorite
        return Favorite.get_user_favorites(self.id)

    def add_favorite(self, trail_id):
        """UML: addFavorite(trailId)."""
        from app.models import Favorite
        return Favorite.add_favorite(self.id, trail_id)

    def remove_favorite(self, trail_id):
        """UML: removeFavorite(trailId)."""
        from app.models import Favorite
        Favorite.remove_favorite(self.id, trail_id)

    def view_my_reviews(self):
        """UML: viewMyReviews() — newest first."""
        from app.models import Review
        return (Review.query.filter_by(user_id=self.id)
                .order_by(Review.created_at.desc()).all())

    def mark_trail_as_completed(self, trail_id):
        """UML: markTrailAsCompleted(trailId)."""
        from app.models import CompletedTrail
        return CompletedTrail.mark_as_completed(self.id, trail_id)

    def view_completed_trails(self):
        """UML: viewCompletedTrails()."""
        from app.models import CompletedTrail
        return CompletedTrail.get_completed_trails(self.id)

    @staticmethod
    def _validate_password(password):
        """Raise APIError(400) if password does not meet strength rules."""
        if len(password) < MIN_PASSWORD_LENGTH:
            raise APIError(f"Password must be at least {MIN_PASSWORD_LENGTH} characters", 400)
        if len(password) > MAX_PASSWORD_LENGTH:
            raise APIError(f"Password must not exceed {MAX_PASSWORD_LENGTH} characters", 400)
        if not any(c.isupper() for c in password):
            raise APIError("Password must contain at least one uppercase letter", 400)
        if not any(c.islower() for c in password):
            raise APIError("Password must contain at least one lowercase letter", 400)
        if not any(c.isdigit() for c in password):
            raise APIError("Password must contain at least one number", 400)

    def change_password(self, current_password, new_password):
        """Change password for an authenticated user after verifying current password."""
        current_password = _text(current_password)
        new_password = _text(new_password)

        if not current_password or not new_password:
            raise APIError("Current password and new password are required", 400)

        if not check_password_hash(self.password, current_password):
            raise APIError("Current password is incorrect", 400)

        User._validate_password(new_password)

        if check_password_hash(self.password, new_password):
            raise APIError("New password must be different from current password", 400)

        self.password = generate_password_hash(new_password)
        db.session.commit()

    @classmethod
    def request_password_reset(cls, email):
        """Send a password-reset OTP if email exists, without revealing account existence."""
        user = User.query.filter_by(email=cls._clean_email(email)).first()
        if user is None:
            return None

        if user.is_suspended:
            raise APIError("Account suspended", 403)

        if user.otp_expires_at:
            sent_at = user.otp_expires_at - OTP_LIFETIME
            if _now() < sent_at + RESEND_WAIT:
                raise APIError("Please wait a minute before requesting a new code", 429)

        code = user._new_otp()
        db.session.commit()
        send_otp_email(user.email, code)
        return user

    @classmethod
    def reset_password(cls, email, code, new_password):
        """Verify OTP code and set a new password meeting strength rules."""
        user = cls._get_by_email(email)
        if user.is_suspended:
            raise APIError("Account suspended", 403)

        if user.otp_attempts >= OTP_MAX_ATTEMPTS:
            raise APIError("Too many wrong attempts, request a new code", 429)

        if not user.otp_code_hash or not user.otp_expires_at or _now() > user.otp_expires_at:
            raise APIError("Code expired, request a new code", 400)

        if not check_password_hash(user.otp_code_hash, _text(code).strip()):
            user.otp_attempts += 1
            db.session.commit()
            raise APIError("Wrong verification code", 400)

        new_password = _text(new_password)
        User._validate_password(new_password)

        user.password = generate_password_hash(new_password)
        user.otp_code_hash = None
        user.otp_expires_at = None
        user.otp_attempts = 0
        db.session.commit()
        return user
