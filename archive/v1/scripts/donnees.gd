class_name Donnees
## Toutes les données du jeu : joueurs, remplaçants, gardiens, échelons, entraînements.

const POSTES := {"D": "Défenseur", "M": "Milieu", "A": "Attaquant"}
const COULEURS := {"D": Color("2f6fe0"), "M": Color("f0ab2e"), "A": Color("e8503a")}

## 24 joueurs de départ : [poste, valeur, nom]. L'apparence est dans donnees/personnages.json
const JOUEURS := [
	["D", 1, "Bruno"], ["D", 1, "Fatou"], ["D", 2, "Gaspard"], ["D", 2, "Ling"], ["D", 3, "Omar"], ["D", 3, "Josiane"], ["D", 4, "Yann"], ["D", 4, "Aïcha"],
	["M", 4, "Pablo"], ["M", 4, "Suzon"], ["M", 5, "Kofi"], ["M", 5, "Nora"], ["M", 6, "Hugo"], ["M", 6, "Mei"], ["M", 7, "Samba"], ["M", 7, "Lola"],
	["A", 7, "Diego"], ["A", 7, "Inès"], ["A", 8, "Moussa"], ["A", 8, "Clara"], ["A", 9, "Tom"], ["A", 9, "Awa"], ["A", 10, "Rayan"], ["A", 10, "Zoé"]]

## Remplaçants : rar 1 commun, 2 rare, 3 légende ; niv = niveau de club qui le débloque
const REMP := {
	"supporter": {"nom": "Le Supporter", "txt": "+1 élan au coup d'envoi.", "rar": 1, "prix": 5, "niv": 1},
	"prof": {"nom": "La Prof de maths", "txt": "Cartes paires : +6 points.", "rar": 1, "prix": 4, "niv": 1},
	"poete": {"nom": "Le Poète", "txt": "Cartes impaires : +6 points.", "rar": 1, "prix": 4, "niv": 1},
	"capitaine": {"nom": "Le Capitaine", "txt": "Défenseurs : +8 points.", "rar": 1, "prix": 4, "niv": 1},
	"factrice": {"nom": "La Factrice", "txt": "Passe en retrait : +15 points.", "rar": 1, "prix": 4, "niv": 1},
	"jardinier": {"nom": "Le Jardinier", "txt": "Défense dans le vent : +5 points.", "rar": 1, "prix": 4, "niv": 1},
	"presidente": {"nom": "La Présidente", "txt": "+4 pièces après chaque match.", "rar": 1, "prix": 5, "niv": 1},
	"coiffeur": {"nom": "Le Coiffeur", "txt": "+2 changements par match.", "rar": 1, "prix": 4, "niv": 1},
	"radin": {"nom": "Le Radin", "txt": "Action gardée : +2 pièces de plus.", "rar": 1, "prix": 4, "niv": 2},
	"mamie": {"nom": "Mamie Paulette", "txt": "Cartes 1, 2 et 3 : +12 points.", "rar": 1, "prix": 4, "niv": 1},
	"fusee": {"nom": "La Fusée", "txt": "Saut de 4 rangs ou plus : +18 points.", "rar": 1, "prix": 4, "niv": 1},
	"boulanger": {"nom": "Le Boulanger", "txt": "Au tir : +{n} points. Monte de 6 par match gagné.", "rar": 1, "prix": 5, "niv": 1, "dep": 6, "pas": 6},
	"metronome": {"nom": "Le Métronome", "txt": "Milieu après un milieu : +1 élan.", "rar": 1, "prix": 5, "niv": 1},
	"coach": {"nom": "L'Entraîneuse", "txt": "Le pressing ne te touche plus.", "rar": 1, "prix": 4, "niv": 1},
	"jumelles": {"nom": "Les Jumelles", "txt": "Une-deux : +2 élan de plus.", "rar": 2, "prix": 6, "niv": 1},
	"dix": {"nom": "Le Numéro 10", "txt": "Chaque carte 10 ou plus : +2 élan.", "rar": 2, "prix": 7, "niv": 1},
	"sprinteuse": {"nom": "La Sprinteuse", "txt": "La première passe est toujours sûre.", "rar": 2, "prix": 6, "niv": 1},
	"geant": {"nom": "Le Géant", "txt": "+1 carte en main.", "rar": 2, "prix": 7, "niv": 1},
	"alpiniste": {"nom": "L'Alpiniste", "txt": "Pile un rang de plus : +1 élan.", "rar": 2, "prix": 6, "niv": 1},
	"fanfare": {"nom": "La Fanfare", "txt": "Dès la 5e carte posée : +2 élan par passe.", "rar": 2, "prix": 7, "niv": 2},
	"arbitre": {"nom": "L'Arbitre", "txt": "La défense contient 2 fautes de plus.", "rar": 2, "prix": 6, "niv": 1},
	"tireur": {"nom": "Le Tireur", "txt": "Coup franc : +30 points de plus.", "rar": 2, "prix": 6, "niv": 1},
	"volant": {"nom": "Le Goal volant", "txt": "Finir par un défenseur : ×3.", "rar": 2, "prix": 7, "niv": 3},
	"cheffe": {"nom": "La Cheffe d'orchestre", "txt": "Les trois postes dans l'action : ×1,5.", "rar": 2, "prix": 7, "niv": 2},
	"banquier": {"nom": "Le Banquier", "txt": "Au tir : +1 élan par tranche de 8 pièces.", "rar": 2, "prix": 6, "niv": 3},
	"collection": {"nom": "La Collectionneuse", "txt": "Au tir : +1 élan par remplaçant sur le banc.", "rar": 2, "prix": 7, "niv": 2},
	"kine": {"nom": "Le Kiné", "txt": "Le premier tacle du match est évité.", "rar": 2, "prix": 7, "niv": 1},
	"voyante": {"nom": "La Voyante", "txt": "Tu vois les 2 premières cartes de la défense.", "rar": 2, "prix": 7, "niv": 3},
	"sauveur": {"nom": "Le Sauveur", "txt": "Dernière action du match : ×2.", "rar": 2, "prix": 6, "niv": 1},
	"chat": {"nom": "Le Chat noir", "txt": "Un tacle sur trois glisse.", "rar": 2, "prix": 7, "niv": 4},
	"buteuse": {"nom": "La Buteuse", "txt": "Finir par un attaquant : ×3 au lieu de ×2.", "rar": 3, "prix": 9, "niv": 4},
	"videur": {"nom": "Le Videur", "txt": "La défense contient 1 tacle de moins.", "rar": 3, "prix": 9, "niv": 2},
	"fantome": {"nom": "Le Fantôme", "txt": "Passe en retrait : toujours sûre.", "rar": 3, "prix": 9, "niv": 5},
	"magicien": {"nom": "Le Magicien", "txt": "Copie le remplaçant à sa droite.", "rar": 3, "prix": 10, "niv": 5},
	"legende": {"nom": "La Légende", "txt": "Tous tes tirs : ×2.", "rar": 3, "prix": 12, "niv": 6},
	"boule": {"nom": "La Boule de neige", "txt": "Au tir : +{n} élan. Monte de 1 par match gagné.", "rar": 3, "prix": 9, "niv": 3, "dep": 1, "pas": 1},
}

