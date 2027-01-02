"""Users module — Stage 3 endpoints 5-13.

5.  GET    /api/users/me                               🔒  (done)
6.  PUT    /api/users/me                               🔒
7.  GET    /api/users/me/reviews                       🔒  (done)
8.  GET    /api/users/me/favorites                     🔒  (done)
9.  POST   /api/users/me/favorites                     🔒  (done)
10. DELETE /api/users/me/favorites/{trail_id}          🔒  (done)
11. GET    /api/users/me/completed-trails              🔒
12. POST   /api/users/me/completed-trails              🔒
13. DELETE /api/users/me/completed-trails/{trail_id}   🔒

Protect each route with @login_required from app.utils.decorators.
"""
from flask import Blueprint, jsonify, request
from flask_jwt_extended import get_jwt

from app.errors import APIError
from app.extensions import db
from app.models.completed_trail import CompletedTrail
from app.models.favorite import Favorite
from app.models.review import Review
from app.models.token_blocklist import TokenBlocklist
from app.models.trail import Trail
from app.services.cloudinary_service import (
    delete_avatar_image,
    upload_avatar_image,
    validate_review_image,
)
from app.models.device_token import DeviceToken
from app.utils.decorators import login_required

users_bp = Blueprint("users", __name__)


@users_bp.get("/me")
@login_required
def get_current_user(current_user):
    """Endpoint 5 — my profile.
    ---
    tags:
      - Users
    security:
      - Bearer: []
    responses:
      200:
        description: The current user's data
      401:
        description: Missing or expired token
    """
    return jsonify({"user": current_user.to_dict()}), 200


@users_bp.put("/me")
@login_required
def update_current_user(current_user):
    """Endpoint 6 — edit my name (the email can't be changed).
    ---
    tags:
      - Users
    security:
      - Bearer: []
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          properties:
            name:
              type: string
              example: Sarah Hamad
    responses:
      200:
        description: Name updated
      400:
        description: Name is missing or empty
      401:
        description: Missing or expired token
    """
    data = request.get_json(silent=True) or {}
    user = current_user.update_name(data.get("name"))
    return jsonify({"user": user.to_dict()}), 200


@users_bp.put("/me/username")
@login_required
def update_username(current_user):
    """Change my username (only once).
    ---
    tags:
      - Users
    security:
      - Bearer: []
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          properties:
            username:
              type: string
              example: sara_1
    responses:
      200:
        description: Username changed
      400:
        description: Invalid username
      401:
        description: Missing or expired token
      403:
        description: Already changed once
      409:
        description: Username already taken
    """
    data = request.get_json(silent=True) or {}
    user = current_user.change_username(data.get("username"))
    return jsonify({"user": user.to_dict()}), 200


@users_bp.put("/me/privacy")
@login_required
def accept_privacy(current_user):
    """Accept the privacy policy.
    ---
    tags:
      - Users
    security:
      - Bearer: []
    responses:
      200:
        description: Acceptance saved
      401:
        description: Missing or expired token
    """
    user = current_user.accept_privacy()
    return jsonify({"user": user.to_dict()}), 200


# ---------- Profile picture ----------

@users_bp.put("/me/avatar")
@login_required
def choose_avatar(current_user):
    """Use one of the app's 16 avatars.
    ---
    tags:
      - Users
    security:
      - Bearer: []
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          properties:
            avatar:
              type: integer
              example: 5
    responses:
      200:
        description: Picture updated
      400:
        description: avatar must be a number from 1 to 16
      401:
        description: Missing or expired token
    """
    data = request.get_json(silent=True) or {}
    old = current_user.set_preset_avatar(data.get("avatar"))
    delete_avatar_image(old)
    return jsonify({"user": current_user.to_dict()}), 200


@users_bp.post("/me/avatar")
@login_required
def upload_avatar(current_user):
    """Upload a photo as my profile picture.
    ---
    tags:
      - Users
    security:
      - Bearer: []
    consumes:
      - multipart/form-data
    parameters:
      - in: formData
        name: image
        type: file
        required: true
    responses:
      200:
        description: Picture updated
      400:
        description: Missing, not an image, or bigger than 5 MB
      401:
        description: Missing or expired token
      502:
        description: Upload failed
    """
    file = request.files.get("image")
    if file is None:
        raise APIError("image is required", 400)
    validate_review_image(file)

    try:
        url = upload_avatar_image(file)
    except Exception:  # noqa: BLE001
        raise APIError("Could not upload the photo, please try again", 502)

    old = current_user.save_avatar(url)
    delete_avatar_image(old)
    return jsonify({"user": current_user.to_dict()}), 200


