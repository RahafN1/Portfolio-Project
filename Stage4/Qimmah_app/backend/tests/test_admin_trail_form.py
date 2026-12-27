from app.extensions import db
from app.models.trail import Trail

from tests.test_admin import TRAIL, admin_token, auth  # noqa: F401

FORM = {**TRAIL, "name": "مسار", "name_en": "Lajab", "region": "عسير",
        "map_url": "https://maps.app.goo.gl/abc123"}


def add(client, token, **changes):
    return client.post("/api/admin/trails", json={**FORM, **changes}, headers=auth(token))


def test_new_fields_are_saved_and_returned(client, admin_token):
    trail = add(client, admin_token).get_json()["trail"]
    assert trail["name_en"] == "Lajab"
    assert trail["region_en"] == "Asir"
    assert trail["map_url"] == FORM["map_url"]
    trails = client.get("/api/trails").get_json()["trails"]
    listed = next(t for t in trails if t["id"] == trail["id"])
    assert listed["map_url"] == FORM["map_url"]


def test_typed_region_is_saved(client, admin_token):
    trail = add(client, admin_token, region="العلا").get_json()["trail"]
    assert trail["region"] == "العلا"
    assert trail["region_en"] == "العلا"


def test_map_link_formats(client, admin_token):
    for url in ("https://www.google.com/maps/place/x/@24.7,46.6,15z",
                "https://maps.google.com/?q=24.7,46.6",
                "https://goo.gl/maps/abc"):
        assert add(client, admin_token, map_url=url).status_code == 201, url
    for url in ("http://maps.app.goo.gl/a", "https://evil.com/maps",
                "https://google.com.evil.com/maps", "https://www.google.com/search?q=x",
                "javascript:alert(1)", "https://[bad", ""):
        assert add(client, admin_token, map_url=url).status_code == 400, url


def test_edit_can_remove_images(client, admin_token):
    trail_id = add(client, admin_token, images=["a.jpg", "b.jpg"]).get_json()["trail"]["id"]
    response = client.put(f"/api/admin/trails/{trail_id}",
                          json={"images": ["b.jpg", "other.jpg"]}, headers=auth(admin_token))
    assert response.status_code == 200
    db.session.expire_all()
    assert db.session.get(Trail, trail_id).image_list == ["b.jpg"]


def test_new_trails_are_not_certified(client, admin_token):
    trail = add(client, admin_token, is_certified=True).get_json()["trail"]
    assert trail["is_certified"] is False


def test_added_by_is_saved_and_can_be_cleared(client, admin_token):
    trail = add(client, admin_token, added_by=" Sara ").get_json()["trail"]
    assert trail["added_by"] == "Sara"
    response = client.put(f"/api/admin/trails/{trail['id']}",
                          json={"added_by": ""}, headers=auth(admin_token))
    assert response.get_json()["trail"]["added_by"] is None
    assert add(client, admin_token, name="ثاني", added_by="x" * 41).status_code == 400
