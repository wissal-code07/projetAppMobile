import base64

import pytest
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


@pytest.fixture
def dev(monkeypatch):
    monkeypatch.setenv("DEV_MODE", "1")


def test_jeton_obligatoire(monkeypatch):
    monkeypatch.delenv("DEV_MODE", raising=False)
    assert client.get("/games").status_code == 401


def test_deux_jeux(dev):
    assert len(client.get("/games").json()) >= 2


def test_validation(dev):
    body = {"jeu": "plantes", "cible": "daisy", "label": "daisy", "confiance": 0.9}
    assert client.post("/validate", json=body).json() == {"correct": True, "points": 10}
    body["label"] = "rose"
    assert client.post("/validate", json=body).json() == {"correct": False, "points": 0}


def test_resultat(dev):
    body = {"jeu": "objets", "cible": "chair", "tentatives": 2, "reussi": True}
    assert client.post("/results", json=body).json() == {"score": 10}


def test_image_invalide(dev):
    assert client.post("/classify", json={"image_base64": "???"}).status_code == 400


def test_modele_a_integrer(dev):
    image = base64.b64encode(b"image").decode()
    assert client.post("/classify", json={"image_base64": image}).status_code == 501
