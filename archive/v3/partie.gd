class_name Partie extends RefCounted
## Les règles d'Une-Deux, sans aucun affichage. Chaque match est une énigme : un terrain fixe, toute l'équipe en main,
## un score à atteindre en UN tir, et trois essais. Le générateur garantit qu'une solution existe sans lancer le dé.
##   valeur du tir = points × multi ; multi = zone du tireur + combos
##   une-deux (même chiffre que la carte d'avant) : bat tout le monde, +1 multi
##   suite (juste un de plus) : +1 multi
##   case défendue : le chiffre doit atteindre celui du plus fort voisin, sinon un dé, une face rouge par point d'écart
const COL := 5
const RANG := 3
const N := COL*RANG
const BANC_MAX := 4
enum {VIDE, ETOILE, FLAQUE, TREMPLIN}
var rng := RandomNumberGenerator.new()
var mode := "ascension"        # "ascension", "defi" ou "lecon"
var doux := false
var echelon := 0
var manche := 0                # 0 = match, 1 = grand match
var equipe: Array = []         # cartes {v, t} ; t = talent ou ""
var banc: Array = []
var boss_vus: Array = []
var boss := ""
var gardien := "Marcel"
var choix: Array = []
var stats := {"buts": 0, "record": 0, "battus": 0, "combos": 0, "des": 0, "des_ok": 0, "lucarnes": 0, "essais": 0}
# --- l'énigme
var sol := PackedInt32Array()
var adv0 := PackedInt32Array()
var pat0 := PackedInt32Array()  # patrouille : -1 vers le fond, +1 vers nous
var chef0 := -1
var cible := 0
var lucarne := 0                # le score qui donne une récompense de plus
var solution: Array = []        # [[rang de la carte dans l'équipe jouée, case], …]
var actions := 3
var essais := 0                 # essais ratés sur ce match
var kine := false
var meilleur := 0               # défi : meilleur tir du jour
# --- action en cours
var main: Array = []
var s := {}
var chaine: Array = []         # [{c, k}]

func commencer(graine := 0) -> void:
	if graine: rng.seed = graine
	else: rng.randomize()
	equipe = Donnees.DEPART.map(func(v): return {"v": v, "t": ""}); preparer()
func a(id: String) -> bool: return id in banc
func melange(l: Array) -> Array:
	for i in range(l.size()-1, 0, -1): var j := rng.randi_range(0, i); var t = l[i]; l[i] = l[j]; l[j] = t
	return l
## les cartes qui jouent ce match
func joueurs() -> Array:
	if boss != "chat" or equipe.size() < 2: return equipe.duplicate()
	var l := equipe.duplicate(); var p := 0
	for i in l.size(): if l[i].v < l[p].v: p = i
	l.remove_at(p); return l

# ---------------------------------------------------------------- terrain
static func zone(k: int) -> int: return int(k/float(RANG))+1
static var _touche := []; static var _pres := []; static var _loin := []
static func _tables() -> void:
	for k in N:
		var c := int(k/float(RANG)); var r := k % RANG; var t := []; var p := []; var l := []
		for dc in [1, 0, -1, 2, -2]: for dr in [0, -1, 1, -2, 2]:
			if (dc == 0 and dr == 0) or c+dc < 0 or c+dc >= COL or r+dr < 0 or r+dr >= RANG: continue
			var q: int = (c+dc)*RANG+r+dr; l.append(q)
			if absi(dc) <= 1 and absi(dr) <= 1: p.append(q)
			if absi(dc)+absi(dr) == 1: t.append(q)
		_touche.append(t); _pres.append(p); _loin.append(l)
static func touche(k: int) -> Array: return _touche[k]
func neuf() -> Dictionary: return {"adv": adv0, "pat": pat0, "chef": chef0, "pris": 0, "k": -1, "v": 0, "points": 0, "bonus": 1 if a("supporter") else 0}
func gele(k: int) -> bool: return sol[k] == FLAQUE or (boss == "glacon" and k >= 3*RANG)
func cases(c: Dictionary, e := s) -> Array:
	var l: Array = [0, 1, 2] if e.k < 0 else (_loin[e.k] if c.t == "ailes" or sol[e.k] == TREMPLIN else _pres[e.k]); var o := []
	for k in l: if e.adv[k] == 0 and not (e.pris >> k) & 1 and not gele(k): o.append(k)
	return o
