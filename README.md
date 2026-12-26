# Projet Système Mobile (M2 IV, USTHB 2026/2027)

Application Flutter avec deux jeux de reconnaissance d'images : retrouver une plante, retrouver un objet.
Le jeu des panneaux de signalisation est un bonus.

    mobile (Flutter)  --HTTP/JSON-->  backend (API)  -->  modèle IA préentraîné
          |                               |
          +------ Firebase Auth et Firestore ------+

## Qui travaille où

| Membre | Dossiers |
|---|---|
| M1 Wissal | `mobile/lib/features/auth`, `mobile/lib/features/profile`, `firebase/`, intégration |
| M2 Farah | `mobile/lib/core/theme`, `mobile/lib/features/home`, `games`, `stats`, `plant_game` |
| M3 Lyna | `mobile/lib/features/play` (caméra, envoi, sons, jeu des objets), `mobile/assets/sounds` |
| M4 Kaouther | `backend/app/main.py`, `backend/app/routes`, `backend/app/services/scoring.py`, `docs/api.md` |
| M5 Afnane | `backend/app/services/classifier.py`, `backend/app/routes/classify.py`, `backend/app/games.json`, `backend/models` |
| M6 Rayan | `mobile/lib/features/history`, `leaderboard`, `notifications`, `badges` |

Fichiers communs, à prévenir le groupe avant de modifier : `mobile/pubspec.yaml`, `mobile/lib/main.dart`,
`mobile/lib/core/routes.dart`, `mobile/lib/core/api_service.dart`, `mobile/lib/models`, `docs/`.

## Installer et lancer

Application :

    cd mobile
    flutter pub get
    flutter run --dart-define=API_URL=http://ADRESSE_IP_DU_PC:8000

Avec l'émulateur Android, l'adresse du PC est `http://10.0.2.2:8000`.

Backend :

    cd backend
    python -m venv venv
    venv\Scripts\activate
    pip install -r requirements.txt
    copy .env.example .env
    uvicorn app.main:app --reload --host 0.0.0.0 --env-file .env

La documentation des API s'ouvre sur `http://localhost:8000/docs`.

## Envoyer sa partie

Une branche par personne, jamais directement sur `main` :

    git clone LIEN_DU_DEPOT
    git checkout -b m2-farah
    (travailler dans ses dossiers)
    git add .
    git commit -m "Ajoute la liste des jeux"
    git push -u origin m2-farah

Ouvrir ensuite une Pull Request sur GitHub. Wissal vérifie et fusionne.

## À ne jamais envoyer

La clé de compte de service Firebase (fichier `.json` téléchargé pour le backend) et le fichier `backend/.env`.
