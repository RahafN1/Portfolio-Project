"""Refresh token: issuing, renewing and revoking."""
from werkzeug.security import generate_password_hash

from app.models.user import User


def _login(client, db):
    db.session.add(User(name="Sara", email="sara@example.com",
                        password=generate_password_hash("Pass1234"),
                        is_verified=True))
    db.session.commit()
    res = client.post("/api/auth/login",
                      json={"email": "sara@example.com", "password": "Pass1234"})
    return res.get_json()


def _bearer(token):
    return {"Authorization": f"Bearer {token}"}


def test_refresh_returns_working_token(client, db):
    data = _login(client, db)
    res = client.post("/api/auth/refresh", headers=_bearer(data["refresh_token"]))
    assert res.status_code == 200
    token = res.get_json()["token"]
    assert client.get("/api/users/me", headers=_bearer(token)).status_code == 200


def test_access_token_cannot_refresh(client, db):
    data = _login(client, db)
    res = client.post("/api/auth/refresh", headers=_bearer(data["token"]))
    assert res.status_code in (401, 422)


def test_refresh_token_cannot_access_api(client, db):
    data = _login(client, db)
    res = client.get("/api/users/me", headers=_bearer(data["refresh_token"]))
    assert res.status_code in (401, 422)


def test_logout_revokes_refresh_token(client, db):
    data = _login(client, db)
    client.post("/api/auth/logout", headers=_bearer(data["token"]),
                json={"refresh_token": data["refresh_token"]})
    res = client.post("/api/auth/refresh", headers=_bearer(data["refresh_token"]))
    assert res.status_code == 401


def test_password_change_revokes_refresh_token(client, db):
    data = _login(client, db)
    client.post("/api/auth/change-password", headers=_bearer(data["token"]),
                json={"current_password": "Pass1234", "new_password": "NewPass5678"})
    res = client.post("/api/auth/refresh", headers=_bearer(data["refresh_token"]))
    assert res.status_code == 401
