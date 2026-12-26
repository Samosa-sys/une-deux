class_name Partie extends RefCounted
## Les règles d'Une-Deux, sans aucun affichage. Chaque coup renvoie la liste de ce qui s'est passé.
##   Le terrain : 5 zones de 3 cases. La zone du tireur multiplie les points.
##   Une carte se pose à côté du ballon. Si elle touche des adversaires, son chiffre doit battre le plus fort.
##   Sinon on lance le dé : chaque point d'écart fait une face rouge. Rouge = ballon perdu.
##   Adversaire battu : il sort, et son chiffre s'ajoute aux points.
##   Une-deux (même chiffre que la carte d'avant) : passe toujours, et +1 au multiplicateur.
const COL := 5
const RANG := 3
const N := COL*RANG
const BANC_MAX := 5
var rng := RandomNumberGenerator.new()
var mode := "ascension"        # ou "defi"
var doux := false
var echelon := 0
var manche := 0                # 0 = match, 1 = grand match
var equipe: Array = []         # cartes {v}
var banc: Array = []           # identifiants de remplaçants
var boss_vus: Array = []
var boss := ""
var gardien := "Marcel"
var choix: Array = []          # récompenses proposées
var stats := {"buts": 0, "record": 0, "total": 0, "battus": 0, "unedeux": 0, "des": 0, "des_ok": 0, "perdus": 0}
# --- match
var pv := 0
var pv_max := 0
var actions := 0
var kine := false
var main: Array = []
var pioche: Array = []
var defausse: Array = []
# --- action en cours
var s := {}                    # état du terrain, voir neuf()
var chaine: Array = []         # [{c, k}]

func commencer(graine := 0) -> void:
	if graine: rng.seed = graine
	else: rng.randomize()
	equipe = Donnees.DEPART.map(func(v): return {"v": v}); preparer()
func melange(l: Array) -> Array:
	for i in range(l.size()-1, 0, -1): var j := rng.randi_range(0, i); var t = l[i]; l[i] = l[j]; l[j] = t
	return l
func a(id: String) -> bool: return id in banc

# ---------------------------------------------------------------- terrain
static func zone(k: int) -> int: return int(k/float(RANG))+1
static func touche(k: int) -> Array:      # les 4 cases collées
	var l := []; var r := k % RANG
	if r > 0: l.append(k-1)
	if r < RANG-1: l.append(k+1)
	if k >= RANG: l.append(k-RANG)
	if k < N-RANG: l.append(k+RANG)
	return l
static func autour(k: int) -> Array:      # les 8 cases où une passe peut aller
	var l := []; var c := int(k/float(RANG)); var r := k % RANG
	for dc in [1, 0, -1]: for dr in [0, -1, 1]:
		if (dc or dr) and c+dc >= 0 and c+dc < COL and r+dr >= 0 and r+dr < RANG: l.append((c+dc)*RANG+r+dr)
	return l
func neuf() -> Dictionary:
	var adv := PackedInt32Array(); adv.resize(N); return {"adv": adv, "pris": 0, "k": -1, "v": 0, "points": 0, "bonus": 1 if a("supporter") else 0}
func cases(e := s) -> Array:
	var l: Array = [0, 1, 2] if e.k < 0 else autour(e.k); return l.filter(func(k): return e.adv[k] == 0 and not (e.pris >> k) & 1 and not (boss == "glacon" and k >= N-RANG))
## tout ce qui arriverait si la carte v était posée en k : la seule source de vérité, pour le jeu comme pour l'aperçu
func examine(v: int, k: int, e := s) -> Dictionary:
	var ud: bool = e.k >= 0 and v == e.v; var bat := []; var fort := 0; var gain := v; var mult := 0; var src := []
	for q in touche(k):
		if e.adv[q] > 0: bat.append(q); fort = maxi(fort, e.adv[q]); gain += e.adv[q]
	var rouge := clampi(fort-v, 0, 5)
	if ud or (v <= 2 and a("mamie")): rouge = 0
	if rouge > 0 and a("chat"): rouge -= 1
	if boss == "mur" and v <= 2: gain -= v
	if a("capitaine") and bat.size(): gain += 4*bat.size(); src.append(["capitaine", 4*bat.size(), 0])
	if a("magicien") and rouge > 0: gain += 10; src.append(["magicien", 10, 0])
	if ud and boss != "miroir":
		mult += 1
		if a("jumelles"): mult += 1; src.append(["jumelles", 0, 1])
	if a("alpiniste") and e.k >= 0 and v == e.v+1: mult += 1; src.append(["alpiniste", 0, 1])
	return {"ud": ud, "bat": bat, "fort": fort, "rouge": rouge, "gain": gain, "mult": mult, "src": src}
