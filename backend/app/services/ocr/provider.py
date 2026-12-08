from abc import ABC, abstractmethod


class OCRNotConfiguredError(RuntimeError):
    """Raised when the selected cloud OCR provider has no implementation/configuration."""


class OCRProvider(ABC):
    @abstractmethod
    async def scan(self, image: bytes, content_type: str) -> dict[str, object]:
        """Recognize a receipt image and return normalized fields."""
        raise NotImplementedError