## chiffre d'un adversaire, chef compris
func chiffre(k: int, e := s) -> int: return 0 if e.adv[k] == 0 else e.adv[k]+(2 if e.chef >= 0 and k != e.chef else 0)
## tout ce qui arriverait si la carte c était posée en k : la seule source de vérité, pour le jeu, l'aperçu et le générateur
func examine(c: Dictionary, k: int, e := s) -> Dictionary:
	var suivi: bool = e.k >= 0; var v: int = e.v if suivi and c.t == "cameleon" else c.v; var ud: bool = suivi and v == e.v; var suite: bool = suivi and v == e.v+1; var bat := []; var fort := 0; var src := []; var foe := 0
	for q in _touche[k]: if e.adv[q] > 0: var n := chiffre(q, e); bat.append(q); fort = maxi(fort, n); foe += n
	var rouge := clampi(fort-v-(3 if c.t == "costaud" else 0), 0, 5)
	if ud or (v == 1 and banc.has("mamie")): rouge = 0
	if rouge > 0 and banc.has("chat"): rouge -= 1
	var pts := v; var fois := 1
	if boss == "mur" and v <= 2: pts = 0
	if c.t == "etoile": fois *= 2
	if sol[k] == ETOILE: fois *= 2
	if banc.has("geant") and c.v == vmax: fois *= 2; src.append(["geant", pts*fois/2, 0])
	var gain := pts*fois+foe; var mult := 0
	if banc.has("capitaine") and bat.size(): gain += 3*bat.size(); src.append(["capitaine", 3*bat.size(), 0])
	if ud and boss != "miroir":
		mult += 1
		if banc.has("jumelles"): mult += 1; src.append(["jumelles", 0, 1])
	if suite:
		mult += 1
		if banc.has("alpiniste"): mult += 1; src.append(["alpiniste", 0, 1])
	if rouge > 0 and banc.has("magicien"): mult += 2; src.append(["magicien", 0, 2])
	return {"v": v, "ud": ud, "suite": suite, "bat": bat, "fort": fort, "rouge": rouge, "gain": gain, "fois": fois, "mult": mult, "src": src}
var vmax := 0
func applique(c: Dictionary, k: int, x: Dictionary, e := s) -> Dictionary:
	var adv: PackedInt32Array = e.adv; var pat: PackedInt32Array = e.pat; var chef: int = e.chef; var pris: int = e.pris | (1 << k)
	if x.bat.size():
		adv = adv.duplicate(); pat = pat.duplicate()
		for q in x.bat:
			adv[q] = 0; pat[q] = 0
			if q == chef: chef = -1
	if marche:                  # les patrouilles avancent d'une case, ou font demi-tour
		var l := []
		for q in N: if pat[q] != 0: l.append(q)
		if l.size():
			adv = adv.duplicate(); pat = pat.duplicate()
			for q in l:
				var d := pat[q]; var va := _pas(q, d, adv, pris)
				if va < 0: d = -d; va = _pas(q, d, adv, pris)
				if va < 0: continue
				adv[va] = adv[q]; adv[q] = 0; pat[q] = 0; pat[va] = d
				if q == chef: chef = va
	return {"adv": adv, "pat": pat, "chef": chef, "pris": pris, "k": k, "v": x.v, "points": e.points+x.gain, "bonus": e.bonus+x.mult}
var marche := false
func _pas(q: int, d: int, adv: PackedInt32Array, pris: int) -> int:
	var r := q % RANG+d
	if r < 0 or r >= RANG: return -1
	return -1 if adv[q+d] > 0 or (pris >> (q+d)) & 1 or sol[q+d] == FLAQUE else q+d
## où ira la patrouille de la case q si on passe maintenant (pour la flèche)
func ira(q: int, e := s) -> int:
	var d: int = e.pat[q]; var va := _pas(q, d, e.adv, e.pris); return va if va >= 0 else _pas(q, -d, e.adv, e.pris)
