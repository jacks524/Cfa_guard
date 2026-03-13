# File: cfagard_backend/api/exceptions.py
from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import exception_handler


def custom_exception_handler(exc, context):
    response = exception_handler(exc, context)

    if response is None:
        return Response(
            {
                "error": "Erreur interne",
                "details": str(exc),
            },
            status=status.HTTP_500_INTERNAL_SERVER_ERROR,
        )

    details = response.data
    if isinstance(details, dict) and "detail" in details:
        payload = {
            "error": "Requête invalide",
            "details": details["detail"],
        }
    else:
        payload = {
            "error": "Requête invalide",
            "details": details,
        }

    response.data = payload
    return response
