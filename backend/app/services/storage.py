"""Enregistrement des parties dans Firestore. Responsable : M4."""
from firebase_admin import firestore

from app.firebase import dev_mode, init_firebase


def save_game(uid: str, jeu: str, tentatives: int, score: int) -> None:
    if dev_mode():
        return
    init_firebase()
    db = firestore.client()
    user = db.collection("users").document(uid).get().to_dict() or {}
    nom_complet = f"{user.get('prenom', '')} {user.get('nom', '')}".strip()

    # Les deux écritures passent ensemble, le classement reste donc à jour.
    batch = db.batch()
    batch.set(
        db.collection("parties").document(),
        {
            "uid": uid,
            "jeu": jeu,
            "date": firestore.SERVER_TIMESTAMP,
            "tentatives": tentatives,
            "score": score,
        },
    )
    batch.set(
        db.collection("classement").document(uid),
        {"nomComplet": nom_complet, "points": firestore.Increment(score)},
        merge=True,
    )
    batch.commit()