# ---------- Reviews (endpoint 7) ----------

@users_bp.get("/me/reviews")
@login_required
def list_my_reviews(current_user):
    """Endpoint 7 — my reviews, newest first.
    ---
    tags:
      - Reviews
    security:
      - Bearer: []
    responses:
      200:
        description: The user's reviews, each with its trail
      401:
        description: Missing or expired token
    """
    rows = (db.session.query(Review, Trail)
            .join(Trail, Review.trail_id == Trail.id)
            .filter(Review.user_id == current_user.id)
            .order_by(Review.created_at.desc(), Review.id.desc())
            .all())

    reviews = []
    for review, trail in rows:
        data = review.to_dict()
        data["trail"] = {"id": trail.id, "name": trail.name}
        reviews.append(data)

    return jsonify({"reviews": reviews, "total": len(reviews)}), 200


# ---------- Favorites (endpoints 8-10) ----------

@users_bp.get("/me/favorites")
@login_required
def list_favorites(current_user):
    """Endpoint 8 — list saved trails, newest first.
    ---
    tags:
      - Favorites
    security:
      - Bearer: []
    responses:
      200:
        description: The user's saved trails
      401:
        description: Missing or expired token
    """
    lang = request.args.get("lang", "ar")
    trails = (Trail.query
              .join(Favorite, Favorite.trail_id == Trail.id)
              .filter(Favorite.user_id == current_user.id)
              .order_by(Favorite.created_at.desc())
              .all())
    return jsonify({"trails": [t.get_summary(lang=lang) for t in trails],
                    "total": len(trails)}), 200


@users_bp.post("/me/favorites")
@login_required
def add_favorite(current_user):
    """Endpoint 9 — save a trail.
    ---
    tags:
      - Favorites
    security:
      - Bearer: []
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          properties:
            trail_id:
              type: integer
              example: 1
    responses:
      201:
        description: Trail added to favorites
      400:
        description: trail_id missing or not an integer
      401:
        description: Missing or expired token
      404:
        description: Trail not found
      409:
        description: Already in favorites
    """
    data = request.get_json(silent=True) or {}
    trail_id = data.get("trail_id")
    if not isinstance(trail_id, int) or isinstance(trail_id, bool):
        raise APIError("trail_id is required and must be an integer", 400)

    favorite = current_user.add_favorite(trail_id)
    return jsonify({
        "message": "Trail added to favorites",
        "trail_id": favorite.trail_id,
        "created_at": favorite.created_at.isoformat() + "Z",
    }), 201


@users_bp.delete("/me/favorites/<int:trail_id>")
@login_required
def remove_favorite(current_user, trail_id):
    """Endpoint 10 — remove a saved trail.
    ---
    tags:
      - Favorites
    security:
      - Bearer: []
    parameters:
      - in: path
        name: trail_id
        type: integer
        required: true
        description: The trail's ID
    responses:
      204:
        description: Removed from favorites
      401:
        description: Missing or expired token
      404:
        description: Trail not in favorites
    """
    current_user.remove_favorite(trail_id)
    return "", 204


# ---------- Completed trails (endpoints 11-13) ----------

@users_bp.get("/me/completed-trails")
@login_required
def list_completed_trails(current_user):
    """Endpoint 11 — completed trails, newest first.
    ---
    tags:
      - Completed Trails
    security:
      - Bearer: []
    responses:
      200:
        description: The user's completed trails
      401:
        description: Missing or expired token
    """
    lang = request.args.get("lang", "ar")
    rows = (db.session.query(Trail, CompletedTrail)
            .join(CompletedTrail, CompletedTrail.trail_id == Trail.id)
            .filter(CompletedTrail.user_id == current_user.id)
            .order_by(CompletedTrail.completed_at.desc())
            .all())

    trails = []
    for trail, completed in rows:
        data = trail.get_summary(lang=lang)
        data["completed_at"] = completed.completed_at.isoformat() + "Z"
        trails.append(data)

    return jsonify({"trails": trails, "total": len(trails)}), 200


