import os
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from fastapi import HTTPException
from fastapi.security import HTTPAuthorizationCredentials

from app.api.routes.auth import LoginRequest, create_user, get_current_user, login
from app.core.config import validate_runtime_config
from app.db import initialize_database
from app.services.auth import decode_access_token, hash_password
from app.main import app


class AuthPlatformTests(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.database_path = Path(self.temp_dir.name) / "test.db"
        self.environment = patch.dict(os.environ, {
            "DATABASE_PATH": str(self.database_path),
            "AUTH_SECRET_KEY": "test-secret-key-that-is-at-least-32-chars",
            "ACCESS_TOKEN_TTL_SECONDS": "3600",
        })
        self.environment.start()
        initialize_database()

    def tearDown(self):
        self.environment.stop()
        self.temp_dir.cleanup()

    def test_login_and_bearer_profile(self):
        create_user("person@example.com", "Test Person", hash_password("a-strong-test-password"))
        response = login(LoginRequest(email=" PERSON@example.com ", password="a-strong-test-password"))
        self.assertEqual(response["token_type"], "bearer")
        self.assertNotIn("password", response["user"])

        credentials = HTTPAuthorizationCredentials(scheme="Bearer", credentials=response["access_token"])
        profile = get_current_user(credentials)
        self.assertEqual(profile["email"], "person@example.com")
        self.assertEqual(profile["display_name"], "Test Person")

    def test_invalid_password_and_missing_bearer_are_rejected(self):
        create_user("person@example.com", "Test Person", hash_password("a-strong-test-password"))
        with self.assertRaises(HTTPException) as invalid_login:
            login(LoginRequest(email="person@example.com", password="wrong-password"))
        self.assertEqual(invalid_login.exception.status_code, 401)
        with self.assertRaises(HTTPException) as missing_token:
            get_current_user(None)
        self.assertEqual(missing_token.exception.status_code, 401)

    def test_database_initialization_is_repeatable_and_versioned(self):
        initialize_database()
        connection = sqlite3.connect(self.database_path)
        try:
            self.assertEqual(connection.execute("PRAGMA user_version").fetchone()[0], 2)
            self.assertTrue(connection.execute("PRAGMA table_info(users)").fetchall())
            self.assertTrue(connection.execute("PRAGMA table_info(transactions)").fetchall())
        finally:
            connection.close()

    def test_duplicate_email_is_rejected_case_insensitively(self):
        create_user("person@example.com", "First", hash_password("a-strong-test-password"))
        with self.assertRaisesRegex(ValueError, "đã tồn tại"):
            create_user("PERSON@example.com", "Second", hash_password("another-strong-password"))

    def test_startup_config_requires_strong_auth_secret(self):
        with patch.dict(os.environ, {"AUTH_SECRET_KEY": "short"}):
            with self.assertRaisesRegex(RuntimeError, "32 ký tự"):
                validate_runtime_config()

    def test_malformed_token_is_rejected(self):
        self.assertIsNone(decode_access_token("not.a.valid.token"))

    def test_receipt_scan_declares_bearer_authentication(self):
        operation = app.openapi()["paths"]["/api/v1/receipts/scan"]["post"]
        self.assertIn("HTTPBearer", operation["security"][0])


if __name__ == "__main__":
    unittest.main()
