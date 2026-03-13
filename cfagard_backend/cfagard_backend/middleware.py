# File: cfagard_backend/cfagard_backend/middleware.py
from django.http import JsonResponse


class JsonExceptionMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        return self.get_response(request)

    def process_exception(self, request, exception):
        return JsonResponse(
            {
                "error": "Erreur interne",
                "details": str(exception),
            },
            status=500,
        )
