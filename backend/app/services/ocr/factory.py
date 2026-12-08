from app.core.config import get_ocr_provider_name
from app.services.ocr.aws_textract import AwsTextractProvider
from app.services.ocr.google_vision import GoogleVisionProvider
from app.services.ocr.provider import OCRNotConfiguredError, OCRProvider


def get_ocr_provider() -> OCRProvider:
    provider_name = get_ocr_provider_name()
    if provider_name == "google_vision":
        return GoogleVisionProvider()
    if provider_name == "aws_textract":
        return AwsTextractProvider()
    raise OCRNotConfiguredError(
        "OCR chưa được cấu hình. Đặt OCR_PROVIDER=google_vision hoặc aws_textract."
    )
