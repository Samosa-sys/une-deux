extends SceneTree
## Mesure la difficulté : godot --headless -s outils/simuler.gd -- presse|humain|malin parties [graine] [secondes] [force] [course] [base]
##   presse : la carte qui rapporte tout de suite ; humain : prévoit, mais se trompe ; malin : prévoit presque tout
##   force : on avance même après un échec ; course : la Course de défi ; base : seulement les bonus du tout début
var r := RandomNumberGenerator.new()
func essaie(p: Partie, qui: String) -> void:          # un essai complet, avec les erreurs du joueur
	if p.lim_b and qui != "presse":      # choisit son banc à l'estime
		var top := -1.0
		for b in p._bancs():
			var av := p.actifs; p.actifs = b; var u: float = p.cherche(3 if qui == "humain" else 12).v*(1+r.randfn(0, .2 if qui == "humain" else .04))
			if u > top: top = u
			else: p.actifs = av
		p.remise()
	while p.chaine.size() < 12:
		if p.peut_tirer() and (p.valeur() >= p.lucarne or r.randf() < .8): p.tirer(); return
		var l := []
		for i in p.main.size(): for k in p.cases(p.main[i]):
			var x := p.apercu(p.main[i], k); var c: Dictionary = p.main[i]; var u: float
			if qui == "presse": u = x.valeur*(1-x.rouge/6.0)*(1+r.randf()*.5)
			else:                # regarde la suite avec un faisceau étroit
				var e := p.applique(c, k, p.examine(c, k)); var m := p.reste(p.main, i); u = maxf(x.valeur if x.cadre else 0, p.cherche(2 if qui == "humain" else 10, .6, e, m).v if m.size() else 0)*(1-x.rouge/6.0)*(1+r.randfn(0, .16 if qui == "humain" else .03))
			l.append([u, i, k])
		if l.is_empty(): p.recommence(); return
		l.sort_custom(func(y, z): return y[0] > z[0]); var n := p.actions; p.pose(l[0][1], l[0][2])
		if p.actions < n: return
## un deck de départ pour la course : six cartes dans le budget
func deck(b: int) -> Array:
	var l := [1, 2, 2, 3, 3, 4]; var reste := b-15
	while reste > 0: var i := r.randi() % 6; l[i] += 1; reste -= 1
	return l.map(func(v): return {"v": v, "t": ""})
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var qui: String = a[0]; r.seed = int(a[2]) if a.size() > 2 else 1; var fin := Time.get_ticks_msec()+1000*(int(a[3]) if a.size() > 3 else 40); var g := {}; var j := {}; var best := {}; var cib := {}; var luc := {}; var fait := 0; var tg := 0; var prem := {}; var force := "force" in a; var fe := 8+(4 if "haut" in a else 0); var course := "course" in a; var pl := []; var tt := 0; var ng := 0; var pris := {}
	for t in int(a[1]):
		if Time.get_ticks_msec() > fin: break
		var p := Partie.new(); p.ouverts = Donnees.BASE.duplicate() if "base" in a else []; fait += 1
		if course: p.commencer_course(deck(20), ["supporter"], r.randi()); p.prend_route(r.randi() % 2); p.preparer()
		else: p.commencer(r.randi())
		while (p.etape < 30 if course else p.echelon < fe) and Time.get_ticks_msec() < fin:
			var id := p.etape if course else p.echelon*2+p.manche; p.coup_denvoi(); var b := p.stats.buts as int; j[id] = j.get(id, 0)+1; best[id] = best.get(id, [])+[p.valeur_de(p.solution)]; cib[id] = cib.get(id, [])+[p.cible]
			while p.actions > 0 and p.stats.buts == b: essaie(p, qui)
			var ok: bool = p.stats.buts > b; var lu: bool = ok and p.stats.record >= p.lucarne; var pr := p.essais == 0; p.stats.record = 0
			if ok: g[id] = g.get(id, 0)+1; luc[id] = luc.get(id, 0)+(1 if lu else 0); prem[id] = prem.get(id, 0)+(1 if pr else 0)
			if course: p.classe(ok, pr and ok, lu); if p.vies <= 0 and not force: break
			if not ok and not force and not course: break
			if ok or force: choisir(p, qui, pr and ok, lu); p.match_suivant()
			if course: p.trace_routes(); p.prend_route(r.randi() % 2)
			var t0 := Time.get_ticks_msec(); p.preparer(); var dt := Time.get_ticks_msec()-t0; tg = maxi(tg, dt); tt += dt; ng += 1
		if course: pl.append([p.etape, p.place])
	print("BRUT ", JSON.stringify({"qui": qui, "n": fait, "j": j, "g": g, "b": best, "c": cib, "l": luc, "p": prem, "tg": tg, "tt": tt, "ng": ng, "pl": pl})); quit()
func choisir(p: Partie, qui: String, pr: bool, lu: bool) -> void:
	var l := p.propose(pr, lu); var o: Dictionary = l[r.randi() % l.size()]
	if qui != "presse": for x in l: if (x.t == "joueur" and (p.equipe.size() < 6 or x.v > petite(p).v+1)) or (x.t == "remp" and p.banc.size() < 4 and r.randf() < .5): o = x; break
	var c = null
	if o.t == "joueur": c = petite(p)
	elif o.t == "remp": c = p.banc[r.randi() % p.banc.size()] if p.banc.size() else null
	elif o.t != "objet": c = p.equipe[r.randi() % p.equipe.size()]
	p.prend(o, c)
	while p.objets.size(): p.objets.pop_back()        # les robots n'utilisent pas les objets
func petite(p: Partie) -> Dictionary: return p.equipe.reduce(func(m, c): return c if c.v < m.v else m)
