class_name Donnees
## Toutes les données du jeu. Un chiffre = un visage : le 7, c'est toujours Lola.

## [nom, numéro du portrait et du modèle]
const PERSOS := {1: ["Bruno", 0], 2: ["Ling", 3], 3: ["Josiane", 5], 4: ["Suzon", 9], 5: ["Nora", 11], 6: ["Hugo", 12], 7: ["Lola", 15], 8: ["Moussa", 18], 9: ["Awa", 21], 10: ["Zoé", 23]}
const DEPART := [1, 2, 3]
const EQUIPE_MAX := 6
static func couleur(v: int) -> Color: return Color("2f6fe0") if v <= 3 else (Color("f0ab2e") if v <= 6 else Color("e8503a"))
static func perso(v: int) -> int: return PERSOS[clampi(v, 1, 10)][1]
static func nom(v: int) -> String: return PERSOS[clampi(v, 1, 10)][0]

## Remplaçants : un seul effet, une seule phrase. ech = échelon à partir duquel on peut le croiser (0 = premier)
const REMP := {
	"supporter": {"nom": "Le Supporter", "txt": "Le multi commence avec +1.", "rar": 1, "ech": 1},
	"boulanger": {"nom": "Le Boulanger", "txt": "Au tir : +4 points.", "rar": 1, "ech": 1},
	"capitaine": {"nom": "Le Capitaine", "txt": "Adversaire battu : +3 points de plus.", "rar": 1, "ech": 1},
	"mamie": {"nom": "Mamie Paulette", "txt": "Tes 1 battent tout le monde.", "rar": 1, "ech": 1},
	"jumelles": {"nom": "Les Jumelles", "txt": "Une-deux : +2 au multi au lieu de +1.", "rar": 2, "ech": 1},
	"alpiniste": {"nom": "L'Alpiniste", "txt": "Suite : +2 au multi au lieu de +1.", "rar": 2, "ech": 1},
	"kine": {"nom": "Le Kiné", "txt": "Le premier dé perdu du match est sauvé.", "rar": 1, "ech": 2},
	"magicien": {"nom": "Le Magicien", "txt": "Dé réussi : +2 au multi.", "rar": 2, "ech": 2},
	"chat": {"nom": "Le Chat noir", "txt": "Le dé a une face rouge de moins.", "rar": 2, "ech": 2},
	"geant": {"nom": "Le Géant", "txt": "Ta plus grande carte compte double.", "rar": 2, "ech": 3},
	"videur": {"nom": "Le Videur", "txt": "Un adversaire de moins sur le terrain.", "rar": 3, "ech": 3},
	"legende": {"nom": "La Légende", "txt": "Tir depuis la zone ×5 : doublé.", "rar": 3, "ech": 4},
}
const GARDIENS := {
	"mur": {"nom": "Le Mur", "txt": "Tes 1 et tes 2 ne rapportent aucun point."},
	"miroir": {"nom": "La Sorcière", "txt": "Les une-deux n'ajoutent plus de multi."},
	"pieuvre": {"nom": "La Pieuvre", "txt": "Un adversaire de plus."},
	"chat": {"nom": "Le Chat", "txt": "Ta plus petite carte reste sur le banc."},
	"glacon": {"nom": "Le Yéti", "txt": "Les zones ×4 et ×5 sont gelées."},
	"sumo": {"nom": "Le Sumo", "txt": "Il arrête tout sauf les tirs de ×4 et ×5."},
	"robot": {"nom": "Le Robot", "txt": "Un essai de moins."},
	"brume": {"nom": "Le Spectre", "txt": "Tous les adversaires ont 1 de plus."},
	"astro": {"nom": "L'Astronaute", "txt": "Un essai de moins, un adversaire de plus."},
}
const POOL_BOSS := [[], ["mur", "miroir"], ["pieuvre", "chat", "miroir"], ["glacon", "robot", "brume"], ["sumo", "pieuvre", "mur"], ["robot", "brume", "chat"], ["glacon", "sumo", "pieuvre"], ["astro"]]
const NOMS_GARDIENS := ["Marcel", "Ginette", "Kevin", "Olga", "Babacar", "Rosa", "Dédé", "Yuki", "Fernand", "Leïla", "Igor", "Simone", "Paco", "Astrid", "Momo", "Colette"]

