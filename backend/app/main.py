from fastapi import FastAPI

from app.routes import classify, games, results, validate

app = FastAPI(title="Projet Système Mobile")

for module in (games, classify, validate, results):
    app.include_router(module.router)


@app.get("/health")
def health():
    return {"status": "ok"}
