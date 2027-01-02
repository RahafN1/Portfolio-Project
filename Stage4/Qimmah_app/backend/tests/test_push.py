import pytest

from app.models import DeviceToken
from app.services import push_service
from tests.test_admin import admin_token, auth  # noqa: F401
from tests.test_hiker import FORM, hiker, make_user  # noqa: F401

URL = "/api/users/me/device-token"


@pytest.fixture
def sent(monkeypatch):
    calls = []
    monkeypatch.setattr(push_service, "_send",
                        lambda kind, trail, rows: calls.append(
                            (kind, [r.token for r in rows])))
    return calls


def test_token_is_saved_moved_and_removed(client, app, db):
    a, a_token = make_user(app, db, "a@example.com")
    b, b_token = make_user(app, db, "b@example.com")
    assert client.post(URL, json={"token": "t1"}).status_code == 401
    assert client.post(URL, json={}, headers=auth(a_token)).status_code == 400
    client.post(URL, json={"token": "t1", "language": "en"}, headers=auth(a_token))
    client.post(URL, json={"token": "t1"}, headers=auth(b_token))
    assert [(r.user_id, r.language) for r in DeviceToken.query.all()] == [(b.id, "ar")]
    client.post(URL + "/remove", json={"token": "t1"}, headers=auth(a_token))
    assert DeviceToken.query.count() == 1
    client.post(URL + "/remove", json={"token": "t1"}, headers=auth(b_token))
    assert DeviceToken.query.count() == 0


def test_admin_and_hiker_are_notified(client, hiker, admin_token, sent):
    client.post(URL, json={"token": "admin"}, headers=auth(admin_token))
    client.post(URL, json={"token": "hiker"}, headers=auth(hiker[1]))
    trail_id = client.post("/api/trails", json=FORM,
                           headers=auth(hiker[1])).get_json()["trail"]["id"]
    client.post("/api/trails", json=FORM, headers=auth(hiker[1]))  # retry
    client.patch(f"/api/admin/trails/{trail_id}/approve", headers=auth(admin_token))
    assert sent == [("trail_pending", ["admin"]), ("trail_approved", ["hiker"]),
                    ("trail_new", [])]


def test_guests_get_new_trails(client, app, db, hiker, admin_token, sent):
    url = "/api/users/guest-device-token"
    assert client.post(url, json={}).status_code == 400
    assert client.post(url, json={"token": "guest"}).status_code == 200
    client.post(URL, json={"token": "admin"}, headers=auth(admin_token))
    client.post(URL, json={"token": "hiker"}, headers=auth(hiker[1]))
    for _ in range(2):  # the second one is a retry
        client.post("/api/admin/trails", json=FORM, headers=auth(admin_token))
    assert [(kind, sorted(tokens)) for kind, tokens in sent] == [
        ("trail_new", ["guest", "hiker"])]
    # a logged-in device that logs out becomes a guest
    client.post(url, json={"token": "hiker"})
    assert DeviceToken.query.filter_by(token="hiker").one().user_id is None
