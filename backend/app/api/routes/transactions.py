import sqlite3
from datetime import date, datetime, timezone
from decimal import Decimal
from typing import Annotated, Literal
from uuid import uuid4

from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel, Field, field_validator

from app.api.routes.auth import get_current_user
from app.db import database_connection

router = APIRouter()
categories_router = APIRouter()
Kind = Literal["income", "expense"]


class TransactionInput(BaseModel):
    type: Kind
    amount: Decimal = Field(gt=0, max_digits=20, decimal_places=2)
    currency: str = Field(default="VND", min_length=3, max_length=3)
    category_id: str
    transaction_date: date
    merchant: str = Field(default="", max_length=120)
    note: str = Field(default="", max_length=500)

    @field_validator("currency")
    @classmethod
    def normalize_currency(cls, value: str) -> str:
        return value.upper()


class TransactionPatch(BaseModel):
    type: Kind | None = None
    amount: Decimal | None = Field(default=None, gt=0, max_digits=20, decimal_places=2)
    currency: str | None = Field(default=None, min_length=3, max_length=3)
    category_id: str | None = None
    transaction_date: date | None = None
    merchant: str | None = Field(default=None, max_length=120)
    note: str | None = Field(default=None, max_length=500)


def _categories(user_id: str, kind: str | None):
    sql = "SELECT id, name, type, is_default FROM categories WHERE (user_id IS NULL OR user_id = ?)"
    params: list[object] = [user_id]
    if kind:
        sql += " AND type = ?"
        params.append(kind)
    with database_connection() as connection:
        return [dict(row) for row in connection.execute(sql + " ORDER BY type, name", params)]


def _validate_category(connection, user_id: str, category_id: str, kind: str):
    row = connection.execute(
        "SELECT id FROM categories WHERE id = ? AND type = ? AND (user_id IS NULL OR user_id = ?)",
        (category_id, kind, user_id),
    ).fetchone()
    if row is None:
        raise HTTPException(422, "Danh mục không hợp lệ với loại giao dịch hoặc tài khoản.")


def _transaction(row):
    result = dict(row)
    result["amount"] = str(result["amount"])
    return result


@categories_router.get("")
def list_categories(user: Annotated[dict[str, str], Depends(get_current_user)], type: Kind | None = None):
    return _categories(user["id"], type)


@router.get("")
def list_transactions(
    user: Annotated[dict[str, str], Depends(get_current_user)],
    from_date: Annotated[date | None, Query(alias="from")] = None,
    to_date: Annotated[date | None, Query(alias="to")] = None,
    type: Kind | None = None,
    category_id: str | None = None,
):
    if from_date and to_date and from_date > to_date:
        raise HTTPException(422, "Ngày bắt đầu không được sau ngày kết thúc.")
    clauses, params = ["t.user_id = ?"], [user["id"]]
    for clause, value in (("t.transaction_date >= ?", from_date), ("t.transaction_date <= ?", to_date), ("t.type = ?", type), ("t.category_id = ?", category_id)):
        if value is not None:
            clauses.append(clause)
            params.append(value.isoformat() if isinstance(value, date) else value)
    with database_connection() as connection:
        rows = connection.execute(
            "SELECT t.*, c.name AS category_name FROM transactions t JOIN categories c ON c.id=t.category_id WHERE "
            + " AND ".join(clauses) + " ORDER BY t.transaction_date DESC, t.created_at DESC", params
        ).fetchall()
    return [_transaction(row) for row in rows]


@router.post("", status_code=status.HTTP_201_CREATED)
def create_transaction(payload: TransactionInput, user: Annotated[dict[str, str], Depends(get_current_user)]):
    now, transaction_id = datetime.now(timezone.utc).isoformat(), str(uuid4())
    with database_connection() as connection:
        _validate_category(connection, user["id"], payload.category_id, payload.type)
        connection.execute(
            "INSERT INTO transactions VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
            (transaction_id, user["id"], payload.category_id, payload.type, str(payload.amount), payload.currency,
             payload.transaction_date.isoformat(), payload.merchant.strip(), payload.note.strip(), now, now),
        )
        row = connection.execute("SELECT t.*, c.name AS category_name FROM transactions t JOIN categories c ON c.id=t.category_id WHERE t.id=? AND t.user_id=?", (transaction_id, user["id"])).fetchone()
    return _transaction(row)


@router.get("/{transaction_id}")
def get_transaction(transaction_id: str, user: Annotated[dict[str, str], Depends(get_current_user)]):
    with database_connection() as connection:
        row = connection.execute("SELECT t.*, c.name AS category_name FROM transactions t JOIN categories c ON c.id=t.category_id WHERE t.id=? AND t.user_id=?", (transaction_id, user["id"])).fetchone()
    if row is None:
        raise HTTPException(404, "Không tìm thấy giao dịch.")
    return _transaction(row)


@router.patch("/{transaction_id}")
def update_transaction(transaction_id: str, payload: TransactionPatch, user: Annotated[dict[str, str], Depends(get_current_user)]):
    changes = payload.model_dump(exclude_unset=True)
    if not changes:
        raise HTTPException(422, "Hãy cung cấp ít nhất một trường cần sửa.")
    with database_connection() as connection:
        current = connection.execute("SELECT * FROM transactions WHERE id=? AND user_id=?", (transaction_id, user["id"])).fetchone()
        if current is None:
            raise HTTPException(404, "Không tìm thấy giao dịch.")
        kind = changes.get("type", current["type"])
        category = changes.get("category_id", current["category_id"])
        if "type" in changes or "category_id" in changes:
            _validate_category(connection, user["id"], category, kind)
        for key, value in list(changes.items()):
            if value is None:
                raise HTTPException(422, f"Trường {key} không được để trống.")
            changes[key] = str(value) if isinstance(value, (Decimal, date)) else value.strip().upper() if key == "currency" else value.strip() if isinstance(value, str) else value
        changes["updated_at"] = datetime.now(timezone.utc).isoformat()
        assignments = ", ".join(f"{key}=?" for key in changes)
        connection.execute(f"UPDATE transactions SET {assignments} WHERE id=? AND user_id=?", (*changes.values(), transaction_id, user["id"]))
        row = connection.execute("SELECT t.*, c.name AS category_name FROM transactions t JOIN categories c ON c.id=t.category_id WHERE t.id=? AND t.user_id=?", (transaction_id, user["id"])).fetchone()
    return _transaction(row)


@router.delete("/{transaction_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_transaction(transaction_id: str, user: Annotated[dict[str, str], Depends(get_current_user)]):
    with database_connection() as connection:
        cursor = connection.execute("DELETE FROM transactions WHERE id=? AND user_id=?", (transaction_id, user["id"]))
    if cursor.rowcount == 0:
        raise HTTPException(404, "Không tìm thấy giao dịch.")
