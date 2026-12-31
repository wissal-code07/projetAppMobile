"""Énigmes de Riddle Hunt et couleurs de Color Hunt. Responsable : M4.

Chaque objet a exactement une énigme. Les identifiants sont les classes
reconnues par le modèle (classifier.OBJETS). La réponse reste sur le serveur.
"""

ENIGMES = {
    "chair": "J'ai quatre pieds mais je ne marche jamais. On se repose sur moi.",
    "bottle": "J'ai un goulot mais je n'ai pas soif. Je garde l'eau pour toi.",
    "cup": "J'ai une anse pour qu'on me tienne, et je réchauffe les matins avec du café.",
    "spoon": "Je plonge dans la soupe sans jamais la goûter.",
    "book": "J'ai des feuilles mais je ne suis pas un arbre. Je raconte sans parler.",
    "clock": "J'ai des aiguilles mais je ne couds pas. Je te dis quelque chose toute la journée.",
    "remote": "Avec mes boutons, je commande un écran sans le toucher.",
    "scissors": "J'ai deux lames et deux anneaux. Je sépare ce qui était uni.",
    "toothbrush": "J'ai des poils mais je ne suis pas un animal. Je travaille matin et soir.",
    "backpack": "Je vais à l'école sur ton dos et je porte tes affaires.",
    "laptop": "Je m'ouvre comme un livre, mais il me faut de l'électricité.",
    "keyboard": "J'ai beaucoup de touches mais je ne joue pas de musique.",
    "car": "J'ai quatre roues et un volant, et je bois à la station-service.",
    "bicycle": "J'ai deux roues et pas de moteur. Sans tes jambes, je n'avance pas.",
    "bench": "Je reste dehors jour et nuit et j'offre une place à plusieurs passants.",
    "traffic light": "J'ai trois yeux et un seul s'ouvre à la fois. Les voitures m'obéissent.",
    "dog": "Je remue la queue quand je suis content et je garde la maison.",
    "cat": "Je retombe souvent sur mes pattes et je ronronne près de toi.",
}

LIEUX = {
    "maison": ["chair", "bottle", "cup", "spoon", "book", "clock", "remote",
               "scissors", "toothbrush"],
    "ecole": ["backpack", "book", "chair", "laptop", "keyboard", "scissors"],
    "dehors": ["car", "bicycle", "bench", "traffic light", "dog", "cat"],
}
NOMS_LIEUX = {"maison": "Maison", "ecole": "École", "dehors": "Dehors"}

COULEURS = {"red": "Rouge", "blue": "Bleu", "green": "Vert", "yellow": "Jaune"}