func applique(v: int, k: int, x: Dictionary, e := s) -> Dictionary:
	var adv: PackedInt32Array = e.adv
	if x.bat.size():
		adv = adv.duplicate()
		for q in x.bat: adv[q] = 0
	return {"adv": adv, "pris": e.pris | (1 << k), "k": k, "v": v, "points": e.points+x.gain, "bonus": e.bonus+x.mult}
func mult(e := s) -> int: return 0 if e.k < 0 else zone(e.k)+e.bonus
func valeur(e := s) -> int:
	if e.k < 0: return 0
	return (e.points+(5 if a("boulanger") else 0))*mult(e)*(2 if a("legende") and zone(e.k) == COL else 1)
func apercu(c: Dictionary, k: int) -> Dictionary:
	var x := examine(c.v, k); x["valeur"] = valeur(applique(c.v, k, x)); return x

# ---------------------------------------------------------------- match
func preparer() -> void:
	gardien = Donnees.NOMS_GARDIENS[rng.randi() % Donnees.NOMS_GARDIENS.size()]; boss = ""
	if manche == 1:
		var pool: Array = Donnees.POOL_BOSS[echelon] if echelon < 8 else Donnees.GARDIENS.keys(); var libres := pool.filter(func(b): return not b in boss_vus)
		if libres.is_empty(): libres = pool
		if libres.size(): boss = libres[rng.randi() % libres.size()]
	var f: float = Donnees.ECHELONS[mini(echelon, 7)].pv[manche]*pow(1.6, maxi(0, echelon-7))
	pv_max = int(round(f*(.7 if doux else 1.0)*(.75 if boss in ["robot", "astro"] else 1.0)/5.0)*5); pv = pv_max
func taille_main() -> int: return 5+(1 if a("geant") else 0)-(1 if boss == "chat" else 0)
func nb_actions() -> int: return 3-(1 if boss in ["robot", "astro"] else 0)
func coup_denvoi() -> void:
	pv = pv_max if mode != "defi" else 0; actions = nb_actions(); kine = a("kine"); pioche = melange(equipe.duplicate()); defausse = []; main = []; nouvelle_action()
func nouvelle_action() -> Array: chaine = []; s = neuf(); place_adversaires(); return completer()
func completer() -> Array:
	var l := []
	while main.size() < taille_main():
		if pioche.is_empty():
			if defausse.is_empty(): break
			pioche = melange(defausse); defausse = []
		var c = pioche.pop_back(); main.append(c); l.append(c)
	return l
func place_adversaires() -> void:
	var d: Dictionary = Donnees.ECHELONS[mini(echelon, 7)]; var n: int = d.n[manche]+(1 if boss in ["pieuvre", "astro"] else 0)-(1 if a("videur") else 0); var plus := 1 if boss == "brume" else 0
	for essai in 60:
		var l := range(RANG, N); melange(l); var par_col := [0, 0, 0, 0, 0]; var pos := []
		for k in l:
			if pos.size() < n and par_col[zone(k)-1] < 2: pos.append(k); par_col[zone(k)-1] += 1
		if par_col[COL-1] == 0 and boss != "glacon": continue      # il y a toujours quelqu'un devant le but
		var nums := []
		for i in n: nums.append(rng.randi_range(d.min, d.max)+plus)
		nums.sort(); pos.sort_custom(func(x, y): return zone(x) < zone(y)); s.adv.fill(0)
		for i in n: s.adv[pos[i]] = nums[i]                         # les plus forts gardent le but
		if chemin(): return
func chemin() -> bool:
	var vu := {}; var f := [0, 1, 2].filter(func(k): return s.adv[k] == 0)
	while f.size():
		var k: int = f.pop_back()
		if vu.has(k): continue
		vu[k] = true
		if zone(k) == COL: return true
		for q in autour(k): if s.adv[q] == 0 and not vu.has(q): f.append(q)
	return false
## pose la carte i de la main en k
func pose(i: int, k: int) -> Array:
	var c: Dictionary = main[i]; var x := examine(c.v, k); main.remove_at(i); chaine.append({"c": c, "k": k}); var ev := [{"t": "pose", "c": c, "k": k, "x": x}]
	if x.rouge > 0:
		var face := rng.randi_range(1, 6); var ok: bool = face > x.rouge; stats.des += 1; ev.append({"t": "de", "rouge": x.rouge, "face": face, "ok": ok})
		if ok: stats.des_ok += 1
		elif kine: kine = false; ev.append({"t": "kine"})
		else:
			var fort: int = x.bat.reduce(func(m, q): return q if s.adv[q] > s.adv[m] else m); stats.perdus += 1
			ev.append({"t": "perdu", "valeur": valeur(), "adv": fort}); _fin(ev, 0); return ev
	s = applique(c.v, k, x); stats.battus += x.bat.size(); stats.unedeux += 1 if x.ud else 0
	ev.append({"t": "passe", "x": x, "points": s.points, "mult": mult(), "valeur": valeur()}); return ev
