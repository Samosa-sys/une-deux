class_name Partie extends RefCounted
## Les règles d'Une-Deux, sans aucun affichage. Chaque match est une énigme : un terrain fixe, toute l'équipe en main,
## un score à atteindre en UN tir, et trois essais. Le générateur garantit qu'une solution existe sans lancer le dé.
##   valeur du tir = points × multi ; multi = zone du tireur + combos
##   une-deux (même chiffre que la carte d'avant) : bat tout le monde sauf le vigile, +1 multi, une seule fois par chiffre et par tir
##   suite (juste un de plus) : +1 multi
##   effectif réduit (niveaux les plus durs) : on garde toutes ses cartes en main mais on en pose moins, ou on choisit ses remplaçants
##   case défendue : le chiffre doit atteindre celui du plus fort voisin, sinon un dé, une face rouge par point d'écart
const COL := 5
const RANG := 3
const N := COL*RANG
const BANC_MAX := 4
enum {VIDE, ETOILE, FLAQUE, TREMPLIN, TUNNEL, BASSE}
enum {NORMAL, VIGILE, JALOUX, COPIEUR, SABOTEUR}
const BAS_MAX := 4
const OBJETS_MAX := 3
const VIES := 3
const DERNIER := 128            # place de départ au classement
## les remplaçants qui changent le calcul, en bits pour que le chercheur aille vite
const B_SUPPORTER := 1 << 0
const B_BOULANGER := 1 << 1
const B_CAPITAINE := 1 << 2
const B_MAMIE := 1 << 3
const B_JUMELLES := 1 << 4
const B_ALPINISTE := 1 << 5
const B_MAGICIEN := 1 << 6
const B_CHAT := 1 << 7
const B_GEANT := 1 << 8
const B_LEGENDE := 1 << 9
const B_PROF := 1 << 10
const B_POETE := 1 << 11
const B_FACTRICE := 1 << 12
const B_COIFFEUR := 1 << 13
const B_RADIN := 1 << 14
const B_FUSEE := 1 << 15
const B_METRONOME := 1 << 16
const B_COACH := 1 << 17
const B_DIX := 1 << 18
const B_FANFARE := 1 << 19
const B_ARBITRE := 1 << 20
const B_TIREUR := 1 << 21
const B_VOLANT := 1 << 22
const B_BANQUIER := 1 << 23
const B_COLLECTION := 1 << 24
const B_BUTEUSE := 1 << 25
const B_FANTOME := 1 << 26
const B_BOULE := 1 << 27
const B_SPRINTEUSE := 1 << 28
const B_PRESIDENTE := 1 << 29
const BITS := {"supporter": 1 << 0, "boulanger": 1 << 1, "capitaine": 1 << 2, "mamie": 1 << 3, "jumelles": 1 << 4, "alpiniste": 1 << 5, "magicien": 1 << 6, "chat": 1 << 7, "geant": 1 << 8, "legende": 1 << 9, "prof": 1 << 10, "poete": 1 << 11, "factrice": 1 << 12, "coiffeur": 1 << 13, "radin": 1 << 14, "fusee": 1 << 15, "metronome": 1 << 16, "coach": 1 << 17, "dix": 1 << 18, "fanfare": 1 << 19, "arbitre": 1 << 20, "tireur": 1 << 21, "volant": 1 << 22, "banquier": 1 << 23, "collection": 1 << 24, "buteuse": 1 << 25, "fantome": 1 << 26, "boule": 1 << 27, "sprinteuse": 1 << 28, "presidente": 1 << 29}
const Z := [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 5]
## où en est l'action
class Etat:
	var adv: PackedInt32Array
	var pat: PackedInt32Array
	var typ: PackedInt32Array
	var chef := -1
	var pris := 0
	var k := -1
	var v := 0
	var points := 0
	var bonus := 0
	var fait := 0           # une-deux déjà faits (bit v ; bit v+16 pour le deuxième, avec l'Arbitre)
	var nb := 0             # cartes posées
	var combos := 0
	var comb := false       # la dernière passe était un combo
	var vus := 0            # chiffres déjà posés
	var battus := 0
	var brut := 0           # chiffre écrit sur la dernière carte
	var tal := ""
	var sab := 0            # saboteurs encore là
	var mvt: Array = []     # déplacements des patrouilles à la dernière passe
## ce que ferait une carte sur une case
class Coup:
	var v := 0
	var ud := false
	var use := false        # une-deux déjà fait avec ce chiffre
	var suite := false
	var bat: Array = []
	var fort := 0           # le chiffre qu'il faut atteindre
	var rouge := 0
	var gain := 0
	var fois := 1
	var mult := 0
	var src: Array = []     # [remplaçant, points, multi]
	var valeur := 0
	var cadre := false
var rng := RandomNumberGenerator.new()
var mode := "ascension"        # "ascension", "course", "defi" ou "lecon"
var doux := false
var echelon := 0
var manche := 0                # 0 = match, 1 = grand match
var equipe: Array = []         # cartes {v, t} ; t = talent ou ""
var banc: Array = []
var objets: Array = []         # à usage unique
var lim_c := 0                 # cartes qu'on a le droit de poser ce match ; 0 = toutes
var lim_b := 0                 # remplaçants actifs ce match ; 0 = tous
var actifs: Array = []         # ceux qu'on a choisis
var actifs_sol: Array = []     # ceux de la solution
var ouverts: Array = []        # bonus débloqués ; vide = tous
var boude: Array = []          # proposés et refusés récemment : on montre autre chose
var boss_vus: Array = []
var boss := ""
var gardien := "Marcel"
var choix: Array = []
var stats := {"buts": 0, "record": 0, "battus": 0, "combos": 0, "des": 0, "des_ok": 0, "lucarnes": 0, "essais": 0}
# --- Course de défi
var etape := 0
var place := DERNIER
var vies := VIES
var routes: Array = []
var route := {}
# --- l'énigme
var consigne := ""
var typ0 := PackedInt32Array()
var sol := PackedInt32Array()
var adv0 := PackedInt32Array()
var pat0 := PackedInt32Array()  # patrouille : -1 vers le fond, +1 vers nous
var chef0 := -1
var cible := 0
var lucarne := 0                # le score qui donne une récompense de plus
var solution: Array = []        # [[rang de la carte dans l'équipe jouée, case], …]
var actions := 3
var essais_max := 3
var essais := 0                 # essais ratés sur ce match
var kine := false
var meilleur := 0               # défi : meilleur tir du jour
# --- action en cours
var main: Array = []
var s := Etat.new()
var bm := 0                     # le banc, en bits
var tot := 0                    # cartes jouables dans l'action
var plein := 0                  # cartes qu'on peut vraiment poser
var vmin := 0
var ombres: Array = []          # doubles des cartes « Double jeu »
var chaine: Array = []         # [{c, k}]

