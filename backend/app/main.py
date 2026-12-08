from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.routes.auth import router as auth_router
from app.api.routes.health import router as health_router
from app.api.routes.receipts import router as receipts_router
from app.api.routes.transactions import categories_router, router as transactions_router
from app.core.config import get_cors_origins, validate_runtime_config
from app.db import initialize_database

app = FastAPI(
    title="Personal Finance API",
    description="API khung cho ứng dụng quản lý tài chính cá nhân và nhận diện hóa đơn.",
    version="0.1.0",
)

app.include_router(health_router, tags=["health"])
app.include_router(auth_router, prefix="/api/v1/auth", tags=["auth"])
app.include_router(receipts_router, prefix="/api/v1/receipts", tags=["receipts"])
app.include_router(categories_router, prefix="/api/v1/categories", tags=["categories"])
app.include_router(transactions_router, prefix="/api/v1/transactions", tags=["transactions"])

origins = get_cors_origins()
if origins:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=origins,
        allow_credentials=False,
        allow_methods=["GET", "POST", "PATCH", "DELETE"],
        allow_headers=["Authorization", "Content-Type"],
    )


@app.on_event("startup")
def initialize_runtime() -> None:
    validate_runtime_config()
    initialize_database()
