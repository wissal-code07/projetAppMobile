# Structure Firestore

À valider par M1, M4 et M6.

| Collection | Champs | Qui écrit |
|---|---|---|
| `users/{uid}` | nom, prenom, email, dateCreation | l'application (M1) |
| `classement/{uid}` | nomComplet, points | le backend (M4) |
| `rooms/{code}` | voir docs/api.md | le backend (M4) |
| `parties/{id}` | uid, jeu, date, tentatives, score ; `jeu` vaut color ou riddle | le backend (M4) |

Un joueur sans document dans `classement` a 0 point.
Les e-mails restent dans `users`, que chacun lit uniquement pour soi.
