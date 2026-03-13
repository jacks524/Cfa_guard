# File: cfagard_backend/api/views.py
from django.core.cache import cache
from rest_framework import status
from rest_framework.parsers import FormParser, MultiPartParser
from rest_framework.response import Response
from rest_framework.views import APIView

from api.models import ResultatAnalyseRecord
from api.serializers import AnalyseImageSerializer
from core_ia.predictor import (
    ModelNotFoundError,
    ModelUnavailableError,
    PredictorError,
    get_predictor,
)


class AnalyseBilletView(APIView):
    parser_classes = [MultiPartParser, FormParser]

    def post(self, request, *args, **kwargs):
        serializer = AnalyseImageSerializer(data=request.data)
        if not serializer.is_valid():
            return Response(
                {
                    "error": "Données invalides",
                    "details": serializer.errors,
                },
                status=status.HTTP_400_BAD_REQUEST,
            )

        image_file = serializer.validated_data["image"]

        try:
            predictor = get_predictor()
            image_bytes = image_file.read()
            result = predictor.predict(image_bytes)

            try:
                cache.set("last_analysis", result, timeout=3600)
            except Exception:
                pass

            try:
                ResultatAnalyseRecord.objects.create(
                    verdict=result["verdict"],
                    score_confiance=result["score_confiance"],
                    anomalies=result["anomalies"],
                    temps_traitement=result["temps_traitement"],
                )
            except Exception:
                pass

            return Response(result, status=status.HTTP_200_OK)
        except (ModelNotFoundError, ModelUnavailableError) as exc:
            return Response(
                {
                    "error": "Service IA indisponible",
                    "details": str(exc),
                },
                status=status.HTTP_503_SERVICE_UNAVAILABLE,
            )
        except PredictorError as exc:
            return Response(
                {
                    "error": "Image invalide",
                    "details": str(exc),
                },
                status=status.HTTP_400_BAD_REQUEST,
            )
        except Exception as exc:
            return Response(
                {
                    "error": "Erreur interne",
                    "details": str(exc),
                },
                status=status.HTTP_500_INTERNAL_SERVER_ERROR,
            )
