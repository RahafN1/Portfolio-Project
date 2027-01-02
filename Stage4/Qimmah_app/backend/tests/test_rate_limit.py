"""Rate limits on login and verification codes."""
import pytest

from app import create_app
from app.config import TestConfig
from app.extensions import db, limiter


class LimitedConfig(TestConfig):
    RATELIMIT_ENABLED = True


@pytest.fixture
def client():
    app = create_app(LimitedConfig)
    with app.app_context():
        db.create_all()
        limiter.reset()
        yield app.test_client()
        limiter.reset()
        db.session.remove()
        db.drop_all()
    limiter.enabled = False


def _login(client, identifier, ip="1.1.1.1"):
    return client.post("/api/auth/login",
                       json={"identifier": identifier, "password": "Wrong1234"},
                       headers={"X-Real-IP": ip})


def test_login_blocks_after_ten_wrong_passwords(client):
    for _ in range(10):
        assert _login(client, "a@example.com").status_code == 401
    response = _login(client, "A@example.com ", ip="2.2.2.2")
    assert response.status_code == 429
    assert response.get_json() == {
        "error": "Too many attempts, please try again later"}
    assert _login(client, "b@example.com").status_code == 401


def test_one_device_cannot_try_many_accounts(client):
    for n in range(30):
        assert _login(client, f"user{n}@example.com").status_code == 401
    assert _login(client, "other@example.com").status_code == 429
    assert _login(client, "other@example.com", ip="3.3.3.3").status_code == 401


def test_code_requests_are_limited_per_email(client):
    def ask(ip):
        return client.post("/api/auth/forgot-password",
                           json={"email": "nobody@example.com"},
                           headers={"X-Real-IP": ip})

    for _ in range(5):
        assert ask("1.1.1.1").status_code == 200
    assert ask("4.4.4.4").status_code == 429
