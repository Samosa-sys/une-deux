extends SceneTree
## Mesure la difficulté : godot --headless -s outils/simuler.gd -- presse|humain|malin parties [graine] [secondes]
##   presse : la carte qui rapporte tout de suite ; humain : prévoit, mais se trompe ; malin : prévoit presque tout
var r := RandomNumberGenerator.new()
func essaie(p: Partie, qui: String) -> void:          # un essai complet, avec les erreurs du joueur
	while p.chaine.size() < 9:
		if p.peut_tirer() and (p.valeur() >= p.lucarne or r.randf() < .8): p.tirer(); return
		var l := []
		for i in p.main.size(): for k in p.cases(p.main[i]):
			var x := p.apercu(p.main[i], k); var c: Dictionary = p.main[i]; var u: float
			if qui == "presse": u = x.valeur*(1-x.rouge/6.0)*(1+r.randf()*.5)
			else:                # regarde la suite avec un faisceau étroit
				var e := p.applique(c, k, p.examine(c, k)); var m := p.main.duplicate(); m.remove_at(i); u = maxf(x.valeur if x.cadre else 0, p.cherche(2 if qui == "humain" else 10, .6, e, m).v if m.size() else 0)*(1-x.rouge/6.0)*(1+r.randfn(0, .16 if qui == "humain" else .03))
			l.append([u, i, k])
		if l.is_empty(): p.recommence(); return
		l.sort_custom(func(y, z): return y[0] > z[0]); var n := p.actions; p.pose(l[0][1], l[0][2])
		if p.actions < n: return
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var qui: String = a[0]; r.seed = int(a[2]) if a.size() > 2 else 1; var fin := Time.get_ticks_msec()+1000*(int(a[3]) if a.size() > 3 else 40); var g := {}; var j := {}; var best := {}; var cib := {}; var luc := {}; var fait := 0; var tg := 0; var prem := {}; var force: bool = a.size() > 4
	for t in int(a[1]):
		if Time.get_ticks_msec() > fin: break
		var p := Partie.new(); p.commencer(r.randi()); fait += 1
		while p.echelon < 8 and Time.get_ticks_msec() < fin:
			var id := p.echelon*2+p.manche; p.coup_denvoi(); var b := p.stats.buts as int; j[id] = j.get(id, 0)+1; best[id] = best.get(id, [])+[p.valeur_de(p.solution)]; cib[id] = cib.get(id, [])+[p.cible]
			while p.actions > 0 and p.stats.buts == b: essaie(p, qui)
			if p.stats.buts == b and not force: break
			var lu: bool = p.stats.record >= p.lucarne; var pr := p.essais == 0; p.stats.record = 0; if p.stats.buts > b: g[id] = g.get(id, 0)+1; luc[id] = luc.get(id, 0)+(1 if lu else 0); prem[id] = prem.get(id, 0)+(1 if pr else 0)
			choisir(p, qui, pr, lu); p.match_suivant(); var t0 := Time.get_ticks_msec(); p.preparer(); tg = maxi(tg, Time.get_ticks_msec()-t0)
	print("BRUT ", JSON.stringify({"qui": qui, "n": fait, "j": j, "g": g, "b": best, "c": cib, "l": luc, "p": prem, "tg": tg})); quit()
func choisir(p: Partie, qui: String, pr: bool, lu: bool) -> void:
	var l := p.propose(pr, lu); var o: Dictionary = l[r.randi() % l.size()]
	if qui != "presse": for x in l: if x.t == "joueur" or (x.t == "remp" and r.randf() < .5): o = x; break
	p.prend(o, p.equipe[r.randi() % p.equipe.size()] if o.t in ["talent", "don"] else null)
