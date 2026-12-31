import asyncio
import contextlib
import logging
import shutil

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse

from app.routes import classify, games, rooms
from app.services.rooms import ErreurJeu, gestion


async def horloge_du_jeu():
    while True:
        try:
            await asyncio.to_thread(gestion.tick)
        except Exception:
            logging.getLogger("jeu").exception("Erreur dans l'horloge")
        await asyncio.sleep(0.3)


@contextlib.asynccontextmanager
async def cycle_de_vie(app: FastAPI):
    # Les parties sont en mémoire : les anciennes photos ne servent plus.
    shutil.rmtree(gestion.dossier, ignore_errors=True)
    tache = asyncio.create_task(horloge_du_jeu())
    yield
    tache.cancel()


app = FastAPI(title="Projet Système Mobile", lifespan=cycle_de_vie)

for module in (games, classify, rooms):
    app.include_router(module.router)


@app.exception_handler(ErreurJeu)
def erreur_jeu(request: Request, erreur: ErreurJeu):
    return JSONResponse({"detail": erreur.message}, status_code=erreur.statut)


@app.get("/health")
def health():
    return {"status": "ok"}
