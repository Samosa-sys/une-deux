class_name Donnees
## Toutes les données du jeu. Un chiffre, quatre visages : ça ne change rien au jeu, c'est juste plus vivant.

## chiffre : [[nom, numéro du portrait et du modèle], …]
const PERSOS := {
	1: [["Bruno", 0], ["Fatou", 1], ["Gaspard", 6], ["Georges", 24]],
	2: [["Ling", 3], ["Émile", 2], ["Samir", 7], ["Aminata", 25]],
	3: [["Josiane", 5], ["Idriss", 4], ["Yasmine", 26], ["Basile", 27]],
	4: [["Suzon", 9], ["Inès", 8], ["Malik", 10], ["Greta", 28]],
	5: [["Nora", 11], ["Mei", 13], ["Kofi", 14], ["Alain", 29]],
	6: [["Hugo", 12], ["Rokia", 30], ["Axel", 31], ["Alix", 32]],
	7: [["Lola", 15], ["Enzo", 16], ["Tom", 17], ["Omar", 33]],
	8: [["Moussa", 18], ["Ingrid", 19], ["Paolo", 34], ["Carmen", 35]],
	9: [["Awa", 21], ["Léo", 20], ["Grace", 36], ["Finn", 37]],
	10: [["Zoé", 23], ["Karim", 22], ["Max", 38], ["Violette", 39]],
}
const VISAGES := 4
const DEPART := [1, 2, 3]
const EQUIPE_MAX := 6
static func couleur(v: int) -> Color: return Color("2f6fe0") if v <= 3 else (Color("f0ab2e") if v <= 6 else Color("e8503a"))
static func perso(v: int, n := 0) -> int: return PERSOS[clampi(v, 1, 10)][n % VISAGES][1]
static func nom(v: int, n := 0) -> String: return PERSOS[clampi(v, 1, 10)][n % VISAGES][0]
static func vignette(v: int, n := 0) -> int: return clampi(v, 1, 10)*100+n % VISAGES      # numéro dans l'album