func commencer(graine := 0) -> void:
	if graine: rng.seed = graine
	else: rng.randomize()
	equipe = Donnees.DEPART.map(func(v): return {"v": v, "t": ""}); _visages(); preparer()
func a(id: String) -> bool: return id in banc and (lim_b == 0 or id in actifs or id in AVANT)
## ces remplaçants agissent avant le coup d'envoi : ils ne prennent pas de place sur un banc réduit
const AVANT := ["videur", "jardinier", "cheffe", "sauveur"]
func au_choix() -> Array: return banc.filter(func(id): return not id in AVANT)
## faire entrer ou sortir un remplaçant, avant la première passe
func change(id: String) -> bool:
	if lim_b == 0 or chaine.size() or not id in banc or id in AVANT: return false
	if id in actifs: actifs.erase(id)
	else:
		if actifs.size() >= lim_b: actifs.pop_front()
		actifs.append(id)
	remise(); return true
## un visage par carte : deux cartes de même chiffre ne se ressemblent pas, tant qu'il reste des têtes
func _visages(avant := []) -> void:         # avant = [[carte, chiffre], …] : celles qui n'ont pas bougé gardent leur tête
	var pareil := func(c): return avant.any(func(q): return is_same(q[0], c) and q[1] == c.v)
	var l := equipe.filter(pareil)+equipe.filter(func(c): return not pareil.call(c))
	for i in l.size():
		if not l[i].has("n"): l[i].n = randi() % Donnees.VISAGES
		l[i].n = _visage_libre(l[i].v, l[i].n, l.slice(0, i))
static func _visage_libre(v: int, n: int, autres: Array) -> int:
	for d in Donnees.VISAGES:
		var x := (n+d) % Donnees.VISAGES
		if not autres.any(func(c): return c.v == v and c.get("n", 0) == x): return x
	return n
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
static func zone(k: int) -> int: return Z[k]
static var _touche := []; static var _pres := []; static var _loin := []; static var _diag := []
static func _tables() -> void:
	for k in N:
		var c := int(k/float(RANG)); var r := k % RANG; var t := []; var p := []; var l := []; var g := []
		for dc in [1, 0, -1, 2, -2]: for dr in [0, -1, 1, -2, 2]:
			if (dc == 0 and dr == 0) or c+dc < 0 or c+dc >= COL or r+dr < 0 or r+dr >= RANG: continue
			var q: int = (c+dc)*RANG+r+dr; l.append(q)
			if absi(dc) <= 1 and absi(dr) <= 1: p.append(q)
			if absi(dc)+absi(dr) == 1: t.append(q)
			if absi(dc) == 1 and absi(dr) == 1: g.append(q)
		_touche.append(t); _pres.append(p); _loin.append(l); _diag.append(g)
static func touche(k: int) -> Array: return _touche[k]
func neuf() -> Etat:
	bm = 0; tot = 0; vmin = 99
	for id in (actifs if lim_b else banc): bm |= BITS.get(id, 0)
	for c in joueurs(): tot += 2 if c.t == "revenant" else 1; vmin = mini(vmin, c.v)
	plein = mini(tot, lim_c) if lim_c else tot
	var e := Etat.new(); e.adv = adv0; e.pat = pat0; e.typ = typ0; e.chef = chef0; e.bonus = 1 if bm & B_SUPPORTER else 0
	for q in N: if typ0[q] == SABOTEUR and adv0[q] > 0: e.sab += 1
	return e
func gele(k: int) -> bool: return (sol[k] == FLAQUE and not bm & B_FANTOME) or (boss == "glacon" and k >= 3*RANG)
func cases(c: Dictionary, e: Etat = s) -> Array:
	var l: Array = [0, 1, 2]; var o := []
	if lim_c and e.nb >= lim_c: return o
	if e.k >= 0:
		l = _loin[e.k] if c.t == "ailes" or sol[e.k] == TREMPLIN or (bm & B_SPRINTEUSE and c.v <= 2) else _pres[e.k]
		if sol[e.k] == TUNNEL:
			l = l.duplicate()
			for q in N: if sol[q] == TUNNEL and q != e.k and not q in l: l.append(q)
	for k in l:
		if e.adv[k] > 0 or (e.pris >> k) & 1 or gele(k) or (sol[k] == BASSE and c.v > BAS_MAX): continue
		if consigne == "avant" and e.k >= 0 and Z[k] < Z[e.k]: continue
		o.append(k)
	return o
## chiffre d'un adversaire en ce moment : chef, jaloux et copieur compris
func chiffre(k: int, e: Etat = s) -> int:
	var n := e.adv[k]
	if n == 0: return 0
	if e.typ[k] == COPIEUR: return e.v+1 if e.k >= 0 else n
	return n+(2 if e.chef >= 0 and k != e.chef else 0)+(e.combos if e.typ[k] == JALOUX else 0)
