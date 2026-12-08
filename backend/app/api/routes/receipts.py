from typing import Annotated

from fastapi import APIRouter, Depends, File, HTTPException, UploadFile, status

from app.api.routes.auth import get_current_user
from app.core.config import get_max_image_bytes
from app.services.ocr.factory import get_ocr_provider
from app.services.ocr.provider import OCRNotConfiguredError

router = APIRouter()
_ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp"}


@router.post("/scan")
async def scan_receipt(
    _user: Annotated[dict[str, str], Depends(get_current_user)],
    image: UploadFile = File(...),
) -> dict[str, object]:
    if image.content_type not in _ALLOWED_CONTENT_TYPES:
        raise HTTPException(status_code=415, detail="Chỉ hỗ trợ ảnh JPEG, PNG hoặc WebP.")

    max_bytes = get_max_image_bytes()
    image_bytes = await image.read(max_bytes + 1)
    if not image_bytes:
        raise HTTPException(status_code=400, detail="Tệp ảnh rỗng.")
    if len(image_bytes) > max_bytes:
        raise HTTPException(status_code=413, detail="Ảnh vượt quá giới hạn dung lượng.")

    try:
        provider = get_ocr_provider()
        return await provider.scan(image_bytes, image.content_type)
    except OCRNotConfiguredError as exc:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=str(exc),
        ) from exc
