from app.services.ocr.provider import OCRNotConfiguredError, OCRProvider


class GoogleVisionProvider(OCRProvider):
    async def scan(self, image: bytes, content_type: str) -> dict[str, object]:
        raise OCRNotConfiguredError(
            "Google Vision chưa được tích hợp. Cần bổ sung SDK, credentials và ánh xạ kết quả OCR."
        )