## tout ce qui arriverait si la carte c était posée en k : la seule source de vérité, pour le jeu, l'aperçu et le générateur
func examine(c: Dictionary, k: int, e: Etat = s) -> Coup:
	var x := Coup.new(); var suivi := e.k >= 0; var t: String = c.t; var v: int = e.v if suivi and t == "cameleon" else c.v; var foe := 0; var force := v+(3 if t == "costaud" else 0); var pile := 0
	x.v = v
	if suivi and v == e.v: x.use = (e.fait >> v) & 1 and not (bm & B_ARBITRE and not (e.fait >> (v+16)) & 1); x.ud = not x.use
	x.suite = suivi and not x.ud and (v == e.v+1 or t == "relais" or (bm & B_POETE and v == e.v-1))
	for q in _touche[k]:
		if e.adv[q] == 0: continue
		var n := chiffre(q, e); x.bat.append(q); foe += n
		if n == v: pile += 1
		if n > x.fort and not (x.ud and e.typ[q] != VIGILE): x.fort = n
	if t == "tornade": for q in _diag[k]: if e.adv[q] > 0: var n := chiffre(q, e); if n <= force: x.bat.append(q); foe += n
	x.rouge = clampi(x.fort-force, 0, 5); var nb := x.bat.size()
	if v == 1 and bm & B_MAMIE: x.rouge = 0
	if x.rouge > 0 and bm & B_CHAT: x.rouge -= 1
	var pts := 0 if boss == "mur" and v <= 2 else v
	if t == "etoile": x.fois *= 2
	if sol[k] == ETOILE: x.fois *= 2
	if bm:
		if bm & B_GEANT and c.v == vmax: x.src.append(["geant", pts*x.fois, 0]); x.fois *= 2
		if bm & B_METRONOME and e.nb == 2: x.src.append(["metronome", pts*x.fois, 0]); x.fois *= 2
	x.gain = pts*x.fois+foe
	if t == "endurant": x.gain += 2*e.nb
	if (x.ud and boss != "miroir") or (x.suite and e.sab == 0): x.mult = 1
	if t == "meneur": x.mult += 1
	if bm:
		if bm & B_CAPITAINE and nb: _aide(x, "capitaine", 3*nb, 0)
		if bm & B_PROF and v <= 3: _aide(x, "prof", 3, 0)
		if bm & B_COIFFEUR and v >= 4 and v <= 6: _aide(x, "coiffeur", 3, 0)
		if bm & B_COACH and t != "": _aide(x, "coach", 4, 0)
		if bm & B_FUSEE and suivi and Z[k] > Z[e.k]: _aide(x, "fusee", 2, 0)
		if bm & B_JUMELLES and x.ud and boss != "miroir": _aide(x, "jumelles", 0, 1)
		if bm & B_ALPINISTE and x.suite and e.sab == 0: _aide(x, "alpiniste", 0, 1)
		if bm & B_DIX and pile: _aide(x, "dix", 0, 1)
		if bm & B_BOULE and nb >= 2: _aide(x, "boule", 0, 2)
		if bm & B_FACTRICE and suivi and not k in _pres[e.k]: _aide(x, "factrice", 0, 2)
		if bm & B_FANFARE and e.comb and (x.ud or x.suite): _aide(x, "fanfare", 0, 1)
		if bm & B_MAGICIEN and x.rouge > 0: _aide(x, "magicien", 0, 2)
		if bm & B_COLLECTION and not (e.vus >> v) & 1 and _bits(e.vus) == 3: _aide(x, "collection", 0, 2)
		if bm & B_PRESIDENTE and e.nb+1 == plein: _aide(x, "presidente", 0, 3)
	return x
func _aide(x: Coup, id: String, pts: int, m: int) -> void: x.gain += pts; x.mult += m; x.src.append([id, pts, m])
static func _bits(n: int) -> int:
	var c := 0
	while n: n &= n-1; c += 1
	return c
var vmax := 0
func applique(c: Dictionary, k: int, x: Coup, e: Etat = s) -> Etat:
	var f := Etat.new(); f.adv = e.adv; f.pat = e.pat; f.typ = e.typ; f.chef = e.chef; f.pris = e.pris | (1 << k); f.k = k; f.v = x.v; f.points = e.points+x.gain; f.bonus = e.bonus+x.mult; f.nb = e.nb+1; f.vus = e.vus | (1 << x.v); f.battus = e.battus+x.bat.size(); f.brut = c.v; f.tal = c.t; f.sab = e.sab; f.fait = e.fait
	f.comb = x.ud or x.suite; f.combos = e.combos+(1 if f.comb else 0)
	if x.ud: f.fait |= 1 << (x.v+16 if (e.fait >> x.v) & 1 else x.v)
	if x.bat.size():
		f.adv = f.adv.duplicate(); f.pat = f.pat.duplicate()
		for q in x.bat:
			f.adv[q] = 0; f.pat[q] = 0
			if q == f.chef: f.chef = -1
			if f.typ[q] == SABOTEUR: f.sab -= 1
	if marche:                  # les patrouilles avancent d'une case, ou font demi-tour
		var l := []
		for q in N: if f.pat[q] != 0: l.append(q)
		if l.size():
			f.adv = f.adv.duplicate(); f.pat = f.pat.duplicate(); f.typ = f.typ.duplicate()
			for q in l:
				var d := f.pat[q]; var va := _pas(q, d, f.adv, f.pris)
				if va < 0: d = -d; va = _pas(q, d, f.adv, f.pris)
				if va < 0: continue
				f.adv[va] = f.adv[q]; f.adv[q] = 0; f.pat[q] = 0; f.pat[va] = d; f.typ[va] = f.typ[q]; f.typ[q] = 0; f.mvt.append([q, va])
				if q == f.chef: f.chef = va
	return f
var marche := false
func _pas(q: int, d: int, adv: PackedInt32Array, pris: int) -> int:
	var r := q % RANG+d
	if r < 0 or r >= RANG: return -1
	return -1 if adv[q+d] > 0 or (pris >> (q+d)) & 1 or sol[q+d] == FLAQUE else q+d
## où ira la patrouille de la case q si on passe maintenant (pour la flèche)
func ira(q: int, e: Etat = s) -> int:
	var d: int = e.pat[q]; var va := _pas(q, d, e.adv, e.pris); return va if va >= 0 else _pas(q, -d, e.adv, e.pris)
