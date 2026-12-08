import os
from pathlib import Path

from dotenv import load_dotenv

load_dotenv()


def get_ocr_provider_name() -> str:
    return os.getenv("OCR_PROVIDER", "unconfigured").strip().lower()


def get_max_image_bytes() -> int:
    try:
        return max(1, int(os.getenv("MAX_RECEIPT_IMAGE_BYTES", "10485760")))
    except ValueError:
        return 10 * 1024 * 1024


def get_database_path() -> Path:
    return Path(os.getenv("DATABASE_PATH", "./data/spending_wallet.db")).expanduser()


def get_auth_secret() -> str:
    secret = os.getenv("AUTH_SECRET_KEY", "").strip()
    if len(secret) < 32:
        raise RuntimeError("AUTH_SECRET_KEY phải có ít nhất 32 ký tự. Hãy cấu hình trong backend/.env.")
    return secret


def validate_runtime_config() -> None:
    """Fail fast before serving requests when required runtime settings are invalid."""
    get_auth_secret()
    raw_ttl = os.getenv("ACCESS_TOKEN_TTL_SECONDS", "3600")
    try:
        ttl = int(raw_ttl)
    except ValueError as exc:
        raise RuntimeError("ACCESS_TOKEN_TTL_SECONDS phải là số nguyên dương.") from exc
    if ttl < 60:
        raise RuntimeError("ACCESS_TOKEN_TTL_SECONDS phải từ 60 giây trở lên.")


def get_access_token_ttl_seconds() -> int:
    try:
        return max(60, int(os.getenv("ACCESS_TOKEN_TTL_SECONDS", "3600")))
    except ValueError:
        return 3600


def get_cors_origins() -> list[str]:
    return [origin.strip() for origin in os.getenv("CORS_ORIGINS", "").split(",") if origin.strip()]
