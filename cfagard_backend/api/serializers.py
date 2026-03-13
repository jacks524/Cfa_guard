# File: cfagard_backend/api/serializers.py
from rest_framework import serializers

from utils.validators import ImageValidator


class AnalyseImageSerializer(serializers.Serializer):
    image = serializers.ImageField(required=True)

    def validate_image(self, value):
        validation = ImageValidator.validate(value)
        if not validation.is_valid:
            raise serializers.ValidationError(validation.message)
        return value