func multi(e: Etat = s) -> int:
	if e.k < 0: return 0
	var m: int = Z[e.k]+e.bonus
	if e.tal == "buteur": m += 2
	if bm:
		if bm & B_TIREUR and e.k % RANG == 1: m += 2
		if bm & B_VOLANT and Z[e.k] <= 3: m += 2
		if bm & B_BANQUIER: m += int(e.points/20.0)
	return m
func valeur(e: Etat = s) -> int:
	if e.k < 0: return 0
	var pts := e.points
	if bm:
		if bm & B_BOULANGER: pts += 4
		if bm & B_BUTEUSE: pts += 2*e.v
		if bm & B_RADIN: pts += 5*maxi(0, tot-e.nb)
	return pts*multi(e)*(2 if bm & B_LEGENDE and Z[e.k] == COL else 1)
func respecte(e: Etat = s) -> bool:          # la consigne du match
	match consigne:
		"petite": return e.brut == vmin
		"tous": return e.nb >= plein
		"trois": return e.battus >= 3
		"zones": return e.pris & 7 and e.pris & 56 and e.pris & 448 and e.pris & 3584 and e.pris & 28672
		"milieu": return e.k % RANG == 1
		"combos": return e.combos >= 3
	return true
func cadre(e: Etat = s) -> bool: return e.k >= 0 and (boss != "sumo" or Z[e.k] >= 4) and (consigne == "" or respecte(e))       # le tir peut-il entrer ?
func assez(e: Etat = s) -> bool: return cadre(e) and valeur(e) >= cible
func apercu(c: Dictionary, k: int) -> Coup:
	var x := examine(c, k); var e := applique(c, k, x); x.valeur = valeur(e); x.cadre = cadre(e); return x
## la main après avoir joué la carte i ; « Double jeu » laisse un double sans talent
func reste(m: Array, i: int) -> Array:
	var c: Dictionary = m[i]; var l := m.duplicate(); l.remove_at(i)
	if c.t == "revenant": l.append(ombre(c))
	return l
func ombre(c: Dictionary) -> Dictionary:
	for q in ombres: if is_same(q[0], c): q[1].v = c.v; return q[1]
	var o := {"v": c.v, "t": "", "o": true}; ombres.append([c, o]); return o

# ---------------------------------------------------------------- le chercheur de solutions
## faisceau : garde les « larg » meilleurs débuts. pmin = chance totale minimale acceptée (1 = jamais de dé)
func cherche(larg: int, pmin := 1.0, depart = null, en_main = null) -> Dictionary:
	var l: Array = joueurs() if en_main == null else en_main; var f := [[neuf() if depart == null else depart, l, 1.0, []]]; var best := 0; var sol_ := []; var pb := 1.0
	for d in N:
		var g := []; var vus := {}
		for q in f:
			var e: Etat = q[0]; var m: Array = q[1]; var deja := {}
			for i in m.size():
				var c: Dictionary = m[i]; var id: int = c.v*31+(hash(c.t) if c.t else 0)
				if deja.has(id): continue
				deja[id] = 1; var m2 := reste(m, i); var som := 0
				for z in m2: som += z.v
				for k in cases(c, e):
					var x := examine(c, k, e); var p: float = q[2]*(1.0-x.rouge/6.0)
					if p < pmin-.001: continue
					var e2 := applique(c, k, x, e); var val := valeur(e2) if cadre(e2) else 0; var ch: Array = q[3]+[[c, k]]
					if val > best or (val == best and p > pb): best = val; sol_ = ch; pb = p
					if m2.is_empty() or (lim_c and e2.nb >= lim_c): continue
					var cle := [e2.k, e2.pris, e2.points, e2.bonus, som, e2.v, e2.fait, e2.battus].hash()
					if vus.has(cle): continue
					vus[cle] = 1; g.append([e2, m2, p, ch, (e2.points+.8*som)*(multi(e2)+.9*(mini(m2.size(), lim_c-e2.nb) if lim_c else m2.size()))])
		if g.size() > larg: g.sort_custom(func(y, z): return y[4] > z[4]); g.resize(larg)
		f = g
		if f.is_empty(): break
	return {"v": best, "s": sol_, "p": pb}
## la même chose, en essayant tous les bancs possibles quand il est réduit ; le meilleur reste dans actifs_sol
func cherche_tout(larg: int, pmin := 1.0) -> Dictionary:
	actifs_sol = []
	if lim_b == 0: return cherche(larg, pmin)
	var av := actifs; var top := {"v": -1}
	for l in _bancs():
		actifs = l; var f := cherche(mini(larg, 45), pmin)
		if f.v > top.v: top = f; actifs_sol = l
	actifs = actifs_sol; var f2 := cherche(larg, pmin); actifs = av; neuf(); return f2 if f2.v >= top.v else top
func _bancs() -> Array:
	var c := au_choix(); var o := []
	for m in 1 << c.size():
		if _bits(m) == mini(lim_b, c.size()): o.append(range(c.size()).filter(func(i): return (m >> i) & 1).map(func(i): return c[i]))
	return o
## un joueur pressé : à chaque passe, la carte qui rapporte le plus tout de suite
func presse(bruit: float, r: RandomNumberGenerator) -> int:
	var e := neuf(); var m := joueurs(); var top := 0
	while m.size():
		var b := -1.0; var bc := {}; var bk := -1; var bx: Coup = null
		for c in m: for k in cases(c, e):
			var x := examine(c, k, e)
			if x.rouge > 0: continue
			var u: float = (e.points+x.gain)*(zone(k)+e.bonus+x.mult)*(1.0+r.randf()*bruit)
			if u > b: b = u; bc = c; bk = k; bx = x
		if bk < 0: break
		e = applique(bc, bk, bx, e); m = reste(m, m.find(bc)); top = maxi(top, valeur(e) if cadre(e) else 0)
	return top