func bloque() -> bool: return chaine.size() > 0 and (main.is_empty() or cases().is_empty())
func tirer() -> Array:
	if chaine.is_empty(): return []
	var v := valeur(); stats.record = maxi(stats.record, v); stats.total += v; var ev := [{"t": "tir", "valeur": v}]; _fin(ev, v); return ev
func _fin(ev: Array, v: int) -> void:
	pv = pv+v if mode == "defi" else maxi(0, pv-v); actions -= 1
	for q in chaine: defausse.append(q.c)
	chaine = []
	if mode != "defi" and pv <= 0: stats.buts += 1; ev.append({"t": "gagne"}); return
	if boss == "sumo" and v > 0 and actions > 0: var r := mini(int(pv_max/8.0), pv_max-pv); pv += r; ev.append({"t": "soin", "v": r})
	if actions <= 0: ev.append({"t": "fini"}); return
	ev.append({"t": "action", "c": nouvelle_action()})

# ---------------------------------------------------------------- après un but
func recrue() -> int: return clampi(5+int(echelon*.7)+rng.randi_range(0, 2), 5, 10)
## deux choix, plus un par tir gardé
func propose() -> Array:
	var n := 2+actions; var remps := Donnees.REMP.keys().filter(func(id): return not id in banc and Donnees.REMP[id].ech <= echelon); melange(remps); var dons := melange(Donnees.CADEAUX.keys())
	choix = [{"t": "joueur", "v": recrue()}]; var premier := echelon == 0 and manche == 0
	if remps.size() and banc.size() < BANC_MAX and not premier: choix.append({"t": "remp", "id": remps.pop_back()})
	else: choix.append({"t": "don", "id": "muscu"}); dons.erase("muscu")
	while choix.size() < n:
		if remps.size() and banc.size() < BANC_MAX and not premier and choix.size() == 3: choix.append({"t": "remp", "id": remps.pop_back()})
		elif dons.size(): choix.append({"t": "don", "id": dons.pop_back()})
		else: break
	return choix
func prend(o: Dictionary, carte = null) -> void:
	match o.t:
		"joueur": equipe.append({"v": o.v})
		"remp": banc.append(o.id)
		"don":
			match o.id:
				"muscu": carte.v = mini(10, carte.v+2)
				"jumeau": equipe.append(carte.duplicate())
				"adieu":
					for i in equipe.size(): if is_same(equipe[i], carte): equipe.remove_at(i); break
	choix = []
func match_suivant() -> bool:       # vrai si on monte d'un échelon
	if boss: boss_vus.append(boss)
	manche += 1; var monte := manche > 1
	if monte: manche = 0; echelon += 1
	preparer(); return monte

# ---------------------------------------------------------------- défi du jour et sauvegarde
static func defi(jour: String) -> Partie:
	var p := Partie.new(); p.mode = "defi"; p.rng.seed = hash("une-deux 2 "+jour); p.equipe = Donnees.DEPART.map(func(v): return {"v": v}); p.echelon = p.rng.randi_range(1, 4)
	for i in 3: p.equipe.append({"v": p.rng.randi_range(6, 9)})
	var l := p.melange(Donnees.REMP.keys()); p.banc = [l[0], l[1]]; p.gardien = Donnees.NOMS_GARDIENS[p.rng.randi() % 16]; return p
const GARDE := ["mode", "doux", "echelon", "manche", "equipe", "banc", "boss_vus", "boss", "gardien", "choix", "stats", "pv", "pv_max"]
func vers_dict() -> Dictionary:
	var d := {"graine": str(rng.seed), "etat": str(rng.state)}
	for k in GARDE: var x = get(k); d[k] = x.duplicate(true) if x is Array or x is Dictionary else x
	return d
static func depuis(d: Dictionary) -> Partie:
	var p := Partie.new(); d = _ent(d)
	for k in GARDE: if d.has(k): p.set(k, d[k].duplicate(true) if d[k] is Array or d[k] is Dictionary else d[k])
	p.rng.seed = int(d.graine); p.rng.state = int(d.etat); return p
static func _ent(x):                # JSON rend des nombres à virgule : on revient aux entiers
	if x is float and x == floorf(x): return int(x)
	if x is Array: return x.map(func(y): return _ent(y))
	if x is Dictionary:
		var d := {}
		for k in x: d[k] = _ent(x[k])
		return d
	return x