func multi(e := s) -> int: return 0 if e.k < 0 else zone(e.k)+e.bonus
func valeur(e := s) -> int:
	if e.k < 0: return 0
	return (e.points+(4 if banc.has("boulanger") else 0))*multi(e)*(2 if banc.has("legende") and zone(e.k) == COL else 1)
func cadre(e := s) -> bool: return e.k >= 0 and (boss != "sumo" or zone(e.k) >= 4)       # le tir peut-il entrer ?
func assez(e := s) -> bool: return cadre(e) and valeur(e) >= cible
func apercu(c: Dictionary, k: int) -> Dictionary:
	var x := examine(c, k); var e := applique(c, k, x); x["valeur"] = valeur(e); x["cadre"] = cadre(e); return x

# ---------------------------------------------------------------- le chercheur de solutions
## faisceau : garde les « larg » meilleurs débuts. pmin = chance totale minimale acceptée (1 = jamais de dé)
func cherche(larg: int, pmin := 1.0, depart = null, reste = null) -> Dictionary:
	var l: Array = joueurs() if reste == null else reste; var f := [[neuf() if depart == null else depart, l, 1.0, []]]; var best := 0; var sol_ := []; var pb := 1.0
	for d in l.size():
		var g := []; var vus := {}
		for q in f:
			var e: Dictionary = q[0]; var m: Array = q[1]; var deja := {}
			for i in m.size():
				var c: Dictionary = m[i]; var id: String = str(c.v)+c.t
				if deja.has(id): continue
				deja[id] = 1; var m2 := m.duplicate(); m2.remove_at(i); var som := 0
				for z in m2: som += z.v
				for k in cases(c, e):
					var x := examine(c, k, e); var p: float = q[2]*(1.0-x.rouge/6.0)
					if p < pmin-.001: continue
					var e2 := applique(c, k, x, e); var val := valeur(e2) if cadre(e2) else 0; var ch: Array = q[3]+[[c, k]]
					if val > best or (val == best and p > pb): best = val; sol_ = ch; pb = p
					if m2.is_empty(): continue
					var cle := [e2.k, e2.pris, e2.points, e2.bonus, som, e2.v].hash()
					if vus.has(cle): continue
					vus[cle] = 1; g.append([e2, m2, p, ch, (e2.points+.8*som)*(multi(e2)+.9*m2.size())])
		if g.size() > larg: g.sort_custom(func(y, z): return y[4] > z[4]); g.resize(larg)
		f = g
		if f.is_empty(): break
	return {"v": best, "s": sol_, "p": pb}
## un joueur pressé : à chaque passe, la carte qui rapporte le plus tout de suite
func presse(bruit: float, r: RandomNumberGenerator) -> int:
	var e := neuf(); var m := joueurs(); var top := 0
	while m.size():
		var b := -1.0; var bc := {}; var bk := -1; var bx := {}
		for c in m: for k in cases(c, e):
			var x := examine(c, k, e)
			if x.rouge > 0: continue
			var u: float = (e.points+x.gain)*(zone(k)+e.bonus+x.mult)*(1.0+r.randf()*bruit)
			if u > b: b = u; bc = c; bk = k; bx = x
		if bk < 0: break
		e = applique(bc, bk, bx, e); m.erase(bc); top = maxi(top, valeur(e) if cadre(e) else 0)
	return top

# ---------------------------------------------------------------- le générateur d'énigmes
func preparer() -> void:
	gardien = Donnees.NOMS_GARDIENS[rng.randi() % Donnees.NOMS_GARDIENS.size()]; boss = ""; actions = 3; essais = 0
	if manche == 1:
		var pool: Array = Donnees.POOL_BOSS[echelon] if echelon < 8 else Donnees.GARDIENS.keys(); var libres := pool.filter(func(b): return not b in boss_vus)
		if libres.is_empty(): libres = pool
		if libres.size(): boss = libres[rng.randi() % libres.size()]
		if boss == "sumo" and equipe.size() < 5: boss = "pieuvre"
	actions = nb_essais(); genere()
