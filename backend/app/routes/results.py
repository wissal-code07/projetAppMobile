from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field

from app.firebase import current_user
from app.services.scoring import find_game
from app.services.storage import save_game

router = APIRouter()


class ResultRequest(BaseModel):
    jeu: str
    cible: str
    tentatives: int = Field(ge=1)
    reussi: bool


@router.post("/results")
def save_result(body: ResultRequest, uid: str = Depends(current_user)):
    game = find_game(body.jeu, body.cible)
    if game is None:
        raise HTTPException(404, "Jeu ou cible inconnu")
    score = game["points"] if body.reussi else 0
    save_game(uid, body.jeu, body.tentatives, score)
    return {"score": score}
