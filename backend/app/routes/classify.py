import base64
import binascii

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

from app.firebase import current_user
from app.services.classifier import classify_image

router = APIRouter()


class ClassifyRequest(BaseModel):
    image_base64: str


@router.post("/classify")
def classify(body: ClassifyRequest, uid: str = Depends(current_user)):
    try:
        image = base64.b64decode(body.image_base64, validate=True)
    except binascii.Error:
        raise HTTPException(400, "Image invalide")
    try:
        label, confiance = classify_image(image)
    except NotImplementedError as error:
        raise HTTPException(501, str(error))
    return {"label": label, "confiance": confiance}