# ---------------------------------------------------------------- le générateur d'énigmes
func preparer() -> void:
	gardien = Donnees.NOMS_GARDIENS[rng.randi() % Donnees.NOMS_GARDIENS.size()]; boss = ""; consigne = ""; essais = 0
	if mode == "course": boss = route.get("boss", ""); consigne = route.get("consigne", "")
	elif manche == 1:
		var pool: Array = Donnees.POOL_BOSS[echelon] if echelon < 8 else Donnees.GARDIENS.keys(); var libres := pool.filter(func(b): return not b in boss_vus)
		if libres.is_empty(): libres = pool
		if libres.size(): boss = libres[rng.randi() % libres.size()]
		if boss == "sumo" and equipe.size() < 5: boss = "pieuvre"
	_limites(); actions = nb_essais(); essais_max = actions; genere()
## l'effectif réduit : à partir de « Au-delà » dans l'ascension, par un piment dans la Course de défi
func _limites() -> void:
	lim_c = 0; lim_b = 0
	if mode == "course":
		var m: Array = route.get("mods", [])
		if "cinq" in m: lim_c = 5
		if "banc" in m: lim_b = 2
	elif mode == "ascension" and echelon >= 8:
		if manche == 0 or echelon >= 10: lim_c = 5
		if manche == 1 or echelon >= 9: lim_b = 2
	if boss == "chat" and lim_c: boss = "pieuvre"        # il retient déjà une carte
	if joueurs().size() <= lim_c: lim_c = 0
	if au_choix().size() <= lim_b: lim_b = 0
	actifs = au_choix().slice(0, lim_b)
func nb_essais() -> int: return 3-(1 if boss in ["robot", "astro"] else 0)+(1 if a("sauveur") else 0)
func _niveau() -> Dictionary:
	if mode != "course": return Donnees.ECHELONS[mini(echelon, 7)]
	var d := division(); var pas := etape % Donnees.PAR_DIVISION; var plus := maxi(0, etape-Donnees.PAR_DIVISION*Donnees.DIVISIONS.size()); var chaud: bool = route.get("chaud", false); var ex: float = minf(.97, [.7, .78, .83, .87, .9, .93][d]+.012*pas+(.03 if chaud else 0.0)+.005*plus)
	var n: int = [3, 4, 4, 5, 5, 6][d]+(1 if chaud else 0); var o := {"n": [n, n], "min": 2+d+int(plus/5.0), "max": 5+d+int(pas/2.0)+int(plus/3.0), "exige": [ex, ex]}
	for z in ["pat", "chef", "flaque", "vig", "jal", "cop", "sab", "tun", "bas"]: o[z] = [0, 0]
	o["eto"] = [1, 1]; o["tre"] = [etape % 2, etape % 2]
	for m in route.get("mods", []):
		for z in Donnees.PIMENTS[m].d: for i in 2: o[z][i] += Donnees.PIMENTS[m].d[z]
	return o
static var essais_gen := 12      # terrains comparés pour choisir une belle énigme ; moins sur téléphone
func genere(essais_ := essais_gen) -> void:
	if _touche.is_empty(): _tables()
	vmax = 0
	for c in equipe: vmax = maxi(vmax, c.v)
	var d := _niveau(); var ex: float = d.exige[manche]; if lim_c or lim_b: ex = minf(.985, ex+(.055 if lim_c else 0.0)+(.02 if lim_b else 0.0))      # moins de cartes = moins de combinaisons : il faut viser plus juste
	ex *= .8 if doux else 1.0; var note := -99.0; var garde := {}; var ref: float = d.ref[manche] if d.has("ref") else 0.0
	for i in essais_:
		_terrain(d); var sur := cherche(36)
		if sur.v < 4 or sur.s.size() < mini(3, equipe.size()): continue
		var c := ceili(sur.v*ex); var facile := 0
		for j in 10: if presse(.5, rng) >= c: facile += 1
		var combos := 0.0; var e := neuf()                       # une belle solution mélange duels et combos
		for q in sur.s: var x := examine(q[0], q[1], e); combos += (1 if x.ud or x.suite else 0)+(1 if x.bat.size() else 0); e = applique(q[0], q[1], x, e)
		var n: float = -facile*2.0+minf(combos, 4 if ref else 7)*.6-(absf(sur.v-ref)/ref*1.5 if ref else 0.0)
		if lim_c:                # mieux : la carte à laisser de côté n'est pas la plus petite
			var hors := 0; var pris: Array = sur.s.map(func(q): return q[0])
			for z in joueurs(): if not pris.any(func(q): return is_same(q, z)) and z.v > vmin: hors += 1
			n += 1.2*mini(hors, 2)
		if n > note: note = n; garde = {"sol": sol.duplicate(), "adv": adv0, "pat": pat0, "typ": typ0, "chef": chef0, "v": sur.v}
	if garde.is_empty():
		if consigne: consigne = ""; genere(essais_); return        # consigne impossible avec cette équipe : on l'enlève
		boss = ""; _terrain_vide(); garde = {"sol": sol, "adv": adv0, "pat": pat0, "typ": typ0, "chef": chef0, "v": 0}
	sol = garde.sol; adv0 = garde.adv; pat0 = garde.pat; typ0 = garde.typ; chef0 = garde.chef; marche = _bouge(); var fin := cherche_tout(140); solution = fin.s; var av := actifs; if lim_b: actifs = actifs_sol
	var risque := cherche(60, .49); actifs = av
	var f: float = fin.v*ex; cible = ceili(f)
	if ref: cible = clampi(roundi(ref*pow(1.35, maxi(0, echelon-7))*(.8 if doux else 1.0)), ceili(f*(ex if lim_c or lim_b else .88)), ceili(f))
	lucarne = maxi(ceili(cible*(1.25 if ex < .9 else 1.1)), roundi(lerpf(fin.v, maxi(fin.v, risque.v), .5)))
func _bouge() -> bool:
	for q in N: if pat0[q] != 0: return true
	return false
func _terrain_vide() -> void:
	sol = PackedInt32Array(); sol.resize(N); adv0 = PackedInt32Array(); adv0.resize(N); pat0 = PackedInt32Array(); pat0.resize(N); typ0 = PackedInt32Array(); typ0.resize(N); chef0 = -1
