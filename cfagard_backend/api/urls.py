# File: cfagard_backend/api/urls.py
from django.urls import path

from api.views import AnalyseBilletView

urlpatterns = [
    path("analyser/", AnalyseBilletView.as_view(), name="analyser-billet"),
]
