"""Trails module — Stage 3 endpoints.

14. GET /api/trails          🌐  search · filter by region / difficulty · pagination
15. GET /api/trails/{id}     🌐  details + route + start/end points 
"""
from flask import Blueprint, jsonify, request

from app.errors import APIError
from app.models.trail import Trail
from app.services.cloudinary_service import upload_image, validate_review_image
from app.services.hiker_trail_service import (add_hiker_trail, check_can_add_images,
                                              save_images)
from app.services.trail_service import TrailService
from app.utils.decorators import login_required, trail_creator_required

trails_bp = Blueprint("trails", __name__)


@trails_bp.route("", methods=["GET"])
def get_trails():
    """Endpoint 14 — trail list (summary only), open to guests.
    ---
    tags:
      - Trails
    parameters:
      - in: query
        name: search
        type: string
        required: false
        description: Search by trail name
      - in: query
        name: region
        type: string
        required: false
        description: Filter by region
      - in: query
        name: difficulty
        type: string
        required: false
        description: Filter by difficulty
      - in: query
        name: page
        type: integer
        required: false
        default: 1
      - in: query
        name: limit
        type: integer
        required: false
        default: 20
      - in: query
        name: lang
        type: string
        required: false
        default: ar
    responses:
      200:
        description: A list of trails with the total count
    """
    page = request.args.get("page", 1, type=int)
    lang = request.args.get("lang", "ar")
    trails, total = TrailService.find_trails(
        search=request.args.get("search"),
        region=request.args.get("region"),
        difficulty=request.args.get("difficulty"),
        page=page,
        limit=request.args.get("limit", 20, type=int),
    )
    ratings = TrailService.average_ratings(trails)  # استعلام واحد لكل المسارات
    return jsonify({
        "trails": [trail.get_summary(lang, ratings.get(trail.id)) for trail in trails],
        "page": page,
        "total": total,
    }), 200


@trails_bp.route("/<int:trail_id>", methods=["GET"])
def get_trail(trail_id):
    """Endpoint 15 — full trail details (route + start/end points), open to guests.
    ---
    tags:
      - Trails
    parameters:
      - in: path
        name: trail_id
        type: integer
        required: true
        description: The trail's ID
      - in: query
        name: lang
        type: string
        required: false
        default: ar
    responses:
      200:
        description: Full trail details
      404:
        description: Trail not found
    """
    trail = TrailService.get_trail_by_id(trail_id)
    lang = request.args.get("lang", "ar")
    return jsonify(trail.get_details(lang)), 200


# ---------- Hikers: add a trail ----------

@trails_bp.get("/mine")
@login_required
def my_trails(current_user):
    """The trails I added, with their status (pending, approved, rejected).
    ---
    tags:
      - Trails
    security:
      - Bearer: []
    responses:
      200:
        description: My trails, newest first
    """
    lang = request.args.get("lang", "ar")
    trails = (Trail.query.filter_by(created_by=current_user.id)
              .order_by(Trail.id.desc()).all())
    return jsonify({"trails": [{**t.get_details(lang), "status": t.status}
                               for t in trails]}), 200

@trails_bp.post("")
@trail_creator_required
def add_trail(current_user):
    """Add a trail (admins and users with the permission).
    ---
    tags:
      - Trails
    security:
      - Bearer: []
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
    responses:
      201:
        description: Trail created
      400:
        description: Missing or invalid data
      403:
        description: Not allowed
      409:
        description: Trail already exists
    """
    body = request.get_json(silent=True)
    trail = add_hiker_trail(current_user, body if isinstance(body, dict) else {})
    return jsonify({"trail": trail.get_details()}), 201


@trails_bp.post("/<int:trail_id>/images")
@trail_creator_required
def add_trail_images(current_user, trail_id):
    """Upload photos for a trail I added.
    ---
    tags:
      - Trails
    security:
      - Bearer: []
    consumes:
      - multipart/form-data
    parameters:
      - in: path
        name: trail_id
        type: integer
        required: true
      - in: formData
        name: images
        type: file
        required: true
    responses:
      200:
        description: Images uploaded
      400:
        description: Invalid files or too many photos
      403:
        description: Not allowed
      404:
        description: Trail not found
    """
    files = request.files.getlist("images")
    if not files:
        raise APIError("images must be sent as files", 400)
    trail = check_can_add_images(current_user, trail_id, len(files))
    for file in files:
        validate_review_image(file)
    urls = [upload_image(file) for file in files]
    return jsonify({"images": save_images(trail, urls)}), 200
