"""Règles du jeu et calcul des points. Responsable : M4."""
import random

from app.services.riddles import COULEURS, ENIGMES, LIEUX, NOMS_LIEUX

POINTS = [10, 15, 20, 25, 30]  # la dernière salle est celle du trésor
DUREES = [60, 60, 60, 60, 120]  # secondes
NB_SALLES = len(POINTS)
JOUEURS_MIN = 2
JOUEURS_MAX = 8
DELAI_REESSAI = 3  # secondes après une mauvaise photo
PAUSE_PORTE = 5  # secondes entre deux salles
SEUIL_CONFIANCE = 0.4  # à régler avec M5


def liste_jeux() -> list[dict]:
    """Format attendu par mobile/lib/models/game.dart."""
    def cibles(noms: dict) -> list[dict]:
        return [{"id": i, "nom": n, "image": ""} for i, n in noms.items()]

    return [
        {"id": "color", "nom": "Color Hunt", "points": POINTS[0],
         "cibles": cibles(COULEURS), "objets": sorted(ENIGMES)},
        {"id": "riddle", "nom": "Riddle Hunt", "points": POINTS[0],
         "cibles": cibles(NOMS_LIEUX)},
    ]


def tirer_cibles(jeu: str, lieu: str | None) -> list[str]:
    """Une couleur ou un objet par salle."""
    if jeu == "riddle":
        # Aucune énigme ni réponse ne revient dans la même partie.
        return random.sample(LIEUX[lieu], NB_SALLES)
    # 4 couleurs pour 5 salles : une revient, mais jamais deux fois de suite.
    couleurs = random.sample(list(COULEURS), len(COULEURS))
    while len(couleurs) < NB_SALLES:
        couleurs.append(random.choice([c for c in COULEURS if c != couleurs[-1]]))
    return couleurs


def photo_correcte(jeu: str, cible: str, objets: list[dict]) -> bool:
    cle = "label" if jeu == "riddle" else "couleur"
    return any(
        o.get(cle) == cible and o.get("confiance", 0) >= SEUIL_CONFIANCE
        for o in objets
    )


def classement(joueurs: dict) -> list[dict]:
    """Points, puis moins de tentatives, puis temps total le plus court."""
    tries = sorted(
        joueurs.items(),
        key=lambda j: (-j[1].points, j[1].tentatives, j[1].temps),
    )
    return [
        {"rang": rang, "uid": uid, "nom": j.nom, "points": j.points,
         "tentatives": j.tentatives, "temps": round(j.temps, 2)}
        for rang, (uid, j) in enumerate(tries, start=1)
    ]
