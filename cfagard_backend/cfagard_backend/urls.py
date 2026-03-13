# File: cfagard_backend/cfagard_backend/urls.py
from django.urls import include, path, re_path
from drf_yasg import openapi
from drf_yasg.views import get_schema_view
from rest_framework.response import Response
from rest_framework.permissions import AllowAny
from rest_framework.views import APIView

from api.error_handlers import json_400, json_403, json_404, json_500


class HealthView(APIView):
    def get(self, request):
        return Response({"status": "ok", "service": "CFA-GARD API"})


class NotFoundView(APIView):
    def dispatch(self, request, *args, **kwargs):
        return Response(
            {"error": "Ressource introuvable", "details": "Endpoint non reconnu"},
            status=404,
        )


schema_view = get_schema_view(
    openapi.Info(
        title="CFA-GARD API",
        default_version="v1",
        description="API de detection de faux billets CFA",
    ),
    public=True,
    permission_classes=[AllowAny],
)


urlpatterns = [
    path("", HealthView.as_view(), name="health"),
    path("api/", include("api.urls")),
    path("swagger/", schema_view.with_ui("swagger", cache_timeout=0), name="swagger-ui"),
    path("redoc/", schema_view.with_ui("redoc", cache_timeout=0), name="redoc"),
    path("swagger.json", schema_view.without_ui(cache_timeout=0), name="swagger-json"),
    re_path(r"^.*$", NotFoundView.as_view(), name="not-found"),
]

handler400 = json_400
handler403 = json_403
handler404 = json_404
handler500 = json_500
