import logging
import os
import re

import cloudinary
import cloudinary.uploader

from app.errors import APIError

logger = logging.getLogger(__name__)

cloudinary.config(
    cloud_name=os.getenv("CLOUDINARY_CLOUD_NAME"),
    api_key=os.getenv("CLOUDINARY_API_KEY"),
    api_secret=os.getenv("CLOUDINARY_API_SECRET"),
    secure=True
)

REVIEWS_FOLDER = "qimma/reviews"
MAX_IMAGE_BYTES = 5 * 1024 * 1024  # 5 MB per photo


def upload_image(file):
    result = cloudinary.uploader.upload(file, folder="qimma/trails")
    return result["secure_url"]


# ---------- Review photos ----------

def _is_image(head):
    """Check the file's first bytes (not its name or content-type)."""
    return (
        head.startswith(b"\xff\xd8\xff")                          # JPEG
        or head.startswith(b"\x89PNG\r\n\x1a\n")                  # PNG
        or (head[:4] == b"RIFF" and head[8:12] == b"WEBP")        # WebP
    )


def validate_review_image(file):
    """Raise a 400 unless the file is a JPEG/PNG/WebP image up to 5 MB.

    We read the first bytes instead of trusting the content-type, because the
    mobile app sends photos as application/octet-stream."""
    stream = file.stream
    head = stream.read(12)
    stream.seek(0, os.SEEK_END)
    size = stream.tell()
    stream.seek(0)

    if size == 0 or not _is_image(head):
        raise APIError("Photos must be JPEG, PNG or WebP images", 400)
    if size > MAX_IMAGE_BYTES:
        raise APIError("Each photo must be 5 MB or smaller", 400)


def upload_review_image(file):
    """Upload one (already validated) review photo and return its URL."""
    result = cloudinary.uploader.upload(file, folder=REVIEWS_FOLDER)
    return result["secure_url"]


def _public_id(url):
    """https://res.cloudinary.com/x/image/upload/v123/qimma/reviews/abc.jpg
    -> qimma/reviews/abc   (None if it is not one of our review photos)."""
    if f"/{REVIEWS_FOLDER}/" not in url:
        return None
    match = re.search(r"/upload/(?:v\d+/)?(.+)\.[A-Za-z0-9]+$", url)
    return match.group(1) if match else None


def delete_review_images(urls):
    """Best effort: remove photos from Cloudinary. Never raises, because the
    database is already updated and a leftover file is not worth a 500."""
    for url in urls:
        public_id = _public_id(url)
        if public_id is None:
            continue
        try:
            cloudinary.uploader.destroy(public_id)
        except Exception:  # noqa: BLE001
            logger.warning("Could not delete %s from Cloudinary", public_id)


# ---------- Profile pictures ----------

AVATARS_FOLDER = "qimma/avatars"


def upload_avatar_image(file):
    """Upload one (already validated) profile picture and return its URL."""
    result = cloudinary.uploader.upload(file, folder=AVATARS_FOLDER)
    return result["secure_url"]


def delete_avatar_image(value):
    """Best effort: remove an old profile picture from Cloudinary.
    Does nothing for None or a built-in avatar ("avatar:5")."""
    if not value or f"/{AVATARS_FOLDER}/" not in value:
        return
    match = re.search(r"/upload/(?:v\d+/)?(.+)\.[A-Za-z0-9]+$", value)
    if match is None:
        return
    try:
        cloudinary.uploader.destroy(match.group(1))
    except Exception:  # noqa: BLE001
        logger.warning("Could not delete %s from Cloudinary", match.group(1))