func _terrain(d: Dictionary) -> void:
	_terrain_vide(); var portee := mini(COL, (mini(joueurs().size(), lim_c) if lim_c else joueurs().size())+1); var n: int = d.n[manche]+(1 if boss in ["pieuvre", "astro"] else 0)-(1 if a("videur") else 0); var l := melange(range(0, portee*RANG)); var par := [0, 0, 0, 0, 0]; var pos := []
	for k in l:
		var z := zone(k)-1
		if pos.size() < n and par[z] < (1 if z == 0 else 2) and not (z == 0 and echelon < 1 and mode != "course"): pos.append(k); par[z] += 1
	var nums := []
	for i in pos.size(): nums.append(rng.randi_range(d.min, d.max)+(1 if boss == "brume" else 0)-(1 if a("cheffe") else 0)+(maxi(0, echelon-7) if mode != "course" else 0))
	nums.sort(); var ordre := {}
	for k in pos: ordre[k] = zone(k)+rng.randf()*1.3          # plutôt les plus forts près du but
	pos.sort_custom(func(x, y): return ordre[x] < ordre[y])
	for i in pos.size(): adv0[pos[i]] = nums[i]
	var m := pos.duplicate(); melange(m)
	for i in mini(d.pat[manche], m.size()): pat0[m[i]] = 1 if (m[i] % RANG == 0 or (m[i] % RANG == 1 and rng.randf() < .5)) else -1
	if d.chef[manche] and m.size() > 1: chef0 = m[-1]; pat0[chef0] = 0
	var ts := []                    # les spéciaux ; le chef reste un chef
	for t in [["vig", VIGILE], ["jal", JALOUX], ["cop", COPIEUR], ["sab", SABOTEUR]]: if d.has(t[0]): for i in d[t[0]][manche]: ts.append(t[1])
	melange(m)
	for q in m: if q != chef0 and ts.size(): typ0[q] = ts.pop_front()
	var libres := melange(range(0, portee*RANG).filter(func(k): return adv0[k] == 0))
	if d.has("tun") and d.tun[manche]:      # deux tunnels à trois zones d'écart au moins
		var u := libres.filter(func(k): return Z[k] <= 2); var w := libres.filter(func(k): return Z[k] >= 4)
		if u.size() and w.size(): sol[u[0]] = TUNNEL; sol[w[0]] = TUNNEL
	for t in [[ETOILE, d.eto[manche]+(1 if a("jardinier") else 0)], [TREMPLIN, d.tre[manche]], [FLAQUE, d.flaque[manche]], [BASSE, d.bas[manche] if d.has("bas") else 0]]:
		for i in t[1]:
			for k in libres: if sol[k] == VIDE and not (t[0] == TREMPLIN and (zone(k) >= portee or zone(k) == 1)) and not (t[0] == FLAQUE and zone(k) == 1): sol[k] = t[0]; break
	marche = _bouge()

# ---------------------------------------------------------------- match
func coup_denvoi() -> void: kine = a("kine") and essais == 0; remise()
func remise() -> void:
	vmax = 0
	for c in equipe: vmax = maxi(vmax, c.v)
	chaine = []; s = neuf(); main = joueurs()
func pose(i: int, k: int) -> Array:
	var c: Dictionary = main[i]; var x := examine(c, k); main.remove_at(i); chaine.append({"c": c, "k": k}); var ev := [{"t": "pose", "c": c, "k": k, "x": x}]
	if x.rouge > 0:
		var face := rng.randi_range(1, 6); var ok: bool = face > x.rouge; stats.des += 1; ev.append({"t": "de", "rouge": x.rouge, "face": face, "ok": ok})
		if ok: stats.des_ok += 1
		elif kine: kine = false; ev.append({"t": "kine"})
		else:
			var fort: int = x.bat[0]
			for q in x.bat: if chiffre(q) == x.fort: fort = q
			ev.append({"t": "perdu", "valeur": valeur(), "adv": fort}); _rate(ev); return ev
	s = applique(c, k, x); stats.battus += x.bat.size(); stats.combos += 1 if x.ud or x.suite else 0; ev.append({"t": "passe", "x": x, "points": s.points, "mult": multi(), "valeur": valeur(), "mvt": s.mvt})
	if c.t == "revenant": main.append(ombre(c)); ev.append({"t": "revient", "c": main[-1]})
	return ev
## se servir d'un objet, avant la première passe ; k = case visée. Le terrain change pour tout le match
func vise(id: String) -> Array:
	match Donnees.OBJETS[id].vise:
		"adv": return range(N).filter(func(k): return adv0[k] > 0)
		"case": return range(N).filter(func(k): return adv0[k] == 0 and sol[k] == VIDE)
	return []
func utilise(id: String, k := -1) -> bool:
	if not id in objets or (chaine.size() and id != "oeil"): return false
	if Donnees.OBJETS[id].vise and not k in vise(id): return false
	objets.erase(id)
	match id:
		"croche": adv0 = adv0.duplicate(); pat0 = pat0.duplicate(); typ0 = typ0.duplicate(); adv0[k] = 0; pat0[k] = 0; typ0[k] = 0; chef0 = -1 if chef0 == k else chef0
		"craie": sol[k] = ETOILE
		"planche": sol[k] = TREMPLIN
		"sifflet": actions += 1; essais_max += 1; return true
		"gants": cible = ceili(cible*.85); return true
		_: return true
	marche = _bouge(); remise(); _verifie(); return true
## l'objectif reste toujours possible sans dé
func _verifie() -> void:
	var f := cherche_tout(140); solution = f.s
	if f.v < cible: cible = maxi(1, f.v)
	lucarne = maxi(lucarne, cible+1)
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
func _pool(genre: String) -> Array:
	var l: Array = {"remp": Donnees.REMP, "talent": Donnees.TALENTS, "don": Donnees.CADEAUX, "objet": Donnees.OBJETS}[genre].keys(); var tard := mode == "course" or echelon >= 3
	return l.filter(func(id): return (ouverts.is_empty() or id in ouverts) and not id in banc and id != "trousse" and not (id == "plus2" and not tard) and not (id == "plus" and tard) and not (genre == "remp" and Donnees.REMP[id].rar == 3 and not tard) and not (id == "escalier" and _doublons() == 0) and not (id == "rattrapage" and equipe.size() < 4))