func nb_essais() -> int: return 3-(1 if boss in ["robot", "astro"] else 0)
func _niveau() -> Dictionary: return Donnees.ECHELONS[mini(echelon, 7)]
func genere(essais_ := 12) -> void:
	if _touche.is_empty(): _tables()
	vmax = 0
	for c in equipe: vmax = maxi(vmax, c.v)
	var d := _niveau(); var ex: float = d.exige[manche]*(.8 if doux else 1.0); var note := -99.0; var garde := {}
	for i in essais_:
		_terrain(d); var sur := cherche(36)
		if sur.v < 4 or sur.s.size() < mini(3, equipe.size()): continue
		var c := ceili(sur.v*ex); var facile := 0
		for j in 10: if presse(.5, rng) >= c: facile += 1
		var combos := 0.0; var e := neuf()                       # une belle solution mélange duels et combos
		for q in sur.s: var x := examine(q[0], q[1], e); combos += (1 if x.ud or x.suite else 0)+(1 if x.bat.size() else 0); e = applique(q[0], q[1], x, e)
		var n: float = -facile*2.0+minf(combos, 4)*.6-absf(sur.v-d.ref[manche])/d.ref[manche]*1.5
		if n > note: note = n; garde = {"sol": sol.duplicate(), "adv": adv0, "pat": pat0, "chef": chef0, "v": sur.v}
	if garde.is_empty(): boss = ""; _terrain_vide(); garde = {"sol": sol, "adv": adv0, "pat": pat0, "chef": chef0, "v": 0}
	sol = garde.sol; adv0 = garde.adv; pat0 = garde.pat; chef0 = garde.chef; marche = _bouge(); var fin := cherche(140); solution = fin.s; var risque := cherche(60, .49)
	var f: float = fin.v*ex; var ref: float = d.ref[manche]*pow(1.35, maxi(0, echelon-7))*(.8 if doux else 1.0)
	cible = clampi(roundi(ref), ceili(f*.88), ceili(f)); lucarne = maxi(ceili(cible*1.25), roundi(lerpf(fin.v, maxi(fin.v, risque.v), .5)))
func _bouge() -> bool:
	for q in N: if pat0[q] != 0: return true
	return false
func _terrain_vide() -> void:
	sol = PackedInt32Array(); sol.resize(N); adv0 = PackedInt32Array(); adv0.resize(N); pat0 = PackedInt32Array(); pat0.resize(N); chef0 = -1
func _terrain(d: Dictionary) -> void:
	_terrain_vide(); var portee := mini(COL, joueurs().size()+1); var n: int = d.n[manche]+(1 if boss in ["pieuvre", "astro"] else 0)-(1 if a("videur") else 0); var l := melange(range(0, portee*RANG)); var par := [0, 0, 0, 0, 0]; var pos := []
	for k in l:
		var z := zone(k)-1
		if pos.size() < n and par[z] < (1 if z == 0 else 2) and not (z == 0 and echelon < 1): pos.append(k); par[z] += 1
	var nums := []
	for i in pos.size(): nums.append(rng.randi_range(d.min, d.max)+(1 if boss == "brume" else 0)+maxi(0, echelon-7))
	nums.sort(); var ordre := {}
	for k in pos: ordre[k] = zone(k)+rng.randf()*1.3          # plutôt les plus forts près du but
	pos.sort_custom(func(x, y): return ordre[x] < ordre[y])
	for i in pos.size(): adv0[pos[i]] = nums[i]
	var m := pos.duplicate(); melange(m)
	for i in mini(d.pat[manche], m.size()): pat0[m[i]] = 1 if (m[i] % RANG == 0 or (m[i] % RANG == 1 and rng.randf() < .5)) else -1
	if d.chef[manche] and m.size() > 1: chef0 = m[-1]; pat0[chef0] = 0
	var libres := melange(range(0, portee*RANG).filter(func(k): return adv0[k] == 0))
	for t in [[ETOILE, d.eto[manche]], [TREMPLIN, d.tre[manche]], [FLAQUE, d.flaque[manche]]]:
		for i in t[1]:
			for k in libres: if sol[k] == VIDE and not (t[0] == TREMPLIN and (zone(k) >= portee or zone(k) == 1)) and not (t[0] == FLAQUE and zone(k) == 1): sol[k] = t[0]; break
	marche = _bouge()

