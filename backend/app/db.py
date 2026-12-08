import sqlite3
from contextlib import contextmanager
from collections.abc import Iterator

from app.core.config import get_database_path


def connect_database() -> sqlite3.Connection:
    path = get_database_path()
    path.parent.mkdir(parents=True, exist_ok=True)
    connection = sqlite3.connect(path, timeout=10)
    connection.row_factory = sqlite3.Row
    connection.execute("PRAGMA foreign_keys = ON")
    return connection


@contextmanager
def database_connection() -> Iterator[sqlite3.Connection]:
    connection = connect_database()
    try:
        with connection:
            yield connection
    finally:
        connection.close()


def initialize_database() -> None:
    with database_connection() as connection:
        version = connection.execute("PRAGMA user_version").fetchone()[0]
        if version > 2:
            raise RuntimeError(f"Database schema phiên bản {version} mới hơn phiên bản ứng dụng hỗ trợ.")
        if version < 1:
            connection.execute(
                """CREATE TABLE IF NOT EXISTS users (
                    id TEXT PRIMARY KEY,
                    email TEXT NOT NULL UNIQUE COLLATE NOCASE,
                    password_hash TEXT NOT NULL,
                    display_name TEXT NOT NULL,
                    created_at TEXT NOT NULL
                )"""
            )
            version = 1
        if version < 2:
            connection.executescript("""
                CREATE TABLE IF NOT EXISTS categories (
                    id TEXT PRIMARY KEY,
                    user_id TEXT REFERENCES users(id) ON DELETE CASCADE,
                    name TEXT NOT NULL,
                    type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
                    is_default INTEGER NOT NULL DEFAULT 0 CHECK(is_default IN (0, 1)),
                    UNIQUE(user_id, name, type)
                );
                CREATE TABLE IF NOT EXISTS transactions (
                    id TEXT PRIMARY KEY,
                    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    category_id TEXT NOT NULL REFERENCES categories(id),
                    type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
                    amount TEXT NOT NULL,
                    currency TEXT NOT NULL DEFAULT 'VND',
                    transaction_date TEXT NOT NULL,
                    merchant TEXT NOT NULL DEFAULT '',
                    note TEXT NOT NULL DEFAULT '',
                    created_at TEXT NOT NULL,
                    updated_at TEXT NOT NULL
                );
                CREATE INDEX IF NOT EXISTS idx_transactions_user_date ON transactions(user_id, transaction_date DESC);
                CREATE INDEX IF NOT EXISTS idx_transactions_user_category_date ON transactions(user_id, category_id, transaction_date DESC);
                CREATE INDEX IF NOT EXISTS idx_categories_type ON categories(type);
            """)
            defaults = {
                "income": ["Lương", "Thưởng", "Đầu tư", "Khác"],
                "expense": ["Ăn uống", "Di chuyển", "Mua sắm", "Hóa đơn", "Sức khỏe", "Giải trí", "Khác"],
            }
            for kind, names in defaults.items():
                for name in names:
                    connection.execute(
                        "INSERT OR IGNORE INTO categories (id, user_id, name, type, is_default) VALUES (?, NULL, ?, ?, 1)",
                        (f"default-{kind}-{names.index(name)}", name, kind),
                    )
            connection.execute("PRAGMA user_version = 2")
