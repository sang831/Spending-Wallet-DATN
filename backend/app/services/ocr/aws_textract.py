from app.services.ocr.provider import OCRNotConfiguredError, OCRProvider


class AwsTextractProvider(OCRProvider):
    async def scan(self, image: bytes, content_type: str) -> dict[str, object]:
        raise OCRNotConfiguredError(
            "AWS Textract chưa được tích hợp. Cần bổ sung SDK, cấu hình vùng/credentials và ánh xạ kết quả OCR."
        )
