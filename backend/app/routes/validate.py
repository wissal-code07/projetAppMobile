from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

from app.firebase import current_user
from app.services.scoring import find_game, is_correct

router = APIRouter()


class ValidateRequest(BaseModel):
    jeu: str
    cible: str
    label: str
    confiance: float


@router.post("/validate")
def validate(body: ValidateRequest, uid: str = Depends(current_user)):
    game = find_game(body.jeu, body.cible)
    if game is None:
        raise HTTPException(404, "Jeu ou cible inconnu")
    correct = is_correct(body.cible, body.label, body.confiance)
    return {"correct": correct, "points": game["points"] if correct else 0}