@users_bp.post("/me/completed-trails")
@login_required
def mark_trail_completed(current_user):
    """Endpoint 12 — mark a trail as completed.
    ---
    tags:
      - Completed Trails
    security:
      - Bearer: []
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          properties:
            trail_id:
              type: integer
              example: 1
    responses:
      201:
        description: Trail marked as completed
      400:
        description: trail_id missing or not an integer
      401:
        description: Missing or expired token
      404:
        description: Trail not found
      409:
        description: Already marked as completed
    """
    data = request.get_json(silent=True) or {}
    trail_id = data.get("trail_id")
    if not isinstance(trail_id, int) or isinstance(trail_id, bool):
        raise APIError("trail_id is required and must be an integer", 400)

    completed = CompletedTrail.mark_as_completed(current_user.id, trail_id)
    return jsonify({
        "message": "Trail marked as completed",
        "trail_id": completed.trail_id,
        "completed_at": completed.completed_at.isoformat() + "Z",
    }), 201


@users_bp.delete("/me/completed-trails/<int:trail_id>")
@login_required
def remove_completed_trail(current_user, trail_id):
    """Endpoint 13 — remove a trail from the completed list.
    ---
    tags:
      - Completed Trails
    security:
      - Bearer: []
    parameters:
      - in: path
        name: trail_id
        type: integer
        required: true
        description: The trail's ID
    responses:
      204:
        description: Removed from completed trails
      401:
        description: Missing or expired token
      404:
        description: Trail not in completed list
    """
    CompletedTrail.remove_completed_trail(current_user.id, trail_id)
    return "", 204


@users_bp.delete("/me")
@login_required
def delete_current_user(current_user):
    """Delete my account (admin accounts can't be deleted).
    ---
    tags:
      - Users
    security:
      - Bearer: []
    responses:
      200:
        description: Account deleted
      401:
        description: Missing or expired token
      403:
        description: Admin accounts can't be deleted
    """
    if current_user.role == "admin":
        raise APIError("Admin accounts cannot be deleted here", 403)
    avatar = current_user.avatar
    db.session.add(TokenBlocklist(jti=get_jwt()["jti"]))
    db.session.delete(current_user)
    db.session.commit()
    delete_avatar_image(avatar)
    return jsonify({"message": "Account deleted"}), 200


# ---------- Push notification tokens ----------

def _device_token():
    body = request.get_json(silent=True)
    body = body if isinstance(body, dict) else {}
    token = body.get("token")
    if not isinstance(token, str) or not 0 < len(token) <= 512:
        raise APIError("token is required", 400)
    return token, "en" if body.get("language") == "en" else "ar"


@users_bp.post("/me/device-token")
@login_required
def save_device_token(current_user):
    """Save this device's notification token.
    ---
    tags:
      - Users
    security:
      - Bearer: []
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
    responses:
      200:
        description: Saved
      400:
        description: Missing token
    """
    token, language = _device_token()
    row = DeviceToken.query.filter_by(token=token).first()
    if row is None:
        row = DeviceToken(token=token)
        db.session.add(row)
    row.user_id = current_user.id  # the device may have changed accounts
    row.language = language
    db.session.commit()
    return jsonify({"message": "Saved"}), 200


@users_bp.post("/guest-device-token")
def save_guest_device_token():
    """Save the notification token of a device without an account (guest).
    ---
    tags:
      - Users
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
    responses:
      200:
        description: Saved
      400:
        description: Missing token
    """
    token, language = _device_token()
    row = DeviceToken.query.filter_by(token=token).first()
    if row is None:
        row = DeviceToken(token=token)
        db.session.add(row)
    row.user_id = None  # the device has no logged-in user now
    row.language = language
    db.session.commit()
    return jsonify({"message": "Saved"}), 200


@users_bp.post("/me/device-token/remove")
@login_required
def remove_device_token(current_user):
    """Stop notifications for this device (before logout).
    ---
    tags:
      - Users
    security:
      - Bearer: []
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
    responses:
      200:
        description: Removed
      400:
        description: Missing token
    """
    token, _ = _device_token()
    DeviceToken.query.filter_by(token=token, user_id=current_user.id).delete()
    db.session.commit()
    return jsonify({"message": "Removed"}), 200