## Remplaçants : un seul effet, une seule phrase
const REMP := {
	"supporter": {"nom": "Le Supporter", "txt": "Le multi commence avec +1.", "rar": 1},
	"boulanger": {"nom": "Le Boulanger", "txt": "Au tir : +4 points.", "rar": 1},
	"capitaine": {"nom": "Le Capitaine", "txt": "Adversaire battu : +3 points de plus.", "rar": 1},
	"alpiniste": {"nom": "L'Alpiniste", "txt": "Suite : +2 au multi au lieu de +1.", "rar": 2},
	"kine": {"nom": "Le Kiné", "txt": "Le premier dé perdu du match est sauvé.", "rar": 1},
	"mamie": {"nom": "Mamie Paulette", "txt": "Tes 1 battent tout le monde.", "rar": 1},
	"jumelles": {"nom": "Les Jumelles", "txt": "Une-deux : +2 au multi au lieu de +1.", "rar": 2},
	"magicien": {"nom": "Le Magicien", "txt": "Dé réussi : +2 au multi.", "rar": 2},
	"chat": {"nom": "Le Chat noir", "txt": "Le dé a une face rouge de moins.", "rar": 2},
	"geant": {"nom": "Le Géant", "txt": "Ta plus grande carte compte double.", "rar": 2},
	"videur": {"nom": "Le Videur", "txt": "Un adversaire de moins sur le terrain.", "rar": 3},
	"legende": {"nom": "La Légende", "txt": "Tir depuis la zone ×5 : doublé.", "rar": 3},
	"prof": {"nom": "La Prof de maths", "txt": "Tes cartes bleues (1 à 3) : +3 points.", "rar": 1},
	"coiffeur": {"nom": "Le Coiffeur", "txt": "Tes cartes jaunes (4 à 6) : +3 points.", "rar": 1},
	"dix": {"nom": "Le Numéro 10", "txt": "Battre un adversaire pile avec son chiffre : +1 au multi.", "rar": 2},
	"fusee": {"nom": "La Fusée", "txt": "Chaque passe vers l'avant : +2 points.", "rar": 1},
	"metronome": {"nom": "Le Métronome", "txt": "Ta troisième carte posée compte double.", "rar": 1},
	"tireur": {"nom": "Le Tireur", "txt": "Tir depuis la rangée du milieu : +2 au multi.", "rar": 1},
	"sprinteuse": {"nom": "La Sprinteuse", "txt": "Tes 1 et tes 2 vont jusqu'à deux cases.", "rar": 1},
	"jardinier": {"nom": "Le Jardinier", "txt": "Une case étoile de plus sur le terrain.", "rar": 1},
	"poete": {"nom": "Le Poète", "txt": "Une suite marche aussi à l'envers (4 puis 3).", "rar": 2},
	"boule": {"nom": "La Boule de neige", "txt": "Deux adversaires battus d'un coup : +2 au multi.", "rar": 2},
	"factrice": {"nom": "La Factrice", "txt": "Passe à deux cases : +2 au multi.", "rar": 2},
	"coach": {"nom": "L'Entraîneuse", "txt": "Tes cartes à talent : +4 points.", "rar": 2},
	"fanfare": {"nom": "La Fanfare", "txt": "Deux combos d'affilée : +1 au multi.", "rar": 2},
	"radin": {"nom": "Le Radin", "txt": "Au tir : +5 points par carte gardée en main.", "rar": 2},
	"buteuse": {"nom": "La Buteuse", "txt": "La carte qui tire compte triple.", "rar": 2},
	"fantome": {"nom": "Le Fantôme", "txt": "Tu peux te poser sur les flaques.", "rar": 1},
	"collection": {"nom": "La Collectionneuse", "txt": "Quatre chiffres différents posés : +2 au multi.", "rar": 2},
	"voyante": {"nom": "La Voyante", "txt": "Elle montre où commence la solution.", "rar": 2},
	"banquier": {"nom": "Le Banquier", "txt": "+1 au multi tous les 20 points.", "rar": 3},
	"volant": {"nom": "Le Goal volant", "txt": "Tir depuis les zones ×1 à ×3 : +2 au multi.", "rar": 2},
	"sauveur": {"nom": "Le Sauveur", "txt": "Un essai de plus à chaque match.", "rar": 3},
	"cheffe": {"nom": "La Cheffe d'orchestre", "txt": "Tous les adversaires ont 1 de moins.", "rar": 2},
	"presidente": {"nom": "La Présidente", "txt": "Toute l'équipe a joué : +3 au multi.", "rar": 3},
	"arbitre": {"nom": "L'Arbitre", "txt": "Chaque chiffre peut faire deux une-deux.", "rar": 3},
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
const NOUVEAUTES := {1: ["etoile", "La case étoile", "La carte posée dessus compte double."], 2: ["tremplin", "Le tremplin", "La passe suivante peut aller à deux cases."], 3: ["changer", "La patrouille", "L'adversaire bouge d'une case après chaque passe."], 4: ["couronne", "Le chef", "Tant qu'il est là, les autres ont +2."],
	5: ["bouclier", "Le vigile", "Un une-deux ne le bat pas : il faut le bon chiffre."], 6: ["flamme", "Le jaloux", "Il prend +1 à chaque combo que tu fais."], 7: ["masque", "Le copieur", "Il a toujours 1 de plus que ta dernière carte."]}
## Adversaires spéciaux : chacun contre une façon de jouer trop facile. L'ordre suit Partie.VIGILE, JALOUX, COPIEUR, SABOTEUR
const TYPES := [{}, {"nom": "Le vigile", "txt": "Un une-deux ne le bat pas : il faut le bon chiffre.", "ico": "bouclier", "col": "2f6f9f"}, {"nom": "Le jaloux", "txt": "Il prend +1 à chaque combo que tu fais.", "ico": "flamme", "col": "b8405e"}, {"nom": "Le copieur", "txt": "Il a toujours 1 de plus que ta dernière carte.", "ico": "masque", "col": "2f8f7a"}, {"nom": "Le saboteur", "txt": "Tant qu'il est là, tes suites ne donnent pas de multi.", "ico": "ciseaux", "col": "b0692a"}]
const CASES := ["", "Case étoile : la carte compte double.", "Flaque : on ne s'y pose pas.", "Tremplin : la passe suivante peut aller à deux cases.", "Tunnel : les deux tunnels se touchent.", "Case basse : réservée aux cartes de 4 ou moins."]
## Huit échelons de deux matchs. n = adversaires, min/max = leurs chiffres, exige = part du meilleur tir possible à atteindre
const ECHELONS := [
	{"nom": "La Cour d'école", "n": [2, 3], "min": 2, "max": 4, "exige": [0.82, 0.88], "eto": [0, 0], "tre": [0, 0], "pat": [0, 0], "chef": [0, 0], "flaque": [0, 0], "ref": [42, 72], "sol": "2fa6a0", "sol2": "2a9993", "ligne": "f6f3e6", "ciel": "bfe9e2", "bord": "c98a4b"},
	{"nom": "Le Village", "n": [3, 3], "min": 3, "max": 5, "exige": [0.88, 0.9], "eto": [1, 1], "tre": [0, 0], "pat": [0, 0], "chef": [0, 0], "flaque": [0, 1], "ref": [80, 95], "sol": "4fae5a", "sol2": "46a052", "ligne": "f8f6ea", "ciel": "cfeec6", "bord": "b9743c"},
	{"nom": "La Plage", "n": [3, 4], "min": 3, "max": 6, "exige": [0.9, 0.91], "eto": [0, 1], "tre": [1, 1], "pat": [0, 0], "chef": [0, 0], "flaque": [1, 2], "ref": [130, 165], "sol": "f0c878", "sol2": "e9bd69", "ligne": "fffaf0", "ciel": "a9e2f2", "bord": "4aa3b8"},
	{"nom": "La Ville", "n": [4, 4], "min": 4, "max": 7, "exige": [0.9, 0.92], "eto": [1, 1], "tre": [0, 1], "pat": [1, 2], "chef": [0, 0], "flaque": [0, 1], "ref": [240, 290], "sol": "ee7a44", "sol2": "e56e39", "ligne": "fff1de", "ciel": "ffd9b0", "bord": "5a3d6e"},
	{"nom": "La Montagne", "n": [4, 5], "min": 4, "max": 7, "exige": [0.91, 0.92], "eto": [1, 1], "tre": [1, 1], "pat": [0, 1], "chef": [1, 1], "flaque": [1, 1], "ref": [370, 410], "sol": "9fc9ea", "sol2": "91bee2", "ligne": "ffffff", "ciel": "e3f0fb", "bord": "6b5a4c"},
	{"nom": "La Grande Nuit", "n": [5, 5], "min": 5, "max": 8, "exige": [0.92, 0.93], "eto": [1, 2], "tre": [1, 0], "pat": [2, 2], "chef": [0, 1], "flaque": [1, 1], "vig": [1, 2], "ref": [470, 520], "sol": "33408f", "sol2": "2c3882", "ligne": "cfe0ff", "ciel": "1a2152", "bord": "f2b63c"},
	{"nom": "Le Volcan", "n": [5, 5], "min": 5, "max": 9, "exige": [0.93, 0.94], "eto": [1, 1], "tre": [1, 1], "pat": [1, 2], "chef": [1, 1], "flaque": [2, 2], "vig": [0, 1], "jal": [1, 1], "ref": [640, 720], "sol": "8f2f3a", "sol2": "832833", "ligne": "ffd9a0", "ciel": "4a1626", "bord": "2f2430"},
	{"nom": "La Lune", "n": [5, 5], "min": 6, "max": 10, "exige": [0.94, 0.96], "eto": [1, 2], "tre": [1, 1], "pat": [2, 3], "chef": [1, 1], "flaque": [1, 1], "vig": [1, 1], "cop": [1, 1], "jal": [0, 1], "ref": [800, 950], "sol": "8d86b8", "sol2": "827bae", "ligne": "f7f3ff", "ciel": "1b1636", "bord": "e6def5"},
]
## Talents : on en donne un à une carte
const TALENTS := {
	"costaud": {"nom": "Costaud", "txt": "+3 pour battre un adversaire.", "ico": "haltere"},
	"ailes": {"nom": "Longue passe", "txt": "Se pose jusqu'à deux cases du ballon.", "ico": "ailes"},
	"etoile": {"nom": "Vedette", "txt": "Compte double.", "ico": "etoile"},
	"cameleon": {"nom": "Caméléon", "txt": "Prend le chiffre de la carte d'avant.", "ico": "cameleon"},
	"meneur": {"nom": "Meneur de jeu", "txt": "+1 au multi quand la carte est posée.", "ico": "chevrons"},
	"relais": {"nom": "Relais", "txt": "Fait toujours une suite, quel que soit son chiffre.", "ico": "relais"},
	"buteur": {"nom": "Finisseur", "txt": "Si c'est cette carte qui tire : +2 au multi.", "ico": "cible"},
	"endurant": {"nom": "Endurance", "txt": "+2 points par carte posée avant elle.", "ico": "poste_A"},
	"tornade": {"nom": "Tornade", "txt": "Bat aussi les plus petits qu'elle en diagonale.", "ico": "tornade"},
	"revenant": {"nom": "Double jeu", "txt": "Revient en main une fois après avoir été posée.", "ico": "retour"},
}
## Cadeaux : un effet immédiat. auto = pas de carte à choisir
const CADEAUX := {
	"plus": {"nom": "Entraînement", "txt": "+1 à une carte.", "ico": "haltere"},
	"plus2": {"nom": "Stage intensif", "txt": "+2 à une carte.", "ico": "haltere"},
	"photocopie": {"nom": "Photocopie", "txt": "Copie une carte. Équipe pleine : elle remplace ta plus petite.", "ico": "double"},
	"equipe": {"nom": "Esprit d'équipe", "txt": "+1 à tes trois plus petites cartes.", "ico": "maillot", "auto": true},
	"rattrapage": {"nom": "Rattrapage", "txt": "Ta plus petite carte prend le chiffre de la plus grande.", "ico": "monte", "auto": true},
	"escalier": {"nom": "Escalier", "txt": "Tes doublons montent d'un cran pour former des suites.", "ico": "escalier", "auto": true},
	"trousse": {"nom": "Trousse de secours", "txt": "+1 vie.", "ico": "coeur", "auto": true},
}
## Objets : on s'en sert une seule fois, pendant un match. vise = ce qu'il faut toucher sur le terrain
const OBJETS := {
	"oeil": {"nom": "Coup d'œil", "txt": "Montre la prochaine bonne passe.", "ico": "oeil", "vise": ""},
	"craie": {"nom": "Craie", "txt": "Dessine une étoile sur une case libre.", "ico": "craie", "vise": "case"},
	"croche": {"nom": "Croche-pied", "txt": "Retire un adversaire du terrain.", "ico": "tacle", "vise": "adv"},
	"sifflet": {"nom": "Sifflet", "txt": "Un essai de plus pour ce match.", "ico": "faute", "vise": ""},
	"planche": {"nom": "Planche", "txt": "Pose un tremplin sur une case libre.", "ico": "tremplin", "vise": "case"},
	"gants": {"nom": "Gants troués", "txt": "L'objectif baisse de 15 %.", "ico": "gant", "vise": ""},
}
## Ce qu'on a dès la première partie, puis ce qui se débloque, dans l'ordre, à la fin de chaque campagne
const BASE := ["supporter", "boulanger", "capitaine", "alpiniste", "kine", "costaud", "ailes", "plus", "plus2", "oeil"]
const ORDRE := ["jumelles", "etoile", "craie", "prof", "meneur", "photocopie", "dix", "croche", "fusee", "cameleon", "magicien", "escalier", "metronome", "relais", "sifflet", "tireur", "equipe", "chat", "planche", "buteur", "poete", "coiffeur", "jardinier", "rattrapage", "sprinteuse", "endurant", "boule", "gants", "factrice", "coach", "tornade", "mamie", "fanfare", "radin", "geant", "revenant", "buteuse", "fantome", "collection", "voyante", "volant", "banquier", "cheffe", "sauveur", "presidente", "videur", "arbitre", "legende"]
static func genre(id: String) -> String: return "remp" if REMP.has(id) else ("talent" if TALENTS.has(id) else ("objet" if OBJETS.has(id) else "don"))
static func infos(id: String) -> Dictionary: return REMP[id] if REMP.has(id) else (TALENTS[id] if TALENTS.has(id) else (OBJETS[id] if OBJETS.has(id) else CADEAUX[id]))

# ---------------------------------------------------------------- la Course de défi
const PAR_DIVISION := 5
const DIVISIONS := [{"nom": "District", "lieu": 0}, {"nom": "Région", "lieu": 1}, {"nom": "National", "lieu": 3}, {"nom": "Ligue", "lieu": 4}, {"nom": "Europe", "lieu": 5}, {"nom": "Monde", "lieu": 7}]
## Ce qui corse un match. div = première division où on le croise ; d = ce qui s'ajoute au terrain
const PIMENTS := {
	"patrouille": {"nom": "Patrouilles", "txt": "Des adversaires bougent après chaque passe.", "ico": "changer", "div": 0, "d": {"pat": 2}},
	"chef": {"nom": "Le chef", "txt": "Tant qu'il est là, les autres ont +2.", "ico": "couronne", "div": 0, "d": {"chef": 1}},
	"vigile": {"nom": "Vigiles", "txt": "Un une-deux ne les bat pas.", "ico": "bouclier", "div": 0, "d": {"vig": 2}},
	"flaques": {"nom": "Terrain détrempé", "txt": "Trois flaques de plus.", "ico": "goutte", "div": 0, "d": {"flaque": 3}},
	"tunnel": {"nom": "Les tunnels", "txt": "Deux cases éloignées qui se touchent.", "ico": "tunnel", "div": 0, "d": {"tun": 1, "flaque": 1}},
	"jaloux": {"nom": "Les jaloux", "txt": "+1 à chaque combo que tu fais.", "ico": "flamme", "div": 1, "d": {"jal": 2}},
	"saboteur": {"nom": "Le saboteur", "txt": "Tant qu'il est là, les suites ne donnent rien.", "ico": "ciseaux", "div": 1, "d": {"sab": 1}},
	"copieur": {"nom": "Les copieurs", "txt": "Toujours 1 de plus que ta dernière carte.", "ico": "masque", "div": 2, "d": {"cop": 2}},
	"basses": {"nom": "Cases basses", "txt": "Réservées aux cartes de 4 ou moins.", "ico": "basse", "div": 2, "d": {"bas": 3}},
	"banc": {"nom": "Banc réduit", "txt": "Deux remplaçants jouent. À toi de choisir lesquels.", "ico": "banc", "div": 2, "lim": "banc", "d": {}},
	"cinq": {"nom": "Cinq cartes", "txt": "Toute l'équipe en main, mais cinq cartes à poser.", "ico": "cinq", "div": 3, "lim": "cartes", "d": {}},
}
## Les consignes : le tir ne compte que si la condition est remplie
const CONSIGNES := {
	"petite": "Ta plus petite carte doit tirer.",
	"tous": "Toute l'équipe doit toucher le ballon.",
	"trois": "Bats au moins 3 adversaires.",
	"zones": "Passe par les cinq zones.",
	"milieu": "Tire depuis la rangée du milieu.",
	"avant": "Jamais de passe en arrière.",
	"combos": "Fais au moins 3 combos.",
}
const PRIX := {"remp": ["Remplaçant", "maillot"], "talent": ["Talent", "etoile"], "don": ["Entraînement", "haltere"], "objet": ["Objet", "valise"], "joueur": ["Recrue", "ballon"], "mix": ["Trésor", "couronne"]}
const BUDGET := 20             # points pour composer son deck ; +2 par division atteinte
const PRIX_TALENT := 2
const PRIX_REMP := [0, 2, 4, 6]

## Le didacticiel : une petite énigme par mécanique. Cases numérotées par zone (0-2, 3-5, 6-8…), sol 1 étoile, 2 flaque, 3 tremplin
const LECONS := [
	{"nom": "La passe", "txt": "Glisse une carte dans la zone ×1, puis l'autre à côté, dans la zone ×2. Tir = points × multi.", "equipe": [2, 4], "cible": 12},
	{"nom": "Le duel", "txt": "Case 4+ : il faut un 4 ou plus pour s'y poser. Bats l'adversaire et prends son chiffre en points.", "equipe": [1, 5], "adv": {4: 4}, "cible": 20},
	{"nom": "La suite 1, 2, 3", "txt": "Une carte juste au-dessus de la précédente, c'est une suite : +1 multi à chaque fois.", "equipe": [3, 1, 2], "cible": 30},
	{"nom": "Le une-deux", "txt": "Deux fois le même chiffre : UNE-DEUX ! Ça bat n'importe qui, et +1 multi. Un seul par chiffre à chaque tir.", "equipe": [3, 3], "adv": {4: 7}, "cible": 39},
	{"nom": "Le dé", "txt": "Chiffre trop petit ? Le dé décide. Un point d'écart, une face rouge. Ici, pas le choix : tente ta chance.", "equipe": [2, 4], "adv": {4: 6}, "cible": 24, "p": .1},
	{"nom": "Première énigme", "txt": "Tout ensemble. Il y a toujours une solution sans le dé : trouve l'ordre et le chemin.", "equipe": [1, 2, 3], "adv": {4: 3, 7: 3}, "cible": 0},
	{"nom": "La case étoile", "txt": "Sur l'étoile, la carte compte double. Qui mérite la place ?", "equipe": [1, 2, 5], "adv": {4: 4}, "sol": {7: 1}, "cible": 0},
	{"nom": "Le tremplin", "txt": "Depuis un tremplin, la passe suivante peut aller à deux cases.", "equipe": [2, 3, 4], "adv": {7: 4}, "sol": {1: 3, 3: 2, 4: 2, 5: 2}, "cible": 0},
	{"nom": "La patrouille", "txt": "Cet adversaire bouge après chaque passe. La flèche montre où il ira.", "equipe": [1, 2, 4], "adv": {3: 4, 7: 5}, "pat": {3: 1}, "cible": 0},
	{"nom": "Le chef", "txt": "Tant que le chef est là, les autres ont +2. Occupe-toi de lui d'abord.", "equipe": [2, 3, 4], "adv": {5: 3, 6: 3}, "chef": 5, "cible": 0},
	{"nom": "Les talents", "txt": "Certaines cartes ont un talent. Costaud : +3 pour battre un adversaire. Longue passe : jusqu'à deux cases du ballon.", "equipe": [[1, "ailes"], [2, "costaud"], 3], "adv": {4: 5, 10: 3}, "cible": 0},
	{"nom": "Une seule fois", "txt": "Chaque chiffre ne fait qu'un seul une-deux par tir. Garde-le pour le bon moment.", "equipe": [2, 2, 2, 3], "adv": {4: 6, 7: 4}, "cible": 0, "lieu": 1},
	{"nom": "Le vigile", "txt": "Le vigile se moque des une-deux : il faut le bon chiffre. Les autres tombent toujours.", "equipe": [3, 3, 6], "adv": {6: 5, 9: 6}, "typ": {9: 1}, "cible": 0, "lieu": 5},
	{"nom": "Le jaloux", "txt": "À chaque combo, le jaloux prend +1. Bats-le tôt, ou contourne-le.", "equipe": [2, 3, 4, 4], "adv": {7: 3, 10: 4}, "typ": {7: 2}, "cible": 0, "lieu": 6},
	{"nom": "Le copieur", "txt": "Il a toujours 1 de plus que ta dernière carte. Une suite le bat pile !", "equipe": [2, 3, 5], "adv": {4: 4, 7: 4}, "typ": {4: 3, 7: 3}, "cible": 0, "lieu": 7},
	{"nom": "Le saboteur", "txt": "Course de défi. Tant que le saboteur est là, tes suites ne donnent pas de multi.", "equipe": [3, 4, 5], "adv": {5: 3, 10: 4}, "typ": {5: 4}, "cible": 0, "lieu": 3},
	{"nom": "Le tunnel", "txt": "Course de défi. Les deux tunnels se touchent : on passe de l'un à l'autre.", "equipe": [3, 3, 4], "adv": {10: 4}, "sol": {4: 4, 9: 4}, "cible": 0, "lieu": 4},
	{"nom": "La consigne", "txt": "Course de défi. Certains tirs ont une condition. Ici, ta plus petite carte doit tirer.", "equipe": [3, 4, 5], "adv": {6: 4}, "consigne": "petite", "cible": 0, "lieu": 5},
	{"nom": "L'effectif réduit", "txt": "Niveaux les plus durs. Tu gardes toutes tes cartes en main, mais tu n'en poses que trois. Laquelle ne joue pas ?", "equipe": [1, 1, 3, 5], "adv": {4: 6, 7: 5}, "lim_c": 3, "cible": 0, "lieu": 4},
	{"nom": "Le banc réduit", "txt": "Niveaux les plus durs. Deux remplaçants seulement. Touche-les en haut pour choisir qui joue, avant la première passe.", "equipe": [1, 2, 3], "adv": {8: 3, 9: 3}, "banc": ["jumelles", "fusee", "alpiniste"], "lim_b": 2, "cible": 0, "lieu": 6},
]
