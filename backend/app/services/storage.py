"""Firestore : état des salles en direct, historique et classement. Responsable : M4."""
from firebase_admin import firestore

from app.firebase import dev_mode, init_firebase


def _db():
    init_firebase()
    return firestore.client()


def nom_joueur(uid: str) -> str:
    if dev_mode():
        return uid
    user = _db().collection("users").document(uid).get().to_dict() or {}
    return f"{user.get('prenom', '')} {user.get('nom', '')}".strip() or "Joueur"


def publier_salle(code: str, etat: dict) -> None:
    """Les téléphones écoutent rooms/{code}."""
    if not dev_mode():
        _db().collection("rooms").document(code).set(etat)


def supprimer_salle(code: str) -> None:
    if not dev_mode():
        _db().collection("rooms").document(code).delete()


def enregistrer_partie(code: str, jeu: str, joueurs: list[dict]) -> None:
    """Écrit l'historique et le classement général, en une seule fois."""
    if dev_mode():
        return
    db = _db()
    batch = db.batch()
    for j in joueurs:
        # Identifiant fixe par partie et joueur.
        batch.set(
            db.collection("parties").document(f"{code}_{j['id_partie']}_{j['uid']}"),
            {
                "uid": j["uid"],
                "jeu": jeu,
                "date": firestore.SERVER_TIMESTAMP,
                "tentatives": j["tentatives"],
                "score": j["points"],
            },
        )
        batch.set(
            db.collection("classement").document(j["uid"]),
            {"nomComplet": j["nom"], "points": firestore.Increment(j["points"])},
            merge=True,
        )
    batch.commit()
