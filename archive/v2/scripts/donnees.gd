class_name Donnees
## Toutes les données du jeu. Un chiffre = un visage : le 7, c'est toujours Lola.

## [nom, numéro du portrait et du modèle]
const PERSOS := {1: ["Bruno", 0], 2: ["Ling", 3], 3: ["Josiane", 5], 4: ["Suzon", 9], 5: ["Nora", 11], 6: ["Hugo", 12], 7: ["Lola", 15], 8: ["Moussa", 18], 9: ["Awa", 21], 10: ["Zoé", 23]}
const DEPART := [1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6]
static func couleur(v: int) -> Color: return Color("2f6fe0") if v <= 3 else (Color("f0ab2e") if v <= 6 else Color("e8503a"))
static func perso(v: int) -> int: return PERSOS[clampi(v, 1, 10)][1]
static func nom(v: int) -> String: return PERSOS[clampi(v, 1, 10)][0]

## Remplaçants : un seul effet, une seule phrase. ech = échelon à partir duquel on peut le croiser (0 = premier)
const REMP := {
	"supporter": {"nom": "Le Supporter", "txt": "Le multiplicateur commence avec +1.", "rar": 1, "ech": 0},
	"boulanger": {"nom": "Le Boulanger", "txt": "Au tir : +5 points.", "rar": 1, "ech": 0},
	"capitaine": {"nom": "Le Capitaine", "txt": "Adversaire battu : +4 points de plus.", "rar": 1, "ech": 0},
	"magicien": {"nom": "Le Magicien", "txt": "Dé réussi : +10 points.", "rar": 1, "ech": 0},
	"mamie": {"nom": "Mamie Paulette", "txt": "Tes 1 et tes 2 battent tout le monde.", "rar": 2, "ech": 1},
	"jumelles": {"nom": "Les Jumelles", "txt": "Une-deux : +2 au multiplicateur au lieu de +1.", "rar": 2, "ech": 1},
	"kine": {"nom": "Le Kiné", "txt": "Le premier dé perdu du match est sauvé.", "rar": 2, "ech": 1},
	"alpiniste": {"nom": "L'Alpiniste", "txt": "Juste un de plus que la carte d'avant : +1 au multiplicateur.", "rar": 2, "ech": 1},
	"chat": {"nom": "Le Chat noir", "txt": "Le dé a une face rouge de moins.", "rar": 2, "ech": 2},
	"geant": {"nom": "Le Géant", "txt": "+1 carte en main.", "rar": 2, "ech": 2},
	"videur": {"nom": "Le Videur", "txt": "Un adversaire de moins sur le terrain.", "rar": 3, "ech": 3},
	"legende": {"nom": "La Légende", "txt": "Tir depuis la dernière zone : ×2.", "rar": 3, "ech": 3},
}
const GARDIENS := {
	"chat": {"nom": "Le Chat", "txt": "Une carte de moins en main."},
	"mur": {"nom": "Le Mur", "txt": "Tes 1 et tes 2 ne rapportent aucun point."},
	"pieuvre": {"nom": "La Pieuvre", "txt": "Un adversaire de plus."},
	"miroir": {"nom": "La Sorcière", "txt": "Les une-deux ne multiplient plus."},
	"robot": {"nom": "Le Robot", "txt": "Un tir de moins."},
	"glacon": {"nom": "Le Yéti", "txt": "La dernière zone est gelée."},
	"sumo": {"nom": "Le Sumo", "txt": "Il reprend des forces après chaque tir."},
	"brume": {"nom": "Le Spectre", "txt": "Tous les adversaires ont 1 de plus."},
	"astro": {"nom": "L'Astronaute", "txt": "Un tir de moins, un adversaire de plus."},
}
const POOL_BOSS := [[], ["chat", "mur"], ["pieuvre", "miroir"], ["robot", "glacon"], ["sumo", "brume"], ["pieuvre", "miroir", "robot"], ["glacon", "sumo", "brume"], ["astro"]]
const NOMS_GARDIENS := ["Marcel", "Ginette", "Kevin", "Olga", "Babacar", "Rosa", "Dédé", "Yuki", "Fernand", "Leïla", "Igor", "Simone", "Paco", "Astrid", "Momo", "Colette"]

## Huit échelons de deux matchs. pv = force du gardien, n = adversaires, min/max = leurs chiffres
const ECHELONS := [
	{"nom": "La Cour d'école", "pv": [150, 210], "n": [3, 4], "min": 3, "max": 7, "sol": "2fa6a0", "sol2": "2a9993", "ligne": "f6f3e6", "ciel": "bfe9e2", "bord": "c98a4b"},
	{"nom": "Le Village", "pv": [270, 330], "n": [4, 4], "min": 4, "max": 8, "sol": "4fae5a", "sol2": "46a052", "ligne": "f8f6ea", "ciel": "cfeec6", "bord": "b9743c"},
	{"nom": "La Plage", "pv": [400, 460], "n": [4, 5], "min": 5, "max": 9, "sol": "f0c878", "sol2": "e9bd69", "ligne": "fffaf0", "ciel": "a9e2f2", "bord": "4aa3b8"},
	{"nom": "La Ville", "pv": [540, 620], "n": [5, 5], "min": 6, "max": 9, "sol": "ee7a44", "sol2": "e56e39", "ligne": "fff1de", "ciel": "ffd9b0", "bord": "5a3d6e"},
	{"nom": "La Montagne", "pv": [700, 790], "n": [5, 6], "min": 6, "max": 10, "sol": "9fc9ea", "sol2": "91bee2", "ligne": "ffffff", "ciel": "e3f0fb", "bord": "6b5a4c"},
	{"nom": "La Grande Nuit", "pv": [880, 980], "n": [6, 6], "min": 7, "max": 10, "sol": "33408f", "sol2": "2c3882", "ligne": "cfe0ff", "ciel": "1a2152", "bord": "f2b63c"},
	{"nom": "Le Volcan", "pv": [1100, 1220], "n": [6, 7], "min": 7, "max": 11, "sol": "8f2f3a", "sol2": "832833", "ligne": "ffd9a0", "ciel": "4a1626", "bord": "2f2430"},
	{"nom": "La Lune", "pv": [1350, 1500], "n": [7, 7], "min": 8, "max": 11, "sol": "8d86b8", "sol2": "827bae", "ligne": "f7f3ff", "ciel": "1b1636", "bord": "e6def5"},
]
## Ce qu'on peut gagner après un but, en plus des recrues et des remplaçants
const CADEAUX := {
	"muscu": {"nom": "Musculation", "txt": "+2 à une carte.", "ico": "haltere"},
	"jumeau": {"nom": "Le jumeau", "txt": "Copie une carte. Vive les une-deux !", "ico": "double"},
	"adieu": {"nom": "Transfert", "txt": "Une carte quitte l'équipe.", "ico": "valise"},
}
