"""Pont entre le jeu (M4) et le modèle IA (M5).

FAKE_AI=1 : pas de modèle. Le « contenu » de l'image est un texte comme
b"chair:red", ce qui permet de tester le jeu avant l'intégration de M5.
"""
import os
import threading

_verrou = threading.Lock()  # le modèle YOLO ne doit pas servir deux photos à la fois


def reconnaitre(image: bytes) -> list[dict]:
    if os.getenv("FAKE_AI") == "1":
        label, _, couleur = image.decode("utf-8", "ignore").strip().partition(":")
        return [{"label": label, "confiance": 0.99, "couleur": couleur or None}]

    from app.services.classifier import analyser_image  # code de M5

    with _verrou:
        return analyser_image(image)