const GARDIENS := {
	"mur": {"nom": "Le Mur", "txt": "Les défenseurs ne rapportent aucun point."},
	"pieuvre": {"nom": "La Pieuvre", "txt": "La défense contient 1 tacle de plus."},
	"brume": {"nom": "Le Spectre", "txt": "Tu ne vois plus ce qu'il reste dans la défense."},
	"robot": {"nom": "Le Robot", "txt": "Une action de moins."},
	"glacon": {"nom": "Le Yéti", "txt": "Aucun changement possible."},
	"chat": {"nom": "Le Chat", "txt": "Une carte de moins en main."},
	"sumo": {"nom": "Le Sumo", "txt": "Il récupère un dixième de sa force après chaque tir."},
	"miroir": {"nom": "La Sorcière", "txt": "Une passe en retrait coûte 1 élan."},
	"astro": {"nom": "L'Astronaute", "txt": "Une action de moins et 1 tacle de plus."},
}
const POOL_BOSS := [["chat", "miroir"], ["mur", "miroir", "chat"], ["sumo", "brume", "mur"], ["pieuvre", "glacon", "brume"], ["glacon", "sumo", "robot"], ["robot", "pieuvre", "brume"], ["pieuvre", "mur", "sumo", "robot"], ["astro"]]
const NOMS_GARDIENS := ["Marcel", "Ginette", "Kevin", "Olga", "Babacar", "Rosa", "Dédé", "Yuki", "Fernand", "Leïla", "Igor", "Simone", "Paco", "Astrid", "Momo", "Colette"]

## Les huit échelons : nom, force de base du gardien, tacles dans la défense, couleurs du terrain
const ECHELONS := [
	{"nom": "La Cour d'école", "pv": 60, "tacles": 1, "sol": "2fa6a0", "sol2": "2a9993", "ligne": "f6f3e6", "ciel": "bfe9e2", "bord": "c98a4b"},
	{"nom": "Le Village", "pv": 130, "tacles": 2, "sol": "4fae5a", "sol2": "46a052", "ligne": "f8f6ea", "ciel": "cfeec6", "bord": "b9743c"},
	{"nom": "La Plage", "pv": 250, "tacles": 3, "sol": "f0c878", "sol2": "e9bd69", "ligne": "fffaf0", "ciel": "a9e2f2", "bord": "4aa3b8"},
	{"nom": "La Ville", "pv": 430, "tacles": 3, "sol": "ee7a44", "sol2": "e56e39", "ligne": "fff1de", "ciel": "ffd9b0", "bord": "5a3d6e"},
	{"nom": "La Montagne", "pv": 740, "tacles": 3, "sol": "9fc9ea", "sol2": "91bee2", "ligne": "ffffff", "ciel": "e3f0fb", "bord": "6b5a4c"},
	{"nom": "La Grande Nuit", "pv": 1200, "tacles": 4, "sol": "33408f", "sol2": "2c3882", "ligne": "cfe0ff", "ciel": "1a2152", "bord": "f2b63c"},
	{"nom": "Le Volcan", "pv": 1900, "tacles": 4, "sol": "8f2f3a", "sol2": "832833", "ligne": "ffd9a0", "ciel": "4a1626", "bord": "2f2430"},
	{"nom": "La Lune", "pv": 3000, "tacles": 4, "sol": "8d86b8", "sol2": "827bae", "ligne": "f7f3ff", "ciel": "1b1636", "bord": "e6def5"},
]
const PALIERS := [1.0, 1.45, 2.1]   # match 1, match 2, grand match

const ENTRAINEMENTS := {
	"muscu": {"nom": "Musculation", "txt": "+2 rangs à une carte.", "n": 1, "ico": "haltere"},
	"jumeau": {"nom": "Le jumeau", "txt": "Copie une carte.", "n": 1, "ico": "double"},
	"adieu": {"nom": "Transfert", "txt": "Retire jusqu'à 2 cartes.", "n": 2, "ico": "valise"},
	"dore": {"nom": "Crampons dorés", "txt": "Une carte donne +1 élan de plus.", "n": 1, "ico": "etoile"},
	"tibia": {"nom": "Protège-tibias", "txt": "Une carte ne peut plus être taclée.", "n": 1, "ico": "bouclier"},
	"brillant": {"nom": "Maillot neuf", "txt": "2 cartes gagnent +10 points.", "n": 2, "ico": "maillot"},
	"attaque": {"nom": "Tout devant", "txt": "Une carte devient attaquante.", "n": 1, "ico": "ballon"},
}
const EDITIONS := {"dore": "+1 élan", "tibia": "Jamais taclée", "brillant": "+10 points"}

## Clubs de départ (débloqués avec le niveau de club)
const CLUBS := {
	"quartier": {"nom": "L'Équipe du quartier", "txt": "Équilibrée. Parfaite pour commencer.", "niv": 1},
	"jumeaux": {"nom": "Les Jumeaux", "txt": "Que des 3, 5, 7 et 9 : des une-deux partout.", "niv": 2},
	"costauds": {"nom": "Les Costauds", "txt": "Un tacle de moins, mais seulement 4 attaquants.", "niv": 4},
	"fusees": {"nom": "Les Fusées", "txt": "Commence avec La Fusée et 5 changements, mais 4 cartes en main.", "niv": 6},
}
const NIVEAUX := [0, 3, 8, 15, 24, 36, 50, 70, 95, 125]   # buts marqués pour chaque niveau de club

static func niveau(buts: int) -> int:
	var n := 0
	for s in NIVEAUX:
		if buts >= s: n += 1
	return n
static func texte_remp(id: String, n := 0) -> String:
	return String(REMP[id].txt).replace("{n}", str(n if n > 0 else REMP[id].get("dep", 0)))
static func debloques_au(niv: int) -> Array:
	var l := []
	for id in REMP: if REMP[id].niv == niv: l.append(REMP[id].nom)
	for id in CLUBS: if CLUBS[id].niv == niv and niv > 1: l.append(CLUBS[id].nom)
	return l