## Les mécaniques du terrain. Chaque échelon en ajoute une ; le texte s'affiche la première fois.
const NOUVEAUTES := {1: ["etoile", "La case étoile", "La carte posée dessus compte double."], 2: ["tremplin", "Le tremplin", "La passe suivante peut aller à deux cases."], 3: ["changer", "La patrouille", "L'adversaire bouge d'une case après chaque passe."], 4: ["couronne", "Le chef", "Tant qu'il est là, les autres ont +2."]}
## Huit échelons de deux matchs. n = adversaires, min/max = leurs chiffres, exige = part du meilleur tir possible à atteindre
const ECHELONS := [
	{"nom": "La Cour d'école", "n": [2, 3], "min": 2, "max": 4, "exige": [0.82, 0.88], "eto": [0, 0], "tre": [0, 0], "pat": [0, 0], "chef": [0, 0], "flaque": [0, 0], "ref": [42, 72], "sol": "2fa6a0", "sol2": "2a9993", "ligne": "f6f3e6", "ciel": "bfe9e2", "bord": "c98a4b"},
	{"nom": "Le Village", "n": [3, 3], "min": 3, "max": 5, "exige": [0.88, 0.9], "eto": [1, 1], "tre": [0, 0], "pat": [0, 0], "chef": [0, 0], "flaque": [0, 1], "ref": [80, 95], "sol": "4fae5a", "sol2": "46a052", "ligne": "f8f6ea", "ciel": "cfeec6", "bord": "b9743c"},
	{"nom": "La Plage", "n": [3, 4], "min": 3, "max": 6, "exige": [0.9, 0.91], "eto": [0, 1], "tre": [1, 1], "pat": [0, 0], "chef": [0, 0], "flaque": [1, 2], "ref": [130, 165], "sol": "f0c878", "sol2": "e9bd69", "ligne": "fffaf0", "ciel": "a9e2f2", "bord": "4aa3b8"},
	{"nom": "La Ville", "n": [4, 4], "min": 4, "max": 7, "exige": [0.9, 0.92], "eto": [1, 1], "tre": [0, 1], "pat": [1, 2], "chef": [0, 0], "flaque": [0, 1], "ref": [240, 290], "sol": "ee7a44", "sol2": "e56e39", "ligne": "fff1de", "ciel": "ffd9b0", "bord": "5a3d6e"},
	{"nom": "La Montagne", "n": [4, 5], "min": 4, "max": 7, "exige": [0.91, 0.92], "eto": [1, 1], "tre": [1, 1], "pat": [0, 1], "chef": [1, 1], "flaque": [1, 1], "ref": [370, 410], "sol": "9fc9ea", "sol2": "91bee2", "ligne": "ffffff", "ciel": "e3f0fb", "bord": "6b5a4c"},
	{"nom": "La Grande Nuit", "n": [5, 5], "min": 5, "max": 8, "exige": [0.92, 0.93], "eto": [1, 2], "tre": [1, 0], "pat": [2, 2], "chef": [0, 1], "flaque": [1, 1], "ref": [470, 520], "sol": "33408f", "sol2": "2c3882", "ligne": "cfe0ff", "ciel": "1a2152", "bord": "f2b63c"},
	{"nom": "Le Volcan", "n": [5, 5], "min": 5, "max": 9, "exige": [0.93, 0.94], "eto": [1, 1], "tre": [1, 1], "pat": [1, 2], "chef": [1, 1], "flaque": [2, 2], "ref": [640, 720], "sol": "8f2f3a", "sol2": "832833", "ligne": "ffd9a0", "ciel": "4a1626", "bord": "2f2430"},
	{"nom": "La Lune", "n": [5, 5], "min": 6, "max": 10, "exige": [0.94, 0.96], "eto": [1, 2], "tre": [1, 1], "pat": [2, 3], "chef": [1, 1], "flaque": [1, 1], "ref": [800, 950], "sol": "8d86b8", "sol2": "827bae", "ligne": "f7f3ff", "ciel": "1b1636", "bord": "e6def5"},
]
## Talents : on en donne un à une carte
const TALENTS := {
	"costaud": {"nom": "Costaud", "txt": "+3 pour battre un adversaire.", "ico": "haltere"},
	"etoile": {"nom": "Vedette", "txt": "Compte double.", "ico": "etoile"},
	"ailes": {"nom": "Longue passe", "txt": "Se pose jusqu'à deux cases du ballon.", "ico": "ailes"},
	"cameleon": {"nom": "Caméléon", "txt": "Prend le chiffre de la carte d'avant : une-deux garanti.", "ico": "cameleon"},
}
const CADEAUX := {"plus": {"nom": "Entraînement", "txt": "+1 à une carte.", "ico": "haltere"}, "plus2": {"nom": "Stage intensif", "txt": "+2 à une carte.", "ico": "haltere"}}
## Le didacticiel : une petite énigme par mécanique. Cases numérotées par zone (0-2, 3-5, 6-8…), sol 1 étoile, 2 flaque, 3 tremplin
const LECONS := [
	{"nom": "La passe", "txt": "Glisse une carte dans la zone ×1, puis l'autre à côté, dans la zone ×2. Tir = points × multi.", "equipe": [2, 4], "cible": 12},
	{"nom": "Le duel", "txt": "Case 4+ : il faut un 4 ou plus pour s'y poser. Bats l'adversaire et prends son chiffre en points.", "equipe": [1, 5], "adv": {4: 4}, "cible": 20},
	{"nom": "La suite 1, 2, 3", "txt": "Une carte juste au-dessus de la précédente, c'est une suite : +1 multi à chaque fois.", "equipe": [3, 1, 2], "cible": 30},
	{"nom": "Le une-deux", "txt": "Deux fois le même chiffre : UNE-DEUX ! Ça bat n'importe qui, et +1 multi.", "equipe": [3, 3], "adv": {4: 7}, "cible": 39},
	{"nom": "Le dé", "txt": "Chiffre trop petit ? Le dé décide. Un point d'écart, une face rouge. Ici, pas le choix : tente ta chance.", "equipe": [2, 4], "adv": {4: 6}, "cible": 24, "p": .1},
	{"nom": "Première énigme", "txt": "Tout ensemble. Il y a toujours une solution sans le dé : trouve l'ordre et le chemin.", "equipe": [1, 2, 3], "adv": {4: 3, 7: 3}, "cible": 0},
	{"nom": "La case étoile", "txt": "Sur l'étoile, la carte compte double. Qui mérite la place ?", "equipe": [1, 2, 5], "adv": {4: 4}, "sol": {7: 1}, "cible": 0},
	{"nom": "Le tremplin", "txt": "Depuis un tremplin, la passe suivante peut aller à deux cases.", "equipe": [2, 3, 4], "adv": {7: 4}, "sol": {1: 3, 3: 2, 4: 2, 5: 2}, "cible": 0},
	{"nom": "La patrouille", "txt": "Cet adversaire bouge après chaque passe. La flèche montre où il ira.", "equipe": [1, 2, 4], "adv": {3: 4, 7: 5}, "pat": {3: 1}, "cible": 0},
	{"nom": "Le chef", "txt": "Tant que le chef est là, les autres ont +2. Occupe-toi de lui d'abord.", "equipe": [2, 3, 4], "adv": {5: 3, 6: 3}, "chef": 5, "cible": 0},
	{"nom": "Les talents", "txt": "Certaines cartes ont un talent. Costaud : +3 pour battre un adversaire. Longue passe : jusqu'à deux cases du ballon.", "equipe": [[1, "ailes"], [2, "costaud"], 3], "adv": {4: 5, 10: 3}, "cible": 0},
]
