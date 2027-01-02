"""Trails added by hikers: only new trails and their photos, nothing else."""
import json

from app.errors import APIError
from app.extensions import db
from app.models.admin import Admin
from app.models.trail import Trail
from app.services.content_filter import check_clean
from app.services.push_service import notify_admins_new_request, notify_new_trail

MAX_TRAIL_IMAGES = 10
# الحقول المسموحة وأطول طول لكل نص
TEXT_FIELDS = {"name": 150, "name_en": 150, "description": 5000,
               "description_en": 5000, "region": 50, "estimated_duration": 50}


def add_hiker_trail(user, body):
    data = {}
    for field, limit in TEXT_FIELDS.items():
        value = body.get(field)
        if not isinstance(value, str) or not value.strip():
            raise APIError(f"{field} is required", 400)
        if len(value.strip()) > limit:
            raise APIError(f"{field} is too long", 400)
        data[field] = check_clean(value.strip())

    added_by = str(body.get("added_by") or "").strip()
    data["added_by"] = check_clean(added_by) if added_by else ""

    distance = body.get("distance")
    if isinstance(distance, bool) or not isinstance(distance, (int, float)) \
            or not 0 < distance < 1000:
        raise APIError("distance must be between 0 and 1000", 400)
    if not body.get("route_coordinates") or not body.get("map_url"):
        raise APIError("route_coordinates and map_url are required", 400)
    data.update(distance=distance, difficulty=body.get("difficulty"),
                map_url=body.get("map_url"),
                route_coordinates=body.get("route_coordinates"))

    status = Trail.APPROVED if user.role == "admin" else Trail.PENDING
    last_id = db.session.query(db.func.max(Trail.id)).scalar() or 0
    trail = Admin.create_trail(data, created_by=user.id, status=status)
    # نفس الاسم ونفس الخط موجود من شخص ثاني
    if user.role != "admin" and trail.created_by != user.id:
        raise APIError("This trail already exists", 409)
    # إعادة المحاولة ترجّع نفس المسار، فما نرسل إشعار مرتين
    if trail.id > last_id and trail.status == Trail.PENDING:
        notify_admins_new_request(trail)
    elif trail.id > last_id:
        notify_new_trail(trail, [user.id])
    return trail


def check_can_add_images(user, trail_id, count):
    trail = db.session.get(Trail, trail_id)
    if trail is None:
        raise APIError("Trail not found", 404)
    if user.role != "admin" and trail.created_by != user.id:
        raise APIError("You can only add photos to your own trails", 403)
    # بعد المراجعة ما يقدر الهايكر يضيف صور ما شافها الأدمن
    if user.role != "admin" and trail.status != Trail.PENDING:
        raise APIError("Photos can only be added while the trail is under review", 403)
    if len(trail.image_list) + count > MAX_TRAIL_IMAGES:
        raise APIError(f"A trail can have at most {MAX_TRAIL_IMAGES} photos", 400)
    return trail


def save_images(trail, urls):
    trail.images = json.dumps(trail.image_list + urls)
    db.session.commit()
    return trail.image_list
