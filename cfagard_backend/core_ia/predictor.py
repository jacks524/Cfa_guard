# File: cfagard_backend/core_ia/predictor.py
import os
import threading
import time
from typing import Any, Dict, List

import cv2
import numpy as np
from django.conf import settings
from tensorflow.keras.models import load_model


class PredictorError(Exception):
    pass


class ModelNotFoundError(PredictorError):
    pass


class ModelUnavailableError(PredictorError):
    pass


class CfaPredictor:
    _instance = None
    _lock = threading.Lock()

    def __new__(cls):
        if cls._instance is None:
            with cls._lock:
                if cls._instance is None:
                    cls._instance = super().__new__(cls)
                    cls._instance._initialized = False
        return cls._instance

    def __init__(self):
        if self._initialized:
            return
        self.model = None
        self.model_path = os.path.join(
            settings.BASE_DIR,
            "core_ia",
            "model",
            "mobilenetv2_cfa.h5",
        )
        self._load_model_once()
        self._initialized = True

    def _load_model_once(self) -> None:
        if not os.path.exists(self.model_path):
            raise ModelNotFoundError("Model not found: core_ia/model/mobilenetv2_cfa.h5")

        try:
            self.model = load_model(self.model_path)
        except Exception as exc:
            raise ModelUnavailableError(f"Impossible de charger le modèle: {exc}") from exc

    @staticmethod
    def _decode_and_preprocess(image_bytes: bytes) -> np.ndarray:
        np_buffer = np.frombuffer(image_bytes, dtype=np.uint8)
        image = cv2.imdecode(np_buffer, cv2.IMREAD_COLOR)
        if image is None:
            raise PredictorError("Image corrompue ou non décodable")

        image = cv2.resize(image, (224, 224), interpolation=cv2.INTER_AREA)
        image = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        image = image.astype(np.float32) / 255.0
        image = np.expand_dims(image, axis=0)
        return image

    @staticmethod
    def _compute_verdict(score: float) -> str:
        if score >= 0.75:
            return "AUTHENTIQUE"
        if score <= 0.40:
            return "FALSIFIE"
        return "INDETERMINE"

    @staticmethod
    def _generate_anomalies(verdict: str, score: float) -> List[str]:
        if verdict == "AUTHENTIQUE":
            return []

        if verdict == "FALSIFIE":
            return [
                "Incohérence probable dans les détails de sécurité.",
                "Texture ou impression atypique détectée.",
            ]

        if score < 0.55:
            return ["Qualité insuffisante pour une décision fiable."]

        return [
            "Confiance moyenne: reprendre la photo avec meilleur éclairage.",
            "Vérifier la netteté et l'angle du billet.",
        ]

    def predict(self, image_bytes: bytes) -> Dict[str, Any]:
        if self.model is None:
            raise ModelUnavailableError("Le modèle IA n'est pas chargé")

        start = time.perf_counter()
        processed = self._decode_and_preprocess(image_bytes)

        prediction = self.model.predict(processed, verbose=0)
        raw_score = float(np.squeeze(prediction))
        score = max(0.0, min(1.0, raw_score))

        verdict = self._compute_verdict(score)
        anomalies = self._generate_anomalies(verdict, score)

        return {
            "verdict": verdict,
            "score_confiance": round(score, 4),
            "anomalies": anomalies,
            "temps_traitement": round(time.perf_counter() - start, 4),
        }


def get_predictor() -> CfaPredictor:
    global _predictor_instance, _predictor_error
    if _predictor_instance is not None:
        return _predictor_instance
    if _predictor_error is not None:
        raise _predictor_error

    with _predictor_init_lock:
        if _predictor_instance is not None:
            return _predictor_instance
        if _predictor_error is not None:
            raise _predictor_error
        try:
            _predictor_instance = CfaPredictor()
            return _predictor_instance
        except (ModelNotFoundError, ModelUnavailableError) as exc:
            _predictor_error = exc
            raise


_predictor_instance: CfaPredictor | None = None
_predictor_error: Exception | None = None
_predictor_init_lock = threading.Lock()

# Startup initialization: loads once and caches either predictor or explicit load error.
try:
    _predictor_instance = CfaPredictor()
except (ModelNotFoundError, ModelUnavailableError) as exc:
    _predictor_error = exc
