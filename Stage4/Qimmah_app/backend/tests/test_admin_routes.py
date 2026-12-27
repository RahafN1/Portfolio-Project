from flask_jwt_extended import create_access_token

from app.extensions import db
from app.models.admin import Admin
from app.models.user import User


def line(*points, source="gps"):
    return {"type": "FeatureCollection", "features": [{
        "type": "Feature", "properties": {"source": source},
        "geometry": {"type": "LineString", "coordinates": [list(p) for p in points]}}]}


ROUTE = line((46.1, 24.1), (46.2, 24.2), (46.3, 24.3))
TRAIL = {"name": "Trail", "description": "d", "region": "الرياض", "difficulty": "easy",
         "distance": 3.5, "estimated_duration": "2", "route_coordinates": ROUTE}


def headers(app, cls=Admin, email="admin@example.com"):
    with app.app_context():
        user = cls(name="A", email=email, password="x", is_verified=True)
        db.session.add(user)
        db.session.commit()
        return {"Authorization": f"Bearer {create_access_token(identity=str(user.id))}"}


def test_create_with_route_keeps_order_and_does_not_duplicate(client, app):
    auth = headers(app)
    first = client.post("/api/admin/trails", json=TRAIL, headers=auth).get_json()["trail"]
    again = client.post("/api/admin/trails", json=TRAIL, headers=auth).get_json()["trail"]
    assert first["id"] == again["id"]
    assert first["route_coordinates"] == ROUTE
    assert first["start_point"] == {"lat": 24.1, "lng": 46.1}
    assert first["end_point"] == {"lat": 24.3, "lng": 46.3}


def test_update_route_saves_distance(client, app):
    auth = headers(app)
    trail = client.post("/api/admin/trails", json=TRAIL, headers=auth).get_json()["trail"]
    url = f"/api/admin/trails/{trail['id']}/route"
    body = {"route_coordinates": line((46, 24), (46.5, 24.5)), "distance": 7.25}
    for _ in range(2):  # sending twice gives the same result
        saved = client.put(url, json=body, headers=auth).get_json()["trail"]
        assert saved["distance"] == 7.25
        assert len(saved["route_coordinates"]["features"][0]["geometry"]["coordinates"]) == 2


def test_bad_points_are_rejected(client, app):
    auth = headers(app)
    for bad in (line((200, 24), (46, 24)), line((46, 91), (46, 24)),
                line(("a", 24), (46, 24)), line((46, 24))):
        data = {**TRAIL, "route_coordinates": bad}
        assert client.post("/api/admin/trails", json=data, headers=auth).status_code == 400


def test_only_admins_can_save_routes(client, app):
    auth = headers(app, User, "user@example.com")
    assert client.post("/api/admin/trails", json=TRAIL, headers=auth).status_code == 403
    assert client.put("/api/admin/trails/1/route", json={}, headers=auth).status_code == 403
    assert client.put("/api/admin/trails/1/route", json={}).status_code == 401
