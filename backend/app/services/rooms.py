"""Salles, manches, première bonne réponse et photos. Responsable : M4.

Le serveur est le seul arbitre. L'état des parties est en mémoire (lancer un
seul processus uvicorn) et recopié dans Firestore pour les téléphones.
"""
import logging
import os
import secrets
import shutil
import threading
import time
import uuid
from dataclasses import dataclass, field
from pathlib import Path

from app.services import scoring, storage
from app.services.reconnaissance import reconnaitre
from app.services.riddles import COULEURS, ENIGMES, LIEUX

journal = logging.getLogger("jeu")

ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"  # sans O/0 ni I/1/L
ABSENCE_HOTE = 20  # secondes sans nouvelles avant de changer d'hôte
DUREE_SALLE_FINIE = 30 * 60  # puis la salle et ses photos sont supprimées
DUREE_SALLE_INACTIVE = 2 * 60 * 60


class ErreurJeu(Exception):
    def __init__(self, statut: int, message: str):
        super().__init__(message)
        self.statut = statut
        self.message = message


@dataclass
class Joueur:
    nom: str
    points: int = 0
    tentatives: int = 0
    temps: float = 0.0  # temps total des salles gagnées
    present: bool = True
    vu: float = 0.0
    attente: float = 0.0  # pas de nouvelle photo avant cet instant
    envoi_en_cours: bool = False
    salle_min: int = 0  # première salle jouable après un retour


@dataclass
class Manche:
    numero: int  # 0 à 4
    cible: str
    debut: float
    fin: float
    gagnant: str | None = None
    fermee_a: float | None = None
    photo: Path | None = None


@dataclass
class Salle:
    code: str
    jeu: str
    lieu: str | None
    hote: str
    cree: float
    joueurs: dict[str, Joueur] = field(default_factory=dict)
    statut: str = "attente"  # attente, manche, porte, terminee
    cibles: list[str] = field(default_factory=list)
    manches: list[Manche] = field(default_factory=list)
    en_attente: dict[int, int] = field(default_factory=dict)  # ordre -> manche
    ordre: int = 0
    finie_a: float | None = None
    a_publier: bool = True
    a_enregistrer: bool = False
    id_partie: str = field(default_factory=lambda: uuid.uuid4().hex[:8])