func _doublons() -> int:
	var l := equipe.map(func(c): return c.v); var n := 0
	for i in l.size(): if l.find(l[i]) < i: n += 1
	return n
func _option(genre: String, deja: Array) -> Dictionary:
	if genre == "joueur":
		var plein := equipe.size() >= Donnees.EQUIPE_MAX; var lo := 1; var hi := mini(8, 3+echelon)
		if mode == "course": lo = 3+division(); hi = mini(10, 6+division())
		elif plein: lo = mini(6, 2+echelon); hi = mini(10, 4+echelon)
		var tal := _pool("talent"); var val := rng.randi_range(lo, hi); return {"t": "joueur", "v": val, "n": _visage_libre(val, randi() % Donnees.VISAGES, equipe), "tal": tal[rng.randi() % tal.size()] if tal.size() and rng.randf() < (.45 if mode == "course" else (.3 if echelon >= 3 else 0.0)) else ""}
	var l := _pool(genre).filter(func(id): return not id in deja)
	if genre == "objet" and objets.size() >= OBJETS_MAX: l = []
	if genre == "don" and mode == "course" and vies < VIES and not "trousse" in deja and rng.randf() < .5: return {"t": "don", "id": "trousse"}
	var frais := l.filter(func(id): return not id in boude)
	if frais.size(): l = frais
	return {"t": genre, "id": l[rng.randi() % l.size()]} if l.size() else {}
func propose(premier: bool, luc: bool) -> Array:
	var n := 2+(1 if premier else 0)+(1 if luc else 0); var l := []; var deja := []; var genres := []; var place_ := equipe.size() < mini(Donnees.EQUIPE_MAX, 4+int(echelon*.7))
	if mode == "course":
		var x: String = route.get("prix", "mix")
		if route.get("chaud", false): n += 1
		genres = melange(["remp", "remp", "talent", "talent", "don", "objet", "joueur"]) if x == "mix" else [x, x, x, x, x]
	elif echelon == 0 and manche == 0: genres = ["joueur", "don", "joueur", "joueur"]
	else:
		genres = [("joueur" if place_ else ["remp", "talent"][rng.randi() % 2]), "don"]
		var suite_ := melange(["remp", "remp", "talent", "objet", "don" if equipe.size() >= 5 else "remp", "joueur" if not place_ and equipe.size() >= Donnees.EQUIPE_MAX else "talent"])
		if manche == 1 or rng.randf() < .5: genres[1] = suite_.pop_back()
		genres.append_array(suite_)
	genres.append_array(["talent", "don", "remp", "objet", "joueur", "don", "talent"])
	for g in genres:
		if l.size() >= n: break
		if g == "joueur" and not place_ and equipe.size() < Donnees.EQUIPE_MAX: continue
		var o := _option(g, deja)
		if o.is_empty() or l.any(func(q): return q.t == "joueur" and o.t == "joueur" and q.v == o.v): continue
		if o.has("id"): deja.append(o.id)
		l.append(o)
	choix = l; return l
## carte = la carte visée, ou ce qu'on remplace quand l'équipe ou le banc est plein
func prend(o: Dictionary, carte = null) -> void:
	var avant := equipe.map(func(c): return [c, c.v]); boude = choix.filter(func(q): return q.has("id") and not is_same(q, o)).map(func(q): return q.id)
	match o.t:
		"joueur": _entre({"v": o.v, "t": o.get("tal", ""), "n": o.get("n", 0)}, carte)
		"remp":
			if banc.size() >= BANC_MAX: banc[banc.find(carte)] = o.id
			else: banc.append(o.id)
		"objet": objets.append(o.id)
		"talent": carte.t = o.id
		"don":
			var t := equipe.duplicate(); t.sort_custom(func(x, y): return x.v < y.v)
			match o.id:
				"plus", "plus2": carte.v = mini(10, carte.v+(2 if o.id == "plus2" else 1))
				"photocopie": _entre({"v": carte.v, "t": carte.t, "n": carte.get("n", 0)+1}, t[0] if not is_same(t[0], carte) else t[1])
				"equipe": for i in mini(3, t.size()): t[i].v = mini(10, t[i].v+1)
				"rattrapage": t[0].v = t[-1].v
				"escalier": for i in range(1, t.size()): if t[i].v <= t[i-1].v: t[i].v = mini(10, t[i-1].v+1)
				"trousse": vies = mini(VIES, vies+1)
	_visages(avant); choix = []
func _entre(c: Dictionary, sort) -> void:
	if equipe.size() < Donnees.EQUIPE_MAX: equipe.append(c); return
	for i in equipe.size(): if is_same(equipe[i], sort): equipe[i] = c; return
func match_suivant() -> bool:       # vrai si on monte d'un échelon ou d'une division ; appeler preparer() ensuite
	if mode == "course":
		if finale(): vies = mini(VIES, vies+1)
		etape += 1; _lieu(); return etape % Donnees.PAR_DIVISION == 0
	if boss: boss_vus.append(boss)
	manche += 1; var monte := manche > 1
	if monte: manche = 0; echelon += 1
	return monte

# ---------------------------------------------------------------- la Course de défi : 30 matchs, trois vies, un classement
func commencer_course(deck: Array, remp: Array, graine := 0) -> void:
	if _touche.is_empty(): _tables()
	if graine: rng.seed = graine
	else: rng.randomize()
	mode = "course"; equipe = deck.duplicate(true); banc = remp.duplicate(); etape = 0; place = DERNIER; vies = VIES; _visages(); _lieu(); trace_routes()
