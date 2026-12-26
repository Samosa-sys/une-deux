class_name Partie extends RefCounted
## Règles d'Une-Deux. Aucun affichage ici : chaque coup renvoie la liste de ce qui s'est passé.
##   valeur du ballon = points × élan (× bonus de tir)
##   passe vers l'avant : +1 élan · une-deux (même chiffre) : +2 · retrait : rien
##   après chaque passe, la défense retourne une carte : vent, faute, pressing ou tacle

const BANC_MAX := 5
var rng := RandomNumberGenerator.new()
var mode := "ascension"           # ou "defi"
var club := "quartier"
var echelon := 0                  # 0..7, puis au-delà
var manche := 0                   # 0, 1, 2 (grand match)
var pieces := 4
var equipe: Array = []            # cartes {p, v, n, e}
var banc: Array = []              # remplaçants {id, n}
var boss_vus: Array = []
var boss := ""
var gardien := "Marcel"
var niveau_club := 1
var doux := false
var stats := {"buts": 0, "record": 0, "passes": 0, "tacles": 0, "chaine": 0, "unedeux": 0, "total": 0}
# --- match
var pv := 0
var pv_max := 0
var actions := 0
var changements := 0
var main: Array = []
var pioche: Array = []
var defausse: Array = []
var defense: Array = []
var kine_dispo := false
var tacles_match := 0
# --- action en cours
var chaine: Array = []
var types: Array = []
var points := 0
var elan := 0
var surs := 0
var boutique := {}

func commencer(c := "quartier", graine := 0, niv := 1) -> void:
	club = c; niveau_club = niv
	if graine: rng.seed = graine
	else: rng.randomize()
	equipe.clear()
	for i in Donnees.JOUEURS.size():
		var j: Array = Donnees.JOUEURS[i]
		equipe.append({"p": j[0], "v": j[1], "n": i, "e": ""})
	if c == "jumeaux":
		var vals := {"D": [3, 3, 3, 3, 3, 3, 3, 3], "M": [5, 5, 5, 5, 5, 5, 7, 7], "A": [7, 7, 7, 7, 9, 9, 9, 9]}; var k := {"D": 0, "M": 0, "A": 0}
		for q in equipe: q.v = vals[q.p][k[q.p]]; k[q.p] += 1
	elif c == "costauds":
		equipe = equipe.filter(func(q): return q.p != "A" or q.v >= 9)
		for v in [2, 3, 4, 5]: equipe.append({"p": "D", "v": v, "n": v, "e": ""})
	elif c == "fusees": banc.append({"id": "fusee", "n": 0})
	preparer()

# ---------------------------------------------------------------- outils
func melange(l: Array) -> Array:
	for i in range(l.size()-1, 0, -1):
		var j := rng.randi_range(0, i); var t = l[i]; l[i] = l[j]; l[j] = t
	return l
## remplaçants actifs ; le Magicien prend l'identité de son voisin de droite
func actifs() -> Array:
	var r := []
	for i in banc.size():
		var k := i
		while k < banc.size() and banc[k].id == "magicien": k += 1
		if k < banc.size(): r.append({"id": banc[k].id, "n": banc[k].n, "i": i})
	return r
func nb(id: String) -> int:
	var k := 0
	for r in actifs(): if r.id == id: k += 1
	return k
func force(e: int, m: int) -> int:
	var b: float = Donnees.ECHELONS[mini(e, 7)].pv
	if e > 7: b *= pow(1.9, e-7)
	if doux: b *= .66
	return int(round(b*Donnees.PALIERS[m]/10.0)*10)
func taille_main() -> int: return 5+nb("geant")-(1 if boss == "chat" else 0)-(1 if club == "fusees" else 0)
func compo_defense() -> Dictionary:
	var t: int = Donnees.ECHELONS[mini(echelon, 7)].tacles+maxi(0, echelon-7)
	if boss in ["pieuvre", "astro"]: t += 1
	if club == "costauds": t -= 1
	return {"tacle": maxi(0, t-nb("videur")), "pressing": 2+(1 if echelon >= 3 else 0), "faute": 2+2*nb("arbitre"), "vent": 10}

# ---------------------------------------------------------------- match
## choisit le prochain adversaire (visible depuis le mercato)
func preparer() -> void:
	gardien = Donnees.NOMS_GARDIENS[rng.randi() % Donnees.NOMS_GARDIENS.size()]; boss = ""
	if manche == 2:
		var pool: Array = Donnees.POOL_BOSS[echelon] if echelon < 8 else Donnees.GARDIENS.keys()
		var libres := pool.filter(func(b): return not b in boss_vus)
		if libres.is_empty(): libres = pool
		boss = libres[rng.randi() % libres.size()]
	pv_max = force(echelon, manche); pv = pv_max
