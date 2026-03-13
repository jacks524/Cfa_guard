# File: cfagard_backend/utils/validators.py
from dataclasses import dataclass
from typing import BinaryIO

from django.conf import settings
from PIL import Image, UnidentifiedImageError

ALLOWED_MIME_TYPES = {"image/jpeg", "image/png"}
ALLOWED_EXTENSIONS = {".jpg", ".jpeg", ".png"}


@dataclass
class ValidationResult:
    is_valid: bool
    message: str = ""


class ImageValidator:
    @staticmethod
    def validate(uploaded_file: BinaryIO) -> ValidationResult:
        if uploaded_file is None:
            return ValidationResult(False, "Aucune image fournie")

        file_size = getattr(uploaded_file, "size", None)
        if file_size is None or file_size <= 0:
            return ValidationResult(False, "Fichier image invalide")

        if file_size > settings.MAX_UPLOAD_SIZE:
            return ValidationResult(False, "La taille du fichier dépasse 5MB")

        content_type = (getattr(uploaded_file, "content_type", "") or "").lower()
        if content_type and content_type not in ALLOWED_MIME_TYPES:
            return ValidationResult(False, "Format non supporté. Utilisez JPEG ou PNG")

        filename = (getattr(uploaded_file, "name", "") or "").lower()
        if filename and not any(filename.endswith(ext) for ext in ALLOWED_EXTENSIONS):
            return ValidationResult(False, "Extension non supportée. Utilisez .jpg, .jpeg ou .png")

        try:
            uploaded_file.seek(0)
            image = Image.open(uploaded_file)
            image.verify()
            uploaded_file.seek(0)
        except (UnidentifiedImageError, OSError, ValueError):
            return ValidationResult(False, "Image corrompue ou illisible")

        return ValidationResult(True)
