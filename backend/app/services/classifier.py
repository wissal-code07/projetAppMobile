"""Reconnaissance d'objets et de couleurs. Responsable : M5."""
from functools import lru_cache

import cv2
import numpy as np
from ultralytics import YOLO

OBJETS = {"chair", "bottle", "cup", "spoon", "book", "clock", "remote",
          "scissors", "toothbrush", "backpack", "laptop", "keyboard", "car",
          "bicycle", "bench", "traffic light", "dog", "cat"}


@lru_cache
def modele():
    return YOLO("yolo11s-seg.pt")  # téléchargé au premier lancement


def couleur_dominante(pixels) -> str | None:
    h, s, v = pixels[:, 0], pixels[:, 1], pixels[:, 2]
    vif = (s > 80) & (v > 50)
    parts = {
        "red": np.mean(vif & ((h < 10) | (h >= 170))),
        "yellow": np.mean(vif & (h >= 20) & (h < 36)),
        "green": np.mean(vif & (h >= 36) & (h < 86)),
        "blue": np.mean(vif & (h >= 90) & (h < 131)),
    }
    couleur = max(parts, key=parts.get)
    return couleur if parts[couleur] >= 0.35 else None


def analyser_image(image: bytes) -> list[dict]:
    if not image:
        return []
    photo = cv2.imdecode(np.frombuffer(image, np.uint8), cv2.IMREAD_COLOR)
    if photo is None:
        return []
    res = modele()(photo, conf=0.4, retina_masks=True, verbose=False)[0]
    if res.masks is None:
        return []
    hsv = cv2.cvtColor(photo, cv2.COLOR_BGR2HSV)
    objets = []
    for boite, masque in zip(res.boxes, res.masks.data):
        nom = res.names[int(boite.cls)]
        pixels = hsv[masque.cpu().numpy() > 0.5]
        if nom in OBJETS and len(pixels):
            objets.append({"label": nom,
                           "confiance": float(boite.conf),
                           "couleur": couleur_dominante(pixels)})
    return objets