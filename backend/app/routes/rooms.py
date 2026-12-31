"""API des salles. Responsable : M4."""
import base64
import binascii

from fastapi import APIRouter, Depends
from fastapi.responses import FileResponse
from pydantic import BaseModel

from app.firebase import current_user
from app.services.rooms import ErreurJeu, gestion

router = APIRouter(prefix="/rooms", tags=["salles"])

TAILLE_MAX = 8 * 1024 * 1024


class Creation(BaseModel):
    jeu: str
    lieu: str | None = None


class Photo(BaseModel):
    image_base64: str


@router.post("")
def creer(body: Creation, uid: str = Depends(current_user)):
    return gestion.creer(uid, body.jeu, body.lieu)


@router.post("/{code}/join")
def rejoindre(code: str, uid: str = Depends(current_user)):
    return gestion.rejoindre(code, uid)


@router.post("/{code}/leave")
def quitter(code: str, uid: str = Depends(current_user)):
    gestion.quitter(code, uid)
    return {"ok": True}


@router.post("/{code}/start")
def demarrer(code: str, uid: str = Depends(current_user)):
    return gestion.demarrer(code, uid)


@router.get("/{code}")
def etat(code: str, uid: str = Depends(current_user)):
    return gestion.etat(code, uid)


@router.post("/{code}/photo")
def envoyer_photo(code: str, body: Photo, uid: str = Depends(current_user)):
    try:
        image = base64.b64decode(body.image_base64, validate=True)
    except binascii.Error:
        raise ErreurJeu(400, "Image invalide")
    if not image or len(image) > TAILLE_MAX:
        raise ErreurJeu(400, "Image vide ou trop grande")
    return gestion.envoyer_photo(code, uid, image)


@router.get("/{code}/results")
def resultats(code: str, uid: str = Depends(current_user)):
    return gestion.resultats(code, uid)


@router.get("/{code}/photos/{numero}")
def photo(code: str, numero: int, uid: str = Depends(current_user)):
    return FileResponse(gestion.photo(code, uid, numero), media_type="image/jpeg")