# ---------------------------------------------------------------- match
func coup_denvoi() -> void: kine = a("kine") and essais == 0; remise()
func remise() -> void:
	chaine = []; s = neuf(); main = joueurs(); vmax = 0
	for c in equipe: vmax = maxi(vmax, c.v)
func pose(i: int, k: int) -> Array:
	var c: Dictionary = main[i]; var x := examine(c, k); main.remove_at(i); chaine.append({"c": c, "k": k}); var ev := [{"t": "pose", "c": c, "k": k, "x": x}]
	if x.rouge > 0:
		var face := rng.randi_range(1, 6); var ok: bool = face > x.rouge; stats.des += 1; ev.append({"t": "de", "rouge": x.rouge, "face": face, "ok": ok})
		if ok: stats.des_ok += 1
		elif kine: kine = false; ev.append({"t": "kine"})
		else:
			var fort: int = x.bat.reduce(func(m, q): return q if chiffre(q) > chiffre(m) else m); ev.append({"t": "perdu", "valeur": valeur(), "adv": fort}); _rate(ev); return ev
	var avant := s; s = applique(c, k, x); stats.battus += x.bat.size(); stats.combos += 1 if x.ud or x.suite else 0; var mvt := []
	if marche:
		for q in N:
			if avant.pat[q] == 0 or q in x.bat: continue
			var va := q
			for z in [q-1, q+1]: if z >= 0 and z < N and int(z/float(RANG)) == int(q/float(RANG)) and s.pat[z] != 0 and s.adv[z] == avant.adv[q] and (avant.pat[z] == 0 or s.adv[q] == 0): va = z
			if va != q and s.adv[q] != avant.adv[q] or va != q and s.pat[q] == 0: mvt.append([q, va])
	ev.append({"t": "passe", "x": x, "points": s.points, "mult": multi(), "valeur": valeur(), "mvt": mvt}); return ev
func bloque() -> bool: return chaine.size() > 0 and main.all(func(c): return cases(c).is_empty())
func peut_tirer() -> bool: return chaine.size() > 0 and (assez() or (mode == "defi" and cadre()))
func tirer() -> Array:
	if not peut_tirer(): return []
	var v := valeur(); stats.record = maxi(stats.record, v); var ev := [{"t": "tir", "valeur": v, "lucarne": v >= lucarne}]
	if mode == "defi": meilleur = maxi(meilleur, v); _rate(ev); return ev
	stats.buts += 1; stats.lucarnes += 1 if v >= lucarne else 0; ev.append({"t": "gagne", "lucarne": v >= lucarne, "premier": essais == 0}); return ev
## abandonner l'action : l'essai est perdu, le terrain revient comme au début
func recommence() -> Array:
	if chaine.is_empty(): return []
	var ev := [{"t": "abandon"}]; _rate(ev); return ev
func _rate(ev: Array) -> void:
	essais += 1; stats.essais += 1
	if mode != "lecon": actions -= 1
	if actions <= 0: ev.append({"t": "fini"}); return
	remise(); ev.append({"t": "action"})

# ---------------------------------------------------------------- récompenses : deux choix, +1 du premier coup, +1 pour la lucarne
func propose(premier: bool, luc: bool) -> Array:
	var n := 2+(1 if premier else 0)+(1 if luc else 0); var place := equipe.size() < mini(Donnees.EQUIPE_MAX, 4+int(echelon*.7)); var remps := melange(Donnees.REMP.keys().filter(func(id): return not id in banc and Donnees.REMP[id].ech <= echelon)); var tal := melange(Donnees.TALENTS.keys()); var l := []
	if place: l.append({"t": "joueur", "v": rng.randi_range(1, mini(8, 3+echelon))})
	if echelon >= 1 or manche == 1:
		if remps.size() and banc.size() < BANC_MAX and (rng.randf() < .6 or manche == 1): l.append({"t": "remp", "id": remps.pop_back()})
		else: l.append({"t": "talent", "id": tal.pop_back()})
	l.append({"t": "don", "id": "plus" if echelon < 3 else "plus2"})
	while l.size() < n:
		if echelon == 0 and manche == 0: l.append({"t": "joueur", "v": 1+(l[0].v+rng.randi_range(0, 1)) % 3})
		elif remps.size() and banc.size() < BANC_MAX and rng.randf() < .5: l.append({"t": "remp", "id": remps.pop_back()})
		else: l.append({"t": "talent", "id": tal.pop_back()})
	l.resize(n); choix = l; return l
