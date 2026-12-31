"""Connexion à Firebase : vérification du jeton (M1 et M4)."""
import os

import firebase_admin
from fastapi import Header, HTTPException
from firebase_admin import auth


def dev_mode() -> bool:
    return os.getenv("DEV_MODE") == "1"


def init_firebase() -> None:
    if not firebase_admin._apps:
        firebase_admin.initialize_app()


def current_user(
    authorization: str | None = Header(default=None),
    x_dev_user: str | None = Header(default=None),
) -> str:
    """Renvoie l'uid de l'utilisateur connecté."""
    if dev_mode():
        # En test, l'en-tête X-Dev-User permet de simuler plusieurs joueurs.
        return x_dev_user or "dev-user"
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(401, "Jeton manquant")
    init_firebase()
    try:
        return auth.verify_id_token(authorization.removeprefix("Bearer "))["uid"]
    except (auth.InvalidIdTokenError, ValueError):
        raise HTTPException(401, "Jeton invalide")