func coup_denvoi() -> void:
	pv = pv_max
	actions = 5 if mode == "defi" else 4-(1 if boss in ["robot", "astro"] else 0)
	changements = 0 if boss == "glacon" else 3+2*nb("coiffeur")+(2 if club == "fusees" else 0)
	pioche = melange(equipe.duplicate()); defausse.clear(); main.clear(); kine_dispo = nb("kine") > 0; tacles_match = 0
	nouvelle_action()
func nouvelle_action() -> Array:
	chaine.clear(); types.clear(); points = 0; elan = 0; surs = nb("sprinteuse")
	defense.clear(); var c := compo_defense()
	for k in c: for i in c[k]: defense.append(k)
	melange(defense); return completer()
func completer() -> Array:
	var tirees := []
	while main.size() < taille_main():
		if pioche.is_empty():
			if defausse.is_empty(): break
			pioche = melange(defausse.duplicate()); defausse.clear()
		var q = pioche.pop_back(); main.append(q); tirees.append(q)
	return tirees

func genre(c: Dictionary) -> String:
	if chaine.is_empty(): return "envoi"
	var d: int = c.v-chaine[-1].v
	return "avant" if d > 0 else ("unedeux" if d == 0 else "retrait")
## ce que rapporte une carte posée maintenant ; src = quel remplaçant a donné quoi
func gains(c: Dictionary) -> Dictionary:
	var g := genre(c); var pts: int = c.v; var el: int = {"envoi": 1, "avant": 1, "unedeux": 2, "retrait": 0}[g]; var src := []
	if boss == "mur" and c.p == "D": pts = 0
	if boss == "miroir" and g == "retrait": el -= 1
	if c.e == "dore": el += 1
	if c.e == "brillant": pts += 10
	for r in actifs():
		var p := 0; var e := 0
		match r.id:
			"supporter": if g == "envoi": e = 1
			"prof": if c.v % 2 == 0: p = 6
			"poete": if c.v % 2 == 1: p = 6
			"capitaine": if c.p == "D": p = 8
			"factrice": if g == "retrait": p = 15
			"mamie": if c.v <= 3: p = 12
			"fusee": if g == "avant" and c.v-chaine[-1].v >= 4: p = 18
			"metronome": if c.p == "M" and not chaine.is_empty() and chaine[-1].p == "M": e = 1
			"jumelles": if g == "unedeux": e = 2
			"dix": if c.v >= 10: e = 2
			"alpiniste": if g == "avant" and c.v-chaine[-1].v == 1: e = 1
			"fanfare": if chaine.size() >= 4: e = 2
		if p or e: src.append({"i": r.i, "p": p, "e": e}); pts += p; el += e
	return {"g": g, "p": pts, "e": el, "src": src}
## bonus appliqués au moment de tirer, avec la carte c comme tireur
func bonus_tir(ch: Array) -> Dictionary:
	var p := 0; var e := 0; var m := 1.0; var src := []
	if ch.is_empty(): return {"p": 0, "e": 0, "m": 1.0, "src": src}
	var fin: Dictionary = ch[-1]
	if fin.p == "A": m *= 3.0 if nb("buteuse") else 2.0
	for r in actifs():
		var a := 0; var b := 0; var x := 1.0
		match r.id:
			"boulanger": a = r.n
			"boule": b = r.n
			"banquier": b = int(pieces/8.0)
			"collection": b = banc.size()
			"volant": if fin.p == "D": x = 3.0
			"cheffe": if ch.any(func(q): return q.p == "D") and ch.any(func(q): return q.p == "M") and ch.any(func(q): return q.p == "A"): x = 1.5
			"sauveur": if actions == 1: x = 2.0
			"legende": x = 2.0
		if a or b or x > 1.0: src.append({"i": r.i, "p": a, "e": b, "m": x}); p += a; e += b; m *= x
	return {"p": p, "e": e, "m": m, "src": src}
func valeur(ch := chaine, pts := points, el := elan) -> int:
	if ch.is_empty(): return 0
	var b := bonus_tir(ch); return int((pts+b.p)*maxi(1, el+b.e)*b.m)
