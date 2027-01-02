import json
import math
import re
from urllib.parse import urlsplit

from app.errors import APIError
from app.extensions import db
from app.models.trail import Trail
from app.models.user import User

DIFFICULTIES = ("easy", "moderate", "hard")
MAX_ROUTE_POINTS = 20000
# الاسم الإنجليزي للمناطق المعروفة (المنطقة الجديدة تبقى بنفس اسمها)
REGION_EN = {
    "الرياض": "Riyadh", "مكة المكرمة": "Makkah", "المدينة المنورة": "Madinah",
    "القصيم": "Al-Qassim", "الشرقية": "Eastern Province", "عسير": "Asir",
    "تبوك": "Tabuk", "حائل": "Hail", "الحدود الشمالية": "Northern Borders",
    "جازان": "Jazan", "نجران": "Najran", "الباحة": "Al-Baha", "الجوف": "Al-Jawf",
}
GOOGLE_HOST = re.compile(r"(www\.|maps\.)?google\.(com|com\.sa)")
REQUIRED_TRAIL_FIELDS = ("name", "description", "region", "difficulty",
                         "distance", "estimated_duration")


class Admin(User):
    """An admin (UML: Admin inherits from User).

    Stored in the same users table, with role = 'admin'.
    """
    __mapper_args__ = {"polymorphic_identity": "admin"}

    # ---------- Helpers ----------
    @staticmethod
    def _get_trail(trail_id):
        """Return the trail or raise 404."""
        trail = db.session.get(Trail, trail_id)
        if trail is None:
            raise APIError("Trail not found", 404)
        return trail

    @staticmethod
    def _validate_route(route):
        """The route must be a GeoJSON FeatureCollection with a LineString.
        Returns the line's coordinates as [[lng, lat], ...]."""
        if isinstance(route, str):
            try:
                route = json.loads(route)
            except ValueError:
                raise APIError("Invalid GeoJSON", 400)
        if not isinstance(route, dict) or route.get("type") != "FeatureCollection":
            raise APIError("Invalid GeoJSON: expected a FeatureCollection", 400)
        """ Validate each feature in the FeatureCollection """
        for feature in route.get("features") or []:
            geometry = (feature or {}).get("geometry") or {}
            coords = geometry.get("coordinates")
            """ Check if the geometry is a LineString and has at least 2 points(start , end) """
            if geometry.get("type") == "LineString" and coords and len(coords) >= 2:
                if len(coords) > MAX_ROUTE_POINTS:
                    raise APIError("The route has too many points", 400)
                if not all(Admin._is_point(point) for point in coords):
                    raise APIError("Invalid GeoJSON: points must be [longitude, latitude]",
                                   400)
                return route, coords
        raise APIError("Invalid GeoJSON: the route must contain a LineString", 400)

    @staticmethod
    def _validate_map_url(url):
        """An https Google Maps link, as copied from the Google Maps app."""
        url = str(url or "").strip()
        try:
            parts = urlsplit(url)
            host = (parts.hostname or "").lower()
        except ValueError:
            raise APIError("map_url must be a Google Maps link", 400)
        is_google = bool(GOOGLE_HOST.fullmatch(host)) and (
            host.startswith("maps.") or parts.path.startswith("/maps"))
        is_short = host == "maps.app.goo.gl" or (
            host == "goo.gl" and parts.path.startswith("/maps"))
        if parts.scheme != "https" or len(url) > 500 or not (is_google or is_short):
            raise APIError("map_url must be a Google Maps link", 400)
        return url

    @staticmethod
    def _is_point(point):
        """A [longitude, latitude] pair (an elevation may follow)."""
        if not isinstance(point, list) or len(point) < 2:
            return False
        lng, lat = point[0], point[1]
        for value in (lng, lat):
            if isinstance(value, bool) or not isinstance(value, (int, float)):
                return False
            if not math.isfinite(value):
                return False
        return -180 <= lng <= 180 and -90 <= lat <= 90

    @classmethod
    def _find_same_trail(cls, trail_data):
        """A trail with the same name and the same line was already saved, for
        example when the app retries an upload whose answer was lost."""
        _, coords = cls._validate_route(trail_data["route_coordinates"])
        name = str(trail_data.get("name") or "").strip()
        # المرفوض ما نعتبره موجود، عشان الهايكر يقدر يرسله من جديد
        for trail in Trail.query.filter(Trail.name == name,
                                        Trail.status != Trail.REJECTED).all():
            if trail.route_coordinates:
                _, saved = cls._validate_route(trail.route_coordinates)
                if saved == coords:
                    return trail
        return None

    @staticmethod
    def _apply_trail_fields(trail, data):
        """Copy the allowed fields from data into the trail, with validation."""
        if "name" in data:
            name = (data["name"] or "").strip()
            if not name:
                raise APIError("name cannot be empty", 400)
            trail.name = name
        if "name_en" in data:
            name_en = str(data["name_en"] or "").strip()
            if not name_en:
                raise APIError("name_en cannot be empty", 400)
            trail.name_en = name_en
        if "map_url" in data:
            trail.map_url = Admin._validate_map_url(data["map_url"])
        if "added_by" in data:
            added_by = str(data["added_by"] or "").strip()
            if len(added_by) > 40:
                raise APIError("added_by is too long", 400)
            trail.added_by = added_by or None
        if "description" in data:
            trail.description = data["description"]
        if "description_en" in data:
            trail.description_en = str(data["description_en"] or "").strip() or None
        if "region" in data:
            region = (data["region"] or "").strip()
            if not region:
                raise APIError("region cannot be empty", 400)
            if len(region) > 50:
                raise APIError("region is too long", 400)
            if region != trail.region or not trail.region_en:
                trail.region_en = REGION_EN.get(region)
            trail.region = region
        if "difficulty" in data:
            if data["difficulty"] not in DIFFICULTIES:
                raise APIError("difficulty must be easy, moderate or hard", 400)
            trail.difficulty = data["difficulty"]
        if "distance" in data:
            try:
                distance = float(data["distance"])
            except (TypeError, ValueError):
                raise APIError("distance must be a number", 400)
            if distance <= 0:
                raise APIError("distance must be greater than 0", 400)
            trail.distance = distance
        if "estimated_duration" in data:
            duration = (data["estimated_duration"] or "").strip()
            if not duration:
                raise APIError("estimated_duration cannot be empty", 400)
            trail.estimated_duration = duration
        if "safety_tips" in data:
            trail.safety_tips = data["safety_tips"]

    @classmethod
    def _set_route(cls, trail, route_coordinates):
        """Save the route and take the start/end points from the line."""
        route, coords = cls._validate_route(route_coordinates)
        trail.route_coordinates = route
        trail.start_longitude, trail.start_latitude = coords[0][0], coords[0][1]
        trail.end_longitude, trail.end_latitude = coords[-1][0], coords[-1][1]

    # ---------- Methods (UML) ----------
    def add_trail(self, trail_data):
        """UML: addTrail(trailData) — create a trail (endpoint 20)."""
        trail = self.create_trail(trail_data)
        # الأدمن أضاف نفس مسار هايكر ينتظر: نعتبره موافقة
        if trail.status != Trail.APPROVED:
            trail.status = Trail.APPROVED
            db.session.commit()
        return trail

    def list_trail_requests(self):
        """Trails from hikers that wait for approval, oldest first."""
        return (db.session.query(Trail, User)
                .outerjoin(User, Trail.created_by == User.id)
                .filter(Trail.status == Trail.PENDING)
                .order_by(Trail.id).all())

    def review_trail_request(self, trail_id, approve):
        """Publish a waiting trail, or reject it."""
        trail = self._get_trail(trail_id)
        if trail.status != Trail.PENDING:
            raise APIError("This trail is not waiting for approval", 409)
        trail.status = Trail.APPROVED if approve else Trail.REJECTED
        db.session.commit()
        return trail

    @classmethod
    def create_trail(cls, trail_data, created_by=None, status=Trail.APPROVED):
        """Shared by admins and hikers."""
        missing = [f for f in REQUIRED_TRAIL_FIELDS if not trail_data.get(f)]
        if missing:
            raise APIError(f"Missing fields: {', '.join(missing)}", 400)

        if trail_data.get("route_coordinates"):
            existing = cls._find_same_trail(trail_data)
            if existing is not None:
                return existing

        trail = Trail(created_by=created_by, status=status)
        cls._apply_trail_fields(trail, trail_data)
        trail.images = json.dumps(trail_data.get("images") or [])
        db.session.add(trail)
        if trail_data.get("route_coordinates"):
            cls._set_route(trail, trail_data["route_coordinates"])
        db.session.commit()
        return trail

    def update_trail(self, trail_id, trail_data):
        """UML: updateTrail(trailId, trailData) — change trail info (endpoint 21)."""
        trail = self._get_trail(trail_id)
        self._apply_trail_fields(trail, trail_data)
        # "images" في التعديل = الصور اللي بقيت بعد حذف الأدمن
        if "images" in trail_data:
            keep = trail_data["images"]
            if not isinstance(keep, list):
                raise APIError("images must be a list", 400)
            trail.images = json.dumps([u for u in trail.image_list if u in keep])
        db.session.commit()
        return trail

    def delete_trail(self, trail_id):
        """UML: deleteTrail(trailId) — its reviews, favorites and completions
        are deleted too (ON DELETE CASCADE). (endpoint 22)"""
        trail = self._get_trail(trail_id)
        # TODO: also delete the trail's photos from Cloudinary
        db.session.delete(trail)
        db.session.commit()

    def upload_trail_images(self, trail_id, images):
        """UML: uploadTrailImages(trailId, images) — add image URLs (endpoint 23).
        The files are uploaded to Cloudinary first; here we save their URLs."""
        trail = self._get_trail(trail_id)
        if not images:
            raise APIError("No images provided", 400)
        trail.images = json.dumps(trail.image_list + list(images))
        db.session.commit()
        return trail.image_list

    def update_trail_route(self, trail_id, route_coordinates, distance=None):
        """UML: updateTrailRoute(trailId, routeCoordinates) (endpoint 24)."""
        trail = self._get_trail(trail_id)
        self._set_route(trail, route_coordinates)
        if distance is not None:
            self._apply_trail_fields(trail, {"distance": distance})
        db.session.commit()
        return trail

    def suspend_user(self, user_id):
        """UML: suspendUser(userId) (endpoint 26)."""
        user = db.session.get(User, user_id)
        if user is None:
            raise APIError("User not found", 404)
        if user.id == self.id:
            raise APIError("You cannot suspend your own account", 400)
        if user.role == "admin":
            raise APIError("Admins cannot be suspended", 400)
        user.is_suspended = True
        db.session.commit()
        return user

    def set_trail_permission(self, user_id, allowed):
        """Give or remove the permission to add trails."""
        if not isinstance(allowed, bool):
            raise APIError("can_add_trails must be true or false", 400)
        user = db.session.get(User, user_id)
        if user is None:
            raise APIError("User not found", 404)
        if user.role == "admin":
            raise APIError("Admins can already add trails", 400)
        user.can_add_trails = allowed
        db.session.commit()
        return user

    def get_stats(self):
        """Dashboard counters (endpoint 27)."""
        from app.models.review import Review
        return {
            "trails": Trail.query.filter_by(status=Trail.APPROVED).count(),
            "reviews": Review.query.count(),
            "users": User.query.filter(User.role == "user").count(),
        }

    def list_users(self, page, limit, search=""):
        """Regular users with their reviews count (endpoint 28)."""
        from sqlalchemy import func
        from app.models.review import Review

        query = User.query.filter(User.role == "user")
        search = search.strip().lstrip("@").lower()
        if search:
            # autoescape: اليوزر فيه _ وما نبيه يصير رمز بحث
            query = query.filter(db.or_(*[
                func.lower(column).contains(search, autoescape=True)
                for column in (User.username, User.name, User.email)]))
        total = query.count()
        users = (query.order_by(User.id.desc())
                 .offset((page - 1) * limit).limit(limit).all())

        counts = dict(
            db.session.query(Review.user_id, func.count(Review.id))
            .group_by(Review.user_id).all()
        )
        data = []
        for user in users:
            item = user.to_dict()
            item["is_suspended"] = user.is_suspended
            item["reviews_count"] = counts.get(user.id, 0)
            data.append(item)
        return data, total

    def list_reviews(self, page, limit, reported_only=False):
        """All reviews with the author and trail names (endpoint 29)."""
        from sqlalchemy import func
        from app.models.review import Review
        from app.models.review_report import ReviewReport

        # عدد البلاغات لكل تقييم: {رقم التقييم: العدد}
        report_counts = dict(
            db.session.query(ReviewReport.review_id, func.count(ReviewReport.id))
            .group_by(ReviewReport.review_id).all()
        )

        query = (
            db.session.query(Review, User, Trail)
            .join(User, Review.user_id == User.id)
            .join(Trail, Review.trail_id == Trail.id)
        )
        # لو الأدمن طلب المبلّغ عنها بس، نخلي التقييمات اللي عليها بلاغ فقط
        if reported_only:
            query = query.filter(Review.id.in_(list(report_counts.keys())))

        total = query.count()
        rows = (
            query.order_by(Review.created_at.desc())
            .offset((page - 1) * limit).limit(limit).all()
        )
        data = []
        for review, user, trail in rows:
            item = review.to_dict()
            item["user"] = {"id": user.id, "name": user.name}
            item["trail"] = {"id": trail.id, "name": trail.name}
            item["reports_count"] = report_counts.get(review.id, 0)
            data.append(item)
        return data, total

    def unsuspend_user(self, user_id):
        """Lift a suspension (endpoint 30)."""
        user = db.session.get(User, user_id)
        if user is None:
            raise APIError("User not found", 404)
        user.is_suspended = False
        db.session.commit()
        return user
    
    def delete_review(self, review_id):
        """UML: deleteReview(reviewId) (endpoint 25)."""
        from app.models.review import Review
        review = db.session.get(Review, review_id)
        if review is None:
            raise APIError("Review not found", 404)
        db.session.delete(review)
        db.session.commit()
