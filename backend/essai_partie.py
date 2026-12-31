"""Joue une partie complète à 2 joueurs contre le serveur lancé (DEV_MODE=1, FAKE_AI=1).

    python essai_partie.py
    python essai_partie.py http://192.168.1.20:8000
"""
import base64
import sys
import time

import httpx

from app.services.riddles import ENIGMES

URL = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000"


def appel(methode, chemin, joueur, **json):
    r = httpx.request(methode, URL + chemin, headers={"X-Dev-User": joueur},
                      json=json or None, timeout=30)
    print(f"{joueur:5} {methode:4} {chemin} -> {r.status_code}")
    return r.json()


code = appel("POST", "/rooms", "ali", jeu="riddle", lieu="maison")["code"]
appel("POST", f"/rooms/{code}/join", "sara")
appel("POST", f"/rooms/{code}/start", "ali")
for numero in range(1, 6):
    while True:
        etat = appel("GET", f"/rooms/{code}", "ali")
        if etat["statut"] == "manche" and etat["manche"]["numero"] == numero:
            break
        time.sleep(1)
    enigme = etat["manche"]["texte"]
    print("\nSalle", numero, ":", enigme)
    reponse = next(objet for objet, texte in ENIGMES.items() if texte == enigme)
    joueur = "ali" if numero % 2 else "sara"
    image = base64.b64encode(reponse.encode()).decode()
    print(appel("POST", f"/rooms/{code}/photo", joueur, image_base64=image))

time.sleep(6)
for ligne in appel("GET", f"/rooms/{code}/results", "ali")["classement"]:
    print(ligne)