func apercu(c: Dictionary) -> Dictionary:
	var g := gains(c); var ch := chaine.duplicate(); ch.append(c)
	g["valeur"] = valeur(ch, points+g.p, maxi(1, elan+g.e)); g["risque"] = risque(c); return g
## probabilité d'être taclé si on pose cette carte
func risque(c: Dictionary = {}) -> float:
	if chaine.is_empty() or defense.is_empty() or surs > 0: return 0.0
	if not c.is_empty() and (c.e == "tibia" or (nb("fantome") and genre(c) == "retrait")): return 0.0
	var r := defense.count("tacle")/float(defense.size())
	if kine_dispo: return 0.0
	return r*pow(2.0/3.0, nb("chat"))

func passe(i: int) -> Array:
	var c: Dictionary = main[i]; var ev := []; var g := gains(c); var protege: bool = surs > 0 or c.e == "tibia" or (nb("fantome") > 0 and g.g == "retrait")
	main.remove_at(i); var debut := chaine.is_empty()
	chaine.append(c); types.append(g.g); points += g.p; elan = maxi(1, elan+g.e)
	stats.passes += 1; stats.chaine = maxi(stats.chaine, chaine.size())
	if g.g == "unedeux": stats.unedeux += 1
	ev.append({"t": "pose", "c": c, "g": g.g, "p": g.p, "e": g.e, "src": g.src, "points": points, "elan": elan})
	if not debut and not defense.is_empty():
		var d: String = defense.pop_back(); var e := {"t": "defense", "d": d, "effet": d}
		if surs > 0: surs -= 1
		match d:
			"vent":
				var j := 5*nb("jardinier"); points += j; e["p"] = j
			"faute":
				var j := 10+30*nb("tireur"); points += j; e["p"] = j; surs += 1
			"pressing":
				if nb("coach") == 0: elan = maxi(1, elan-1); e["e"] = -1
				else: e.effet = "rate"
			"tacle":
				if protege: e.effet = "rate"
				elif kine_dispo: e.effet = "kine"; kine_dispo = false
				elif nb("chat") and rng.randf() > pow(2.0/3.0, nb("chat")): e.effet = "glisse"
		e["points"] = points; e["elan"] = elan; ev.append(e)
		if d == "tacle" and e.effet == "tacle":
			stats.tacles += 1; tacles_match += 1
			ev.append({"t": "perdu", "valeur": valeur()}); _fin_action(ev, 0); return ev
	ev.append({"t": "pioche", "c": completer()})
	return ev
func tirer() -> Array:
	if chaine.is_empty(): return []
	var v := valeur(); var b := bonus_tir(chaine); stats.record = maxi(stats.record, v); stats.total += v
	var ev := [{"t": "tir", "valeur": v, "bonus": b, "points": points, "elan": elan}]
	_fin_action(ev, v); return ev
func _fin_action(ev: Array, v: int) -> void:
	if mode == "defi": pv += v
	else: pv = maxi(0, pv-v)
	actions -= 1; defausse.append_array(chaine); chaine.clear(); types.clear(); points = 0; elan = 0
	if mode != "defi" and pv <= 0:
		stats.buts += 1; ev.append({"t": "gagne"}); return
	if boss == "sumo" and v > 0 and actions > 0:
		var s := mini(int(pv_max/10.0), pv_max-pv); pv += s
		if s > 0: ev.append({"t": "soin", "v": s})
	if actions <= 0: ev.append({"t": "fini"}); return
	ev.append({"t": "pioche", "c": nouvelle_action()}); ev.append({"t": "action"})
func changer(idx: Array) -> Array:
	if changements <= 0 or idx.is_empty(): return []
	changements -= 1; var tri := idx.duplicate(); tri.sort(); tri.reverse()
	for i in tri: defausse.append(main[i]); main.remove_at(i)
	return [{"t": "pioche", "c": completer()}]

# ---------------------------------------------------------------- après le match
func recompense() -> Dictionary:
	var r := {"match": [4, 5, 7][manche], "actions": actions*(1+2*nb("radin")), "epargne": mini(5, int(pieces/5.0)), "remp": 4*nb("presidente")}
	r["total"] = r.match+r.actions+r.epargne+r.remp; return r
## encaisse, fait grandir les remplaçants, passe au match suivant ; renvoie vrai si on monte d'échelon
func match_suivant() -> bool:
	pieces += recompense().total
	for b in banc: b.n += Donnees.REMP[b.id].get("pas", 0)
	if boss: boss_vus.append(boss)
	manche += 1; var monte := manche > 2
	if monte: manche = 0; echelon += 1
	preparer(); remplir_boutique(true); return monte

