"""Rate limits for login and verification codes (stops password and code guessing).

Counters are kept in memory: they reset when the server restarts, which is
enough for one server instance."""
from flask import request
from flask_limiter.util import get_remote_address


def client_ip():
    """The real client address. Railway's edge sets X-Real-IP itself,
    so the client can't fake it there."""
    return request.headers.get("X-Real-IP") or get_remote_address()


def _field(*names):
    data = request.get_json(silent=True)
    data = data if isinstance(data, dict) else {}
    for name in names:
        value = data.get(name)
        if isinstance(value, str) and value.strip():
            return value.strip().lower()[:255]
    return ""


def account_key():
    """The email or username in the request (falls back to the address)."""
    return "account:" + (_field("identifier", "email") or client_ip())


def login_failed(response):
    """Count only wrong passwords, so normal logins are never limited."""
    return response.status_code == 401
