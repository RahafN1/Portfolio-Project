from datetime import datetime, timezone

from app.extensions import db


class DeviceToken(db.Model):
    """FCM token of one device, linked to the logged-in user."""
    __tablename__ = "device_tokens"

    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id", ondelete="CASCADE"),
                        nullable=False, index=True)
    token = db.Column(db.String(512), nullable=False, unique=True)
    language = db.Column(db.String(2), nullable=False, default="ar")
    updated_at = db.Column(db.DateTime, nullable=False,
                           default=lambda: datetime.now(timezone.utc),
                           onupdate=lambda: datetime.now(timezone.utc))