func division() -> int: return mini(Donnees.DIVISIONS.size()-1, int(etape/float(Donnees.PAR_DIVISION)))
func finale() -> bool: return etape % Donnees.PAR_DIVISION == Donnees.PAR_DIVISION-1
func _lieu() -> void: echelon = Donnees.DIVISIONS[division()].lieu; manche = 1 if finale() else 0
## deux routes au choix : la calme et la chaude. La finale de division propose deux gardiens
func trace_routes() -> void:
	var d := division(); var p := melange(Donnees.PIMENTS.keys().filter(func(m): return Donnees.PIMENTS[m].div <= d and not Donnees.PIMENTS[m].has("lim"))); var durs := _durs(d); var prix := melange(["remp", "talent", "don", "objet", "joueur"].filter(func(g): return not (g == "objet" and objets.size() >= OBJETS_MAX)))
	var b := melange(["miroir", "pieuvre", "chat", "robot", "brume"] if d < 2 else Donnees.GARDIENS.keys()).filter(func(g): return not g in boss_vus); var c := melange(Donnees.CONSIGNES.keys()); routes = []
	if b.size() < 2: b = melange(Donnees.GARDIENS.keys()); boss_vus = []
	for i in 2:
		var chaud := i == 1 and not finale(); var nb := (0 if etape < 2 and not chaud else 1)+(1 if d >= 2 else 0)+(1 if d >= 4 else 0)+(1 if chaud and d >= 1 else 0); var m := []
		if durs.size() and (chaud or finale() or rng.randf() < .25): m.append(durs.pop_back())        # les matchs les plus durs réduisent l'effectif
		if durs.size() and chaud and etape >= 28: m.append(durs.pop_back())
		while m.size() < nb and p.size(): m.append(p.pop_back())
		var cons: String = c[i]; if "cinq" in m and cons == "tous": cons = "combos"
		routes.append({"mods": m, "chaud": chaud, "boss": b[i] if finale() else "", "consigne": cons if (chaud and etape >= 3) or (d >= 3 and not finale() and rng.randf() < .5) else "", "prix": "mix" if finale() else prix[i]})
## les effectifs réduits possibles pour cette division, avec cette équipe
func _durs(d: int) -> Array:
	var l := []
	for m in Donnees.PIMENTS:
		var q: Dictionary = Donnees.PIMENTS[m]
		if not q.has("lim") or q.div > d or etape < q.get("etape", 0): continue
		if (q.lim == "banc" and au_choix().size() > 2) or (q.lim == "cartes" and equipe.size() >= 6): l.append(m)
	return melange(l)
func prend_route(i: int) -> void:
	route = routes[i]
	if route.boss: boss_vus.append(route.boss)
## un match de course se termine ; renvoie les places gagnées ou perdues
func classe(gagne: bool, premier := false, luc := false) -> int:
	var av := place; place = clampi(place-(3+(1 if premier else 0)+(1 if luc else 0)) if gagne else place+3, 1, DERNIER)
	if not gagne: vies -= 1
	return av-place

# ---------------------------------------------------------------- défi du jour, leçons et sauvegarde
static func defi(jour: String, complet := true) -> Partie:
	var p := Partie.new(); p.mode = "defi"; p.rng.seed = hash("une-deux 4 "+jour); p.echelon = p.rng.randi_range(2, 5); var t := p.melange(Donnees.TALENTS.keys())
	for i in 5: p.equipe.append({"v": p.rng.randi_range(1, 7), "t": t[0] if i == 2 else "", "n": absi(hash(jour)+i) % Donnees.VISAGES})
	p._visages()
	p.banc = [p.melange(Donnees.REMP.keys().filter(func(id): return Partie.BITS.has(id) and id != "magicien" and id != "chat"))[0]]; p.gardien = Donnees.NOMS_GARDIENS[p.rng.randi() % 16]; 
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
	p.banc = d.get("banc", []).duplicate(); p.lim_c = d.get("lim_c", 0); p.lim_b = d.get("lim_b", 0); p.actifs = p.au_choix().slice(0, p.lim_b); p._visages()
	for k in d.get("adv", {}): p.adv0[k] = d.adv[k]
	for k in d.get("sol", {}): p.sol[k] = d.sol[k]
	for k in d.get("pat", {}): p.pat0[k] = d.pat[k]
	for k in d.get("typ", {}): p.typ0[k] = d.typ[k]
	p.consigne = d.get("consigne", "")
	p.chef0 = d.get("chef", -1); p.marche = p._bouge(); p.vmax = 99; p.cible = d.cible; p.lucarne = 9999; var f := p.cherche_tout(200, d.get("p", 1.0)); p.solution = f.s
	if p.cible == 0: p.cible = f.v          # les vraies énigmes demandent la meilleure solution
	return p
const GARDE := ["lim_c", "lim_b", "actifs", "mode", "doux", "echelon", "manche", "equipe", "banc", "boss_vus", "boss", "gardien", "choix", "stats", "sol", "adv0", "pat0", "chef0", "cible", "lucarne", "actions", "essais", "typ0", "consigne", "essais_max", "objets", "ouverts", "boude", "etape", "place", "vies", "routes", "route"]
func vers_dict() -> Dictionary:
	var d := {"graine": str(rng.seed), "etat": str(rng.state)}
	for k in GARDE: var x = get(k); d[k] = Array(x) if x is PackedInt32Array else (x.duplicate(true) if x is Array or x is Dictionary else x)
	return d
static func depuis(d: Dictionary) -> Partie:
	if _touche.is_empty(): _tables()
	var p := Partie.new(); d = _ent(d)
	for k in GARDE: if d.has(k): p.set(k, PackedInt32Array(d[k]) if k in ["sol", "adv0", "pat0", "typ0"] else (d[k].duplicate(true) if d[k] is Array or d[k] is Dictionary else d[k]))
	p.rng.seed = int(d.graine); p.rng.state = int(d.etat); p.marche = p._bouge(); p.vmax = 0; p.typ0.resize(N)
	for c in p.equipe: p.vmax = maxi(p.vmax, c.v)
	p._visages(); var f := p.cherche_tout(140); p.solution = f.s
	if p.sol.size() and f.v < p.cible and p.mode != "defi": p.cible = maxi(1, f.v)          # partie d'une ancienne version : l'objectif redevient possible
	return p
static func _ent(x):                # JSON rend des nombres à virgule : on revient aux entiers
	if x is float and x == floorf(x): return int(x)
	if x is Array: return x.map(func(y): return _ent(y))
	if x is Dictionary:
		var d := {}
		for k in x: d[k] = _ent(x[k])
		return d
	return x
