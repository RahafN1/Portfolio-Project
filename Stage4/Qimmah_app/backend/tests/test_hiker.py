import io

import pytest

from app.models import Review, User
from tests.test_admin import TRAIL, admin_token, auth  # noqa: F401

ROUTE = {"type": "FeatureCollection", "features": [{
    "type": "Feature", "properties": {},
    "geometry": {"type": "LineString", "coordinates": [[45.0, 26.0], [45.1, 26.1]]}}]}
FORM = {**TRAIL, "name": "مسار الهايكر", "name_en": "Hiker Trail",
        "description": "نبذة", "description_en": "About the trail",
        "route_coordinates": ROUTE, "map_url": "https://maps.app.goo.gl/abc"}


def make_user(app, db, email):
    user = User(name="Sara", email=email, password="x", is_verified=True)
    db.session.add(user)
    db.session.commit()
    return user, user.create_token()


@pytest.fixture
def hiker(app, db):
    user, token = make_user(app, db, "hiker@example.com")
    user.can_add_trails = True
    db.session.commit()
    return user, token


def test_normal_user_cannot_add(client, app, db):
    _, token = make_user(app, db, "normal@example.com")
    assert client.post("/api/trails", json=FORM, headers=auth(token)).status_code == 403
    assert client.post("/api/trails", json=FORM).status_code == 401


def test_admin_grants_and_removes_permission(client, app, db, admin_token):
    user, token = make_user(app, db, "normal@example.com")
    url = f"/api/admin/users/{user.id}/trail-permission"
    on = client.patch(url, json={"can_add_trails": True}, headers=auth(admin_token))
    assert on.get_json()["user"]["can_add_trails"] is True
    assert client.post("/api/trails", json=FORM, headers=auth(token)).status_code == 201
    client.patch(url, json={"can_add_trails": False}, headers=auth(admin_token))
    assert client.post("/api/trails", json=FORM, headers=auth(token)).status_code == 403
    assert client.patch(url, json={"can_add_trails": "yes"},
                        headers=auth(admin_token)).status_code == 400
    assert client.patch(url, json={"can_add_trails": True},
                        headers=auth(token)).status_code == 403


def test_hiker_trail_is_saved_in_both_languages(client, hiker):
    response = client.post("/api/trails", json={**FORM, "is_certified": True,
                                                "images": ["http://x/a.jpg"]},
                           headers=auth(hiker[1]))
    trail = response.get_json()["trail"]
    assert response.status_code == 201
    assert trail["description_ar"] == "نبذة"
    assert trail["description_en"] == "About the trail"
    assert trail["is_certified"] is False and trail["images"] == []


def test_hiker_has_no_other_admin_powers(client, hiker):
    headers = auth(hiker[1])
    assert client.put("/api/admin/trails/1", json={}, headers=headers).status_code == 403
    assert client.delete("/api/admin/trails/1", headers=headers).status_code == 403
    assert client.get("/api/admin/users", headers=headers).status_code == 403


def test_hiker_photos_only_on_own_trail(client, hiker, monkeypatch):
    monkeypatch.setattr("app.routes.trails.upload_image", lambda f: "http://x/n.jpg")
    monkeypatch.setattr("app.routes.trails.validate_review_image", lambda f: None)
    headers = auth(hiker[1])
    trail_id = client.post("/api/trails", json=FORM,
                           headers=headers).get_json()["trail"]["id"]

    def upload(target, count=1):
        files = [(io.BytesIO(b"x"), f"{i}.jpg") for i in range(count)]
        return client.post(f"/api/trails/{target}/images", data={"images": files},
                           headers=headers, content_type="multipart/form-data")

    assert upload(trail_id, 2).get_json()["images"] == ["http://x/n.jpg"] * 2
    assert upload(1).status_code == 403
    assert upload(trail_id, 9).status_code == 400


@pytest.mark.parametrize("field,value", [("description_en", ""), ("distance", 5000),
                                         ("name", 5), ("route_coordinates", None)])
def test_hiker_bad_data(client, hiker, field, value):
    response = client.post("/api/trails", json={**FORM, field: value},
                           headers=auth(hiker[1]))
    assert response.status_code == 400


def test_reviews_show_avatar(client, app, db):
    user, _ = make_user(app, db, "pic@example.com")
    user.avatar = "avatar:3"
    db.session.add(Review(user_id=user.id, trail_id=1, rating=5, comment="رائع"))
    db.session.commit()
    review = client.get("/api/trails/1/reviews").get_json()["reviews"][0]
    assert review["user"]["avatar"] == "avatar:3"


def test_hiker_trail_waits_for_approval(client, hiker, admin_token):
    headers = auth(hiker[1])
    trail_id = client.post("/api/trails", json=FORM,
                           headers=headers).get_json()["trail"]["id"]

    def public_ids():
        return [t["id"] for t in
                client.get("/api/trails?limit=100").get_json()["trails"]]

    assert trail_id not in public_ids()
    assert client.get(f"/api/trails/{trail_id}").status_code == 404
    mine = client.get("/api/trails/mine", headers=headers).get_json()["trails"]
    assert [(t["id"], t["status"]) for t in mine] == [(trail_id, "pending")]

    requests = client.get("/api/admin/trail-requests",
                          headers=auth(admin_token)).get_json()["trails"]
    assert requests[0]["id"] == trail_id and requests[0]["creator_name"] == "Sara"

    url = f"/api/admin/trails/{trail_id}/approve"
    assert client.patch(url, headers=headers).status_code == 403
    assert client.patch(url, headers=auth(admin_token)).status_code == 200
    assert client.patch(url, headers=auth(admin_token)).status_code == 409
    assert trail_id in public_ids()


def test_rejected_trail_stays_hidden_and_can_be_resent(client, hiker, admin_token):
    headers = auth(hiker[1])
    first = client.post("/api/trails", json=FORM,
                        headers=headers).get_json()["trail"]["id"]
    client.patch(f"/api/admin/trails/{first}/reject", headers=auth(admin_token))
    assert client.get(f"/api/trails/{first}").status_code == 404
    again = client.post("/api/trails", json=FORM, headers=headers)
    assert again.status_code == 201 and again.get_json()["trail"]["id"] != first