func prend(o: Dictionary, carte = null) -> void:
	match o.t:
		"joueur": equipe.append({"v": o.v, "t": ""})
		"remp": banc.append(o.id)
		"talent": carte.t = o.id
		"don": carte.v = mini(10, carte.v+(2 if o.id == "plus2" else 1))
	choix = []
func match_suivant() -> bool:       # vrai si on monte d'un échelon ; appeler preparer() ensuite
	if boss: boss_vus.append(boss)
	manche += 1; var monte := manche > 1
	if monte: manche = 0; echelon += 1
	return monte

# ---------------------------------------------------------------- défi du jour, leçons et sauvegarde
static func defi(jour: String, complet := true) -> Partie:
	var p := Partie.new(); p.mode = "defi"; p.rng.seed = hash("une-deux 3 "+jour); p.echelon = p.rng.randi_range(2, 5); var t := p.melange(Donnees.TALENTS.keys())
	for i in 5: p.equipe.append({"v": p.rng.randi_range(1, 7), "t": t[0] if i == 2 else ""})
	p.banc = [p.melange(Donnees.REMP.keys())[0]]; p.gardien = Donnees.NOMS_GARDIENS[p.rng.randi() % 16]; 
	if not complet: return p
	p.genere(8); p.cible = 0; p.lucarne = p.valeur_de(p.solution); return p
func valeur_de(l: Array) -> int:
	var e := neuf()
	for q in l: e = applique(q[0], q[1], examine(q[0], q[1], e), e)
	return valeur(e)
static func lecon(d: Dictionary) -> Partie:
	if _touche.is_empty(): _tables()
	var p := Partie.new(); p.mode = "lecon"; p.rng.randomize(); p.gardien = "Le Coach"; p._terrain_vide()
	for c in d.equipe: p.equipe.append({"v": c, "t": ""} if c is int else {"v": c[0], "t": c[1]})
	for k in d.get("adv", {}): p.adv0[k] = d.adv[k]
	for k in d.get("sol", {}): p.sol[k] = d.sol[k]
	for k in d.get("pat", {}): p.pat0[k] = d.pat[k]
	p.chef0 = d.get("chef", -1); p.marche = p._bouge(); p.vmax = 99; p.cible = d.cible; p.lucarne = 9999; var f := p.cherche(200, d.get("p", 1.0)); p.solution = f.s
	if p.cible == 0: p.cible = f.v          # les vraies énigmes demandent la meilleure solution
	return p
const GARDE := ["mode", "doux", "echelon", "manche", "equipe", "banc", "boss_vus", "boss", "gardien", "choix", "stats", "sol", "adv0", "pat0", "chef0", "cible", "lucarne", "actions", "essais"]
func vers_dict() -> Dictionary:
	var d := {"graine": str(rng.seed), "etat": str(rng.state)}
	for k in GARDE: var x = get(k); d[k] = Array(x) if x is PackedInt32Array else (x.duplicate(true) if x is Array or x is Dictionary else x)
	return d
static func depuis(d: Dictionary) -> Partie:
	if _touche.is_empty(): _tables()
	var p := Partie.new(); d = _ent(d)
	for k in GARDE: if d.has(k): p.set(k, PackedInt32Array(d[k]) if k in ["sol", "adv0", "pat0"] else (d[k].duplicate(true) if d[k] is Array or d[k] is Dictionary else d[k]))
	p.rng.seed = int(d.graine); p.rng.state = int(d.etat); p.marche = p._bouge(); p.vmax = 0
	for c in p.equipe: p.vmax = maxi(p.vmax, c.v)
	p.solution = p.cherche(140).s; return p
static func _ent(x):                # JSON rend des nombres à virgule : on revient aux entiers
	if x is float and x == floorf(x): return int(x)
	if x is Array: return x.map(func(y): return _ent(y))
	if x is Dictionary:
		var d := {}
		for k in x: d[k] = _ent(x[k])
		return d
	return x