class GestionSalles:
    def __init__(self, horloge=time.time, dossier: str | None = None):
        self.horloge = horloge
        self.dossier = Path(dossier or os.getenv("PHOTOS_DIR", "photos"))
        self.salles: dict[str, Salle] = {}
        self.verrou = threading.Condition()

    # ---------- salle d'attente ----------

    def creer(self, uid: str, jeu: str, lieu: str | None) -> dict:
        if jeu not in ("color", "riddle"):
            raise ErreurJeu(400, "Jeu inconnu")
        if jeu == "riddle" and lieu not in LIEUX:
            raise ErreurJeu(400, "Choisissez un lieu : maison, ecole ou dehors")
        nom = storage.nom_joueur(uid)
        with self.verrou:
            code = self._nouveau_code()
            maintenant = self.horloge()
            salle = Salle(code, jeu, lieu if jeu == "riddle" else None, uid, maintenant)
            salle.joueurs[uid] = Joueur(nom, vu=maintenant)
            self.salles[code] = salle
            return self._etat(salle)

    def rejoindre(self, code: str, uid: str) -> dict:
        nom = storage.nom_joueur(uid)
        with self.verrou:
            salle = self._salle(code)
            joueur = salle.joueurs.get(uid)
            if joueur:
                if not joueur.present:
                    joueur.present = True
                    # Retour après un départ : on reprend à la salle suivante.
                    if salle.statut in ("manche", "porte"):
                        joueur.salle_min = len(salle.manches)
            else:
                if salle.statut != "attente":
                    raise ErreurJeu(409, "La partie a déjà commencé")
                if len(salle.joueurs) >= scoring.JOUEURS_MAX:
                    raise ErreurJeu(409, "La salle est pleine")
                joueur = salle.joueurs[uid] = Joueur(nom)
            joueur.vu = self.horloge()
            salle.a_publier = True
            return self._etat(salle)

    def quitter(self, code: str, uid: str) -> None:
        with self.verrou:
            salle = self._membre(code, uid)
            if salle.statut == "attente":
                del salle.joueurs[uid]
                if not salle.joueurs:
                    self._supprimer(salle)
                    return
            else:
                salle.joueurs[uid].present = False
            if salle.hote == uid:
                self._changer_hote(salle)
            salle.a_publier = True

    def demarrer(self, code: str, uid: str) -> dict:
        with self.verrou:
            salle = self._membre(code, uid)
            if salle.hote != uid:
                raise ErreurJeu(403, "Seul l'hôte peut démarrer")
            if salle.statut != "attente":
                raise ErreurJeu(409, "La partie a déjà commencé")
            if sum(j.present for j in salle.joueurs.values()) < scoring.JOUEURS_MIN:
                raise ErreurJeu(409, "Il faut au moins 2 joueurs")
            salle.cibles = scoring.tirer_cibles(salle.jeu, salle.lieu)
            self._ouvrir_manche(salle)
            return self._etat(salle)

    def etat(self, code: str, uid: str) -> dict:
        with self.verrou:
            salle = self._membre(code, uid)
            salle.joueurs[uid].vu = self.horloge()
            self._avancer(salle)
            return self._etat(salle)

    # ---------- envoi d'une photo ----------

    def envoyer_photo(self, code: str, uid: str, image: bytes) -> dict:
        # 1. À la réception : contrôles et numéro d'ordre.
        with self.verrou:
            salle = self._membre(code, uid)
            self._avancer(salle)
            joueur = salle.joueurs[uid]
            recu = joueur.vu = self.horloge()
            if salle.statut != "manche":
                raise ErreurJeu(409, "Aucune salle ouverte")
            manche = salle.manches[-1]
            if recu > manche.fin:
                raise ErreurJeu(409, "Temps écoulé")
            if not joueur.present or manche.numero < joueur.salle_min:
                raise ErreurJeu(409, "Vous reprendrez à la salle suivante")
            if joueur.envoi_en_cours:
                raise ErreurJeu(429, "Votre photo précédente est en cours d'analyse")
            if recu < joueur.attente:
                raise ErreurJeu(429, "Attendez 3 secondes avant de réessayer")
            joueur.envoi_en_cours = True
            joueur.tentatives += 1
            salle.ordre += 1
            ordre = salle.ordre
            salle.en_attente[ordre] = manche.numero

        try:
            # 2. Analyse hors verrou : les autres joueurs ne sont pas bloqués.
            correct = scoring.photo_correcte(salle.jeu, manche.cible, reconnaitre(image))

            # 3. Décision.
            with self.verrou:
                if not correct:
                    joueur.attente = self.horloge() + scoring.DELAI_REESSAI
                    return {"correct": False, "gagne": False, "points": 0,
                            "reessayer_dans": scoring.DELAI_REESSAI}
                # Une photo reçue avant la mienne et encore en analyse est
                # prioritaire : on attend son résultat.
                self.verrou.wait_for(
                    lambda: manche.gagnant is not None or not any(
                        o < ordre and n == manche.numero
                        for o, n in salle.en_attente.items()
                    )
                )
                if manche.gagnant is not None or manche.fermee_a is not None:
                    return {"correct": True, "gagne": False, "points": 0}
                points = scoring.POINTS[manche.numero]
                manche.gagnant = uid
                joueur.points += points
                joueur.temps += recu - manche.debut
                if salle.jeu == "color":
                    manche.photo = self._sauver_photo(salle.code, manche.numero, image)
                self._fermer_manche(salle)
                return {"correct": True, "gagne": True, "points": points}
        finally:
            with self.verrou:
                salle.en_attente.pop(ordre, None)
                joueur.envoi_en_cours = False
                self.verrou.notify_all()

    # ---------- résultats et galerie ----------

    def resultats(self, code: str, uid: str) -> dict:
        with self.verrou:
            salle = self._membre(code, uid)
            self._avancer(salle)
            if salle.statut != "terminee":
                raise ErreurJeu(409, "La partie n'est pas terminée")
            return {
                "classement": scoring.classement(salle.joueurs),
                "galerie": [
                    {"salle": m.numero + 1, "cible": m.cible, "uid": m.gagnant,
                     "url": f"/rooms/{code}/photos/{m.numero + 1}"}
                    for m in salle.manches if m.photo
                ],
            }

    def photo(self, code: str, uid: str, numero: int) -> Path:
        with self.verrou:
            salle = self._membre(code, uid)
            for m in salle.manches:
                if m.numero + 1 == numero and m.photo:
                    return m.photo
        raise ErreurJeu(404, "Photo introuvable")

    # ---------- temps qui passe ----------

    def tick(self) -> None:
        """Appelé plusieurs fois par seconde : minuteurs, Firestore, nettoyage."""
        with self.verrou:
            maintenant = self.horloge()
            for salle in list(self.salles.values()):
                self._avancer(salle)
                self._verifier_hote(salle, maintenant)
                limite = (salle.finie_a + DUREE_SALLE_FINIE if salle.finie_a
                          else salle.cree + DUREE_SALLE_INACTIVE)
                if maintenant > limite:
                    self._supprimer(salle)
            a_publier = [(s, self._etat(s)) for s in self.salles.values() if s.a_publier]
            for salle, _ in a_publier:
                salle.a_publier = False
            a_enregistrer = [s for s in self.salles.values() if s.a_enregistrer]

        # Les écritures réseau se font hors verrou.
        for salle, etat in a_publier:
            try:
                storage.publier_salle(salle.code, etat)
            except Exception:
                journal.exception("Publication de la salle %s", salle.code)
                salle.a_publier = True
        for salle in a_enregistrer:
            try:
                storage.enregistrer_partie(salle.code, salle.jeu, [
                    {"uid": uid, "nom": j.nom, "points": j.points,
                     "tentatives": j.tentatives, "id_partie": salle.id_partie}
                    for uid, j in salle.joueurs.items()
                ])
                salle.a_enregistrer = False
            except Exception:
                journal.exception("Enregistrement de la partie %s", salle.code)

    # ---------- interne (verrou déjà pris) ----------

    def _nouveau_code(self) -> str:
        while True:
            code = "".join(secrets.choice(ALPHABET) for _ in range(6))
            if code not in self.salles:
                return code

    def _salle(self, code: str) -> Salle:
        salle = self.salles.get(code.upper())
        if salle is None:
            raise ErreurJeu(404, "Code inconnu")
        return salle

    def _membre(self, code: str, uid: str) -> Salle:
        salle = self._salle(code)
        if uid not in salle.joueurs:
            raise ErreurJeu(403, "Vous n'êtes pas dans cette salle")
        return salle

    def _ouvrir_manche(self, salle: Salle) -> None:
        numero = len(salle.manches)
        debut = self.horloge()
        salle.manches.append(
            Manche(numero, salle.cibles[numero], debut, debut + scoring.DUREES[numero]))
        salle.statut = "manche"
        salle.a_publier = True

    def _fermer_manche(self, salle: Salle) -> None:
        salle.manches[-1].fermee_a = self.horloge()
        salle.statut = "porte"
        salle.a_publier = True

    def _avancer(self, salle: Salle) -> None:
        if salle.statut not in ("manche", "porte"):
            return
        manche = salle.manches[-1]
        maintenant = self.horloge()
        if salle.statut == "manche":
            # Une photo arrivée à temps mais encore en analyse reste valable.
            if maintenant > manche.fin and manche.numero not in salle.en_attente.values():
                self._fermer_manche(salle)
        elif maintenant >= manche.fermee_a + scoring.PAUSE_PORTE:
            if len(salle.manches) < scoring.NB_SALLES:
                self._ouvrir_manche(salle)
            else:
                salle.statut = "terminee"
                salle.finie_a = maintenant
                salle.a_publier = salle.a_enregistrer = True

    def _changer_hote(self, salle: Salle) -> None:
        for uid, joueur in salle.joueurs.items():
            if uid != salle.hote and joueur.present:
                salle.hote = uid
                salle.a_publier = True
                return

    def _verifier_hote(self, salle: Salle, maintenant: float) -> None:
        """Hôte silencieux (application fermée) : un joueur actif le remplace."""
        if salle.statut == "terminee" or maintenant - salle.joueurs[salle.hote].vu <= ABSENCE_HOTE:
            return
        for uid, joueur in salle.joueurs.items():
            if joueur.present and maintenant - joueur.vu <= ABSENCE_HOTE:
                salle.hote = uid
                salle.a_publier = True
                return

    def _sauver_photo(self, code: str, numero: int, image: bytes) -> Path:
        dossier = self.dossier / code
        dossier.mkdir(parents=True, exist_ok=True)
        chemin = dossier / f"salle{numero + 1}.jpg"
        chemin.write_bytes(image)
        return chemin

    def _supprimer(self, salle: Salle) -> None:
        self.salles.pop(salle.code, None)
        shutil.rmtree(self.dossier / salle.code, ignore_errors=True)
        try:
            storage.supprimer_salle(salle.code)
        except Exception:
            journal.exception("Suppression de la salle %s", salle.code)

    def _etat(self, salle: Salle) -> dict:
        """Ce que les joueurs ont le droit de voir. Instants en millisecondes."""
        etat = {
            "code": salle.code,
            "jeu": salle.jeu,
            "lieu": salle.lieu,
            "statut": salle.statut,
            "hote": salle.hote,
            "joueurIds": list(salle.joueurs),
            "joueurs": [
                {"uid": uid, "nom": j.nom, "points": j.points, "present": j.present}
                for uid, j in salle.joueurs.items()
            ],
            "nbSalles": scoring.NB_SALLES,
            "maintenant": int(self.horloge() * 1000),
            "manche": None,
        }
        if salle.manches:
            m = salle.manches[-1]
            manche = {
                "numero": m.numero + 1,
                "tresor": m.numero + 1 == scoring.NB_SALLES,
                "points": scoring.POINTS[m.numero],
                "fin": int(m.fin * 1000),
                "gagnant": m.gagnant,
            }
            if salle.jeu == "color":
                manche["couleur"] = m.cible
                manche["texte"] = COULEURS[m.cible]
            else:
                manche["texte"] = ENIGMES[m.cible]
                if m.fermee_a is not None:
                    manche["reponse"] = m.cible  # révélée après la salle
            etat["manche"] = manche
        if salle.statut == "terminee":
            etat["classement"] = scoring.classement(salle.joueurs)
        return etat


gestion = GestionSalles()
