# File: cfagard_backend/api/error_handlers.py
from django.http import JsonResponse


def json_400(request, exception=None):
    return JsonResponse({"error": "Requête invalide", "details": "Bad Request"}, status=400)


def json_403(request, exception=None):
    return JsonResponse({"error": "Accès refusé", "details": "Forbidden"}, status=403)


def json_404(request, exception=None):
    return JsonResponse({"error": "Ressource introuvable", "details": "Not Found"}, status=404)


def json_500(request):
    return JsonResponse({"error": "Erreur interne", "details": "Internal Server Error"}, status=500)