func remplir_boutique(neuve := false) -> void:
	if neuve: boutique = {"relance": 2, "pochettes": ["joueurs" if rng.randf() < .5 else "entrainement", "entrainement"]}
	var eus := banc.map(func(b): return b.id); var l := []
	while l.size() < 3:
		var t := rng.randf(); var rar := 1 if t < .62 else (2 if t < .94 else 3)
		var pool := Donnees.REMP.keys().filter(func(k): return Donnees.REMP[k].rar == rar and Donnees.REMP[k].niv <= niveau_club and not k in eus and not k in l)
		if pool.is_empty(): pool = Donnees.REMP.keys().filter(func(k): return Donnees.REMP[k].niv <= niveau_club and not k in eus and not k in l)
		if pool.is_empty(): break
		l.append(pool[rng.randi() % pool.size()])
	boutique["remp"] = l
func acheter(k: int) -> bool:
	var id: String = boutique.remp[k]; var prix: int = Donnees.REMP[id].prix
	if pieces < prix or banc.size() >= BANC_MAX: return false
	pieces -= prix; banc.append({"id": id, "n": Donnees.REMP[id].get("dep", 0)}); boutique.remp[k] = ""; return true
func prix_vente(i: int) -> int: return maxi(1, int(Donnees.REMP[banc[i].id].prix/2.0))
func vendre(i: int) -> void: pieces += prix_vente(i); banc.remove_at(i)
func relancer() -> bool:
	if pieces < boutique.relance: return false
	pieces -= boutique.relance; boutique.relance += 1; remplir_boutique(); return true
const PRIX_POCHETTE := 4
func ouvrir(k: int) -> Array:
	if pieces < PRIX_POCHETTE: return []
	pieces -= PRIX_POCHETTE; var t: String = boutique.pochettes[k]; boutique.pochettes[k] = ""
	if t == "joueurs": return [carte_au_hasard(), carte_au_hasard(), carte_au_hasard()]
	return melange(Donnees.ENTRAINEMENTS.keys()).slice(0, 3)
func carte_au_hasard() -> Dictionary:
	var i := rng.randi() % Donnees.JOUEURS.size(); var j: Array = Donnees.JOUEURS[i]; var e := ""
	if rng.randf() < .55: e = ["dore", "tibia", "brillant"][rng.randi() % 3]
	return {"p": j[0], "v": j[1]+(rng.randi_range(0, 2) if rng.randf() < .5 else 0), "n": i, "e": e}
func entrainer(id: String, cartes: Array) -> void:
	for c in cartes:
		match id:
			"muscu": c.v += 2
			"jumeau": equipe.append(c.duplicate())
			"adieu": equipe.erase(c)
			"attaque": c.p = "A"
			_: c.e = id

# ---------------------------------------------------------------- sauvegarde
const CHAMPS := ["mode", "club", "echelon", "manche", "pieces", "equipe", "banc", "boss_vus", "boss", "gardien", "niveau_club", "doux", "stats", "pv_max", "boutique"]
func vers_dict() -> Dictionary:
	var d := {}
	for k in CHAMPS: d[k] = get(k)
	d["graine"] = str(rng.seed); d["etat"] = str(rng.state); return d.duplicate(true)
static func _ent(x):
	if x is float and x == floor(x): return int(x)
	if x is Array: return x.map(func(y): return _ent(y))
	if x is Dictionary:
		var d := {}
		for k in x: d[k] = _ent(x[k])
		return d
	return x
static func depuis(d: Dictionary) -> Partie:
	var p := Partie.new(); d = _ent(d)
	for k in CHAMPS: if d.has(k): p.set(k, d[k])
	p.rng.seed = int(d.get("graine", "1")); p.rng.state = int(d.get("etat", "1")); p.pv = p.pv_max; return p

## Défi du jour : cinq actions, trois remplaçants imposés, le plus de points possible
static func defi(jour: String) -> Partie:
	var p := Partie.new(); p.mode = "defi"; p.niveau_club = 99; p.commencer("quartier", hash("une-deux "+jour)); p.echelon = 1+p.rng.randi() % 7
	var l := p.melange(Donnees.REMP.keys().filter(func(k): return not k in ["presidente", "radin", "banquier", "magicien", "voyante"]))
	for id in l.slice(0, 3): p.banc.append({"id": id, "n": Donnees.REMP[id].get("dep", 0)*4})
	p.pv_max = 0; p.boss = ""; return p
