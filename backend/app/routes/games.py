from fastapi import APIRouter, Depends

from app.firebase import current_user
from app.services.scoring import GAMES

router = APIRouter()


@router.get("/games")
def get_games(uid: str = Depends(current_user)):
    return GAMES
