import re
import sqlite3
from datetime import datetime, timezone
from typing import Annotated
from uuid import uuid4

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, Field, field_validator

from app.db import database_connection
from app.services.auth import create_access_token, decode_access_token, verify_password

router = APIRouter()
bearer_scheme = HTTPBearer(auto_error=False)


class LoginRequest(BaseModel):
    email: str = Field(min_length=3, max_length=254)
    password: str = Field(min_length=1, max_length=128)

    @field_validator("email")
    @classmethod
    def validate_email(cls, value: str) -> str:
        value = value.strip().lower()
        if not re.fullmatch(r"[^\s@]+@[^\s@]+\.[^\s@]+", value):
            raise ValueError("Email không hợp lệ.")
        return value


def get_current_user(credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer_scheme)]) -> dict[str, str]:
    claims = decode_access_token(credentials.credentials) if credentials else None
    if not claims:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Phiên đăng nhập không hợp lệ hoặc đã hết hạn.", headers={"WWW-Authenticate": "Bearer"})
    with database_connection() as connection:
        row = connection.execute("SELECT id, email, display_name FROM users WHERE id = ?", (claims["sub"],)).fetchone()
    if row is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Tài khoản không còn tồn tại.", headers={"WWW-Authenticate": "Bearer"})
    return dict(row)


@router.post("/login")
def login(payload: LoginRequest) -> dict[str, object]:
    with database_connection() as connection:
        row = connection.execute("SELECT id, email, display_name, password_hash FROM users WHERE email = ?", (payload.email,)).fetchone()
    if row is None or not verify_password(payload.password, row["password_hash"]):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Email hoặc mật khẩu không đúng.")
    token, expires_in = create_access_token(row["id"])
    return {
        "access_token": token,
        "token_type": "bearer",
        "expires_in": expires_in,
        "user": {"id": row["id"], "email": row["email"], "display_name": row["display_name"]},
    }


@router.get("/me")
def current_user(user: Annotated[dict[str, str], Depends(get_current_user)]) -> dict[str, str]:
    return user


def create_user(email: str, display_name: str, password_hash: str) -> None:
    from app.db import initialize_database

    initialize_database()
    try:
        with database_connection() as connection:
            connection.execute(
                "INSERT INTO users (id, email, password_hash, display_name, created_at) VALUES (?, ?, ?, ?, ?)",
                (str(uuid4()), email.strip().lower(), password_hash, display_name.strip(), datetime.now(timezone.utc).isoformat()),
            )
    except sqlite3.IntegrityError as exc:
        raise ValueError("Email này đã tồn tại.") from exc
