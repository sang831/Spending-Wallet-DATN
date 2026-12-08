import base64
import hashlib
import hmac
import json
import secrets
import time
from typing import Any

from app.core.config import get_access_token_ttl_seconds, get_auth_secret


def _b64encode(value: bytes) -> str:
    return base64.urlsafe_b64encode(value).rstrip(b"=").decode("ascii")


def _b64decode(value: str) -> bytes:
    return base64.urlsafe_b64decode(value + "=" * (-len(value) % 4))


def hash_password(password: str) -> str:
    salt = secrets.token_bytes(16)
    digest = hashlib.scrypt(password.encode(), salt=salt, n=2**14, r=8, p=1)
    return f"scrypt${_b64encode(salt)}${_b64encode(digest)}"


def verify_password(password: str, encoded: str) -> bool:
    try:
        algorithm, salt, expected = encoded.split("$", 2)
        if algorithm != "scrypt":
            return False
        actual = hashlib.scrypt(password.encode(), salt=_b64decode(salt), n=2**14, r=8, p=1)
        return hmac.compare_digest(actual, _b64decode(expected))
    except (ValueError, TypeError):
        return False


def create_access_token(user_id: str) -> tuple[str, int]:
    expires_in = get_access_token_ttl_seconds()
    header = _b64encode(json.dumps({"alg": "HS256", "typ": "JWT"}, separators=(",", ":")).encode())
    payload = _b64encode(json.dumps({"sub": user_id, "exp": int(time.time()) + expires_in}, separators=(",", ":")).encode())
    signing_input = f"{header}.{payload}"
    signature = hmac.new(get_auth_secret().encode(), signing_input.encode(), hashlib.sha256).digest()
    return f"{signing_input}.{_b64encode(signature)}", expires_in


def decode_access_token(token: str) -> dict[str, Any] | None:
    try:
        header, payload, signature = token.split(".")
        token_header = json.loads(_b64decode(header))
        if not isinstance(token_header, dict) or token_header.get("alg") != "HS256" or token_header.get("typ") != "JWT":
            return None
        signing_input = f"{header}.{payload}"
        expected = hmac.new(get_auth_secret().encode(), signing_input.encode(), hashlib.sha256).digest()
        if not hmac.compare_digest(expected, _b64decode(signature)):
            return None
        claims = json.loads(_b64decode(payload))
        if not isinstance(claims, dict) or not isinstance(claims.get("sub"), str) or int(claims.get("exp", 0)) <= int(time.time()):
            return None
        return claims
    except (ValueError, TypeError, AttributeError, json.JSONDecodeError, RuntimeError):
        return None
