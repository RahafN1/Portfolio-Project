from unittest.mock import patch

USER = {"name": "Sara", "username": "Sara_1", "email": "sara@example.com",
        "password": "Pass1234"}


def sign_up(client, data):
    with patch("app.models.user.send_otp_email") as send:
        response = client.post("/api/auth/register", json=data)
    if response.status_code != 201:
        return response
    code = send.call_args[0][1]
    return client.post("/api/auth/verify-email",
                       json={"email": data["email"], "code": code})


def login(client, identifier):
    return client.post("/api/auth/login",
                       json={"identifier": identifier, "password": "Pass1234"})


def test_login_with_username_or_email(client):
    assert sign_up(client, USER).status_code == 200
    for identifier in ("sara_1", " SARA_1 ", "sara@example.com"):
        assert login(client, identifier).status_code == 200
    assert login(client, "nobody").status_code == 401


def test_username_taken_and_invalid(client):
    sign_up(client, USER)
    other = {**USER, "email": "b@example.com"}
    assert sign_up(client, other).status_code == 409
    assert sign_up(client, {**other, "username": "a@b"}).status_code == 400


def test_old_app_can_still_sign_up(client):
    old = {k: v for k, v in USER.items() if k != "username"}
    assert sign_up(client, old).status_code == 200
    response = client.post("/api/auth/login",
                           json={"email": USER["email"], "password": "Pass1234"})
    assert response.status_code == 200
