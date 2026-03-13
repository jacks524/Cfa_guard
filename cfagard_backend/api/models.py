# File: cfagard_backend/api/models.py
from django.db import models


class ResultatAnalyseRecord(models.Model):
    verdict = models.CharField(max_length=20)
    score_confiance = models.FloatField()
    anomalies = models.JSONField(default=list)
    temps_traitement = models.FloatField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.verdict} ({self.score_confiance:.2f})"
