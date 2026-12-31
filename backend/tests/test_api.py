import base64

import pytest
from fastapi.testclient import TestClient

from app.main import app
from app.services import scoring
from app.services.rooms import gestion
from app.services.riddles import ENIGMES, LIEUX

client = TestClient(app)


class Horloge:
    t = 1000.0

    def __call__(self):
        return self.t


@pytest.fixture
def h(monkeypatch, tmp_path):
    monkeypatch.setenv("DEV_MODE", "1")
    monkeypatch.setenv("FAKE_AI", "1")
    horloge = Horloge()
    monkeypatch.setattr(gestion, "horloge", horloge)
    monkeypatch.setattr(gestion, "dossier", tmp_path)
    gestion.salles.clear()
    return horloge


def post(url, joueur="ali", **json):
    return client.post(url, json=json, headers={"X-Dev-User": joueur})


def get(url, joueur="ali"):
    return client.get(url, headers={"X-Dev-User": joueur})


def photo(code, joueur, texte):
    image = base64.b64encode(texte.encode()).decode()
    return post(f"/rooms/{code}/photo", joueur, image_base64=image)


def partie(jeu="color", lieu=None):
    code = post("/rooms", jeu=jeu, lieu=lieu).json()["code"]
    assert post(f"/rooms/{code}/join", "sara").status_code == 200
    assert post(f"/rooms/{code}/start").status_code == 200
    return code


def test_jeton_obligatoire(monkeypatch):
    monkeypatch.delenv("DEV_MODE", raising=False)
    assert client.get("/games").status_code == 401


def test_deux_jeux(h):
    assert [j["id"] for j in get("/games").json()] == ["color", "riddle"]


def test_enigmes():
    assert len(set(ENIGMES.values())) == len(ENIGMES)
    for objets in LIEUX.values():
        assert len(objets) >= scoring.NB_SALLES and set(objets) <= set(ENIGMES)


def test_demarrage(h):
    code = post("/rooms", jeu="color").json()["code"]
    assert post(f"/rooms/{code}/start").status_code == 409  # seul
    post(f"/rooms/{code}/join", "sara")
    assert post(f"/rooms/{code}/start", "sara").status_code == 403  # pas l'hôte
    assert post(f"/rooms/{code}/start").status_code == 200
    assert post(f"/rooms/{code}/join", "omar").status_code == 409  # trop tard


def test_partie_color_complete(h):
    code = partie()
    for i in range(5):
        couleur = get(f"/rooms/{code}").json()["manche"]["couleur"]
        h.t += 2
        assert photo(code, "ali", f"cup:{couleur}").json()["points"] == scoring.POINTS[i]
        h.t += scoring.PAUSE_PORTE
    etat = get(f"/rooms/{code}").json()
    assert etat["statut"] == "terminee"
    assert etat["classement"][0]["points"] == 100
    galerie = get(f"/rooms/{code}/results", "sara").json()["galerie"]
    assert len(galerie) == 5
    assert get(galerie[0]["url"], "sara").status_code == 200
    assert get(galerie[0]["url"], "intrus").status_code == 403


def test_mauvaise_photo_puis_attente(h):
    code = partie()
    assert photo(code, "ali", "cup:rien").json()["correct"] is False
    assert photo(code, "ali", "cup:rien").status_code == 429
    h.t += 3
    assert photo(code, "ali", "cup:rien").status_code == 200


def test_fin_du_temps(h):
    code = partie()
    h.t += 61
    assert get(f"/rooms/{code}").json()["statut"] == "porte"
    h.t += scoring.PAUSE_PORTE
    assert get(f"/rooms/{code}").json()["manche"]["numero"] == 2


def test_riddle_cache_la_reponse(h):
    code = partie("riddle", "maison")
    assert "reponse" not in get(f"/rooms/{code}").json()["manche"]
    reponse = gestion.salles[code].manches[-1].cible
    assert photo(code, "sara", reponse).json()["gagne"] is True
    assert get(f"/rooms/{code}").json()["manche"]["reponse"] == reponse
    assert photo(code, "ali", reponse).status_code == 409


def test_hote_remplace(h):
    code = partie()
    post(f"/rooms/{code}/leave")
    assert get(f"/rooms/{code}", "sara").json()["hote"] == "sara"
    post(f"/rooms/{code}/join")  # retour pendant la salle 1
    assert photo(code, "ali", "cup:red").status_code == 409


def test_premiere_photo_recue_gagne(h, monkeypatch):
    """La photo reçue en premier gagne même si son analyse est plus lente."""
    import threading

    from app.services import rooms

    code = partie()
    couleur = gestion.salles[code].manches[0].cible
    commencee, liberer = threading.Event(), threading.Event()

    def analyse(image):
        if image == b"lente":
            commencee.set()
            liberer.wait(5)
        return [{"label": "cup", "couleur": couleur, "confiance": 0.9}]

    monkeypatch.setattr(rooms, "reconnaitre", analyse)
    resultats = {}

    def envoyer(uid, image):
        resultats[uid] = gestion.envoyer_photo(code, uid, image)

    premiere = threading.Thread(target=envoyer, args=("ali", b"lente"))
    seconde = threading.Thread(target=envoyer, args=("sara", b"rapide"))
    premiere.start()
    assert commencee.wait(5)
    seconde.start()
    seconde.join(0.3)
    assert seconde.is_alive()  # sara attend le résultat d'ali
    liberer.set()
    premiere.join(5)
    seconde.join(5)
    assert resultats["ali"]["gagne"] is True
    assert resultats["sara"]["gagne"] is False


def test_classify_image_invalide(h):
    assert post("/classify", image_base64="???").status_code == 400
