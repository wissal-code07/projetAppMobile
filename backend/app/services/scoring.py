"""Jeux et calcul des points. Responsable : M4."""
import json
from pathlib import Path

GAMES = json.loads((Path(__file__).parent.parent / "games.json").read_text("utf-8"))
SEUIL_CONFIANCE = 0.5  # à régler par M5


def find_game(game_id: str, target_id: str) -> dict | None:
    for game in GAMES:
        if game["id"] == game_id and any(c["id"] == target_id for c in game["cibles"]):
            return game
    return None


def is_correct(cible: str, label: str, confiance: float) -> bool:
    return label == cible and confiance >= SEUIL_CONFIANCE
