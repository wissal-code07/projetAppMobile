# API du backend

Version provisoire, à remplacer ou valider par M4. Toutes les requêtes et réponses sont en JSON.
Sauf `/health`, chaque requête porte l'en-tête `Authorization: Bearer <jeton Firebase>`.

## GET /games
Réponse : `[{"id": "plantes", "nom": "...", "points": 10, "cibles": [{"id": "daisy", "nom": "Marguerite", "image": "..."}]}]`

## POST /classify
Requête : `{"image_base64": "..."}`
Réponse : `{"label": "daisy", "confiance": 0.92}`

## POST /validate
Requête : `{"jeu": "plantes", "cible": "daisy", "label": "daisy", "confiance": 0.92}`
Réponse : `{"correct": true, "points": 10}`

## POST /results
Requête : `{"jeu": "plantes", "cible": "daisy", "tentatives": 2, "reussi": true}`
Réponse : `{"score": 10}`

Le score est calculé par le serveur, l'application ne l'envoie pas.
