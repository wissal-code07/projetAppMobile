# API du backend (M4)

Toutes les requêtes et réponses sont en JSON. Sauf `/health`, chaque requête porte
`Authorization: Bearer <jeton Firebase>`. Les erreurs ont la forme `{"detail": "message"}`.

| Requête | Corps | Rôle |
|---|---|---|
| `GET /games` | | les deux jeux |
| `POST /rooms` | `{"jeu": "color"}` ou `{"jeu": "riddle", "lieu": "maison"}` | créer (lieux : maison, ecole, dehors) |
| `POST /rooms/{code}/join` | | rejoindre ou revenir |
| `POST /rooms/{code}/leave` | | quitter |
| `POST /rooms/{code}/start` | | démarrer (hôte, 2 joueurs minimum) |
| `GET /rooms/{code}` | | état de la salle |
| `POST /rooms/{code}/photo` | `{"image_base64": "..."}` | envoyer et valider une photo |
| `GET /rooms/{code}/results` | | classement et galerie |
| `GET /rooms/{code}/photos/{n}` | | photo gagnante de la salle n (avec le jeton) |
| `POST /classify` | `{"image_base64": "..."}` | reconnaissance seule (M5) |

## Réponse de /photo
- Fausse : `{"correct": false, "gagne": false, "points": 0, "reessayer_dans": 3}`
- Gagnante : `{"correct": true, "gagne": true, "points": 10}`
- Juste mais trop tard : `{"correct": true, "gagne": false, "points": 0}`
- `409` salle fermée, `429` trop tôt ou analyse en cours.

## État de la salle
Même contenu dans `GET /rooms/{code}` et dans Firestore `rooms/{code}` (à écouter en direct).

`statut` : `attente`, `manche`, `porte` (entre deux salles), `terminee`.
`manche` : `numero`, `tresor`, `points`, `fin` (ms), `gagnant` (uid ou null), `texte`,
`couleur` (Color Hunt), `reponse` (Riddle Hunt, après la salle).

Temps restant : `fin - maintenant`, à calculer à la réception d'un `GET`, puis décompter
sur le téléphone (son horloge peut différer de celle du serveur).

L'application appelle `GET /rooms/{code}` toutes les 5 secondes : sans nouvelles de l'hôte
pendant 20 secondes, un autre joueur devient hôte.

L'historique (`parties`) et le classement général (`classement`) sont écrits par le backend
à la fin de la partie. L'application n'envoie jamais de score.
