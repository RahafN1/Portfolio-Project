"""Push notifications (FCM). Does nothing until FIREBASE_SERVICE_ACCOUNT is set.
A failed notification never fails the request that caused it."""
import json
import logging
import os

import firebase_admin
from firebase_admin import credentials, messaging

from app.extensions import db
from app.models.device_token import DeviceToken
from app.models.user import User

log = logging.getLogger(__name__)

TEXTS = {
    "trail_pending": {"ar": ("طلب مسار جديد", "{trail} ينتظر موافقتك"),
                      "en": ("New trail request", "{trail} is waiting for approval")},
    "trail_approved": {"ar": ("تم قبول مسارك", "{trail} صار منشور"),
                       "en": ("Trail approved", "{trail} is now published")},
    "trail_rejected": {"ar": ("لم يتم قبول مسارك", "تم رفض {trail}"),
                       "en": ("Trail not approved", "{trail} was rejected")},
    "trail_new": {"ar": ("مسار جديد", "{trail} صار متاح، شوفه"),
                  "en": ("New trail", "{trail} is now available")},
}


def _firebase_app():
    raw = os.environ.get("FIREBASE_SERVICE_ACCOUNT")
    if not raw:
        return None
    try:
        return firebase_admin.get_app()
    except ValueError:
        return firebase_admin.initialize_app(credentials.Certificate(json.loads(raw)))


def _send(kind, trail, rows):
    app = _firebase_app()
    if app is None or not rows:
        return
    stale = []
    for language in ("ar", "en"):
        group = [r for r in rows if r.language == language]
        name = (trail.name_en if language == "en" else None) or trail.name
        title, body = TEXTS[kind][language]
        for start in range(0, len(group), 500):
            batch = group[start:start + 500]
            message = messaging.MulticastMessage(
                tokens=[r.token for r in batch],
                notification=messaging.Notification(title=title,
                                                    body=body.format(trail=name)),
                data={"type": kind, "trail_id": str(trail.id)},
                apns=messaging.APNSConfig(payload=messaging.APNSPayload(
                    aps=messaging.Aps(sound="default"))),
            )
            result = messaging.send_each_for_multicast(message, app=app)
            stale += [row for row, r in zip(batch, result.responses)
                      if isinstance(r.exception, (messaging.UnregisteredError,
                                                  messaging.SenderIdMismatchError))]
    if stale:
        for row in stale:
            db.session.delete(row)
        db.session.commit()


def _tokens(*filters):
    return (db.session.query(DeviceToken).join(User, User.id == DeviceToken.user_id)
            .filter(User.is_suspended.is_(False), *filters).all())


def notify_admins_new_request(trail):
    try:
        _send("trail_pending", trail, _tokens(User.role == "admin"))
    except Exception:
        log.exception("Push notification failed")


def notify_creator_reviewed(trail, approved):
    try:
        if trail.created_by:
            kind = "trail_approved" if approved else "trail_rejected"
            _send(kind, trail, _tokens(User.id == trail.created_by))
    except Exception:
        log.exception("Push notification failed")


def notify_new_trail(trail, skip_user_ids=()):
    """Everyone, guests included. skip_user_ids: who already knows about it."""
    try:
        skip = [i for i in skip_user_ids if i is not None]
        rows = (db.session.query(DeviceToken)
                .outerjoin(User, User.id == DeviceToken.user_id)
                .filter(db.or_(
                    DeviceToken.user_id.is_(None),
                    db.and_(User.is_suspended.is_(False), User.id.notin_(skip))))
                .all())
        _send("trail_new", trail, rows)
    except Exception:
        log.exception("Push notification failed")
