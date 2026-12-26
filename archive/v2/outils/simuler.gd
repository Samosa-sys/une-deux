extends SceneTree
## Mesure la difficulté : godot --headless -s outils/simuler.gd -- debutant|humain|malin parties [graine] [secondes]
##   debutant : joue droit devant sans prévoir ; humain : prévoit un peu et se trompe ; malin : prévoit toute la main
var r := RandomNumberGenerator.new()
func utilite(p: Partie, v: int) -> float: return minf(v, p.pv)+(p.pv*.35 if v >= p.pv else 0.0)+v*.02
## cherche la meilleure suite de coups par faisceau ; renvoie [carte, case] ou [] pour tirer
func decide(p: Partie, larg: int, prof: int, bruit: float, audace: float) -> Array:
	var best := utilite(p, p.valeur()) if p.chaine.size() else -1.0; var coup := []
	var f := [{"e": p.s, "m": p.main, "p": 1.0, "c": []}]
	for d in prof:
		var g := []
		for q in f:
			var vus := {}
			for i in q.m.size():
				var v: int = q.m[i].v
				if vus.has(v): continue
				vus[v] = 1; var m2: Array = q.m.duplicate(); m2.remove_at(i)
				for k in p.cases(q.e):
					var x := p.examine(v, k, q.e); var pr: float = q.p*(1.0-x.rouge/6.0*audace); var e2 := p.applique(v, k, x, q.e); var u := utilite(p, p.valeur(e2))*pr*(1.0+r.randfn(0, bruit)); var c: Array = q.c if q.c.size() else [i, k]
					if u > best: best = u; coup = c
					g.append({"e": e2, "m": m2, "p": pr, "c": c, "u": u*(1+.12*Partie.zone(k))})
		g.sort_custom(func(y, z): return y.u > z.u); f = g.slice(0, larg)
		if f.is_empty(): break
	return coup
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var qui: String = a[0]; var n := int(a[1]); r.seed = int(a[2]) if a.size() > 2 else 1; var fin := Time.get_ticks_msec()+1000*(int(a[3]) if a.size() > 3 else 40); var P: Array = {"debutant": [3, 1, .35, .7], "humain": [6, 3, .18, 1.0], "malin": [30, 5, 0.0, 1.0]}[qui]
	var gagnes := {}; var joues := {}; var res := []; var tirs := []; var des := 0; var perdus := 0; var acts := 0; var actr := 0; var vic := 0; var ud := 0; var fait := 0
	for t in n:
		if Time.get_ticks_msec() > fin: break
		var p := Partie.new(); p.commencer(r.randi()); fait += 1
		while p.echelon < 8:
			var id := p.echelon*2+p.manche; joues[id] = joues.get(id, 0)+1; p.coup_denvoi(); var but := false; var stop := false
			while not stop:
				var c := [] if p.bloque() else decide(p, P[0], P[1], P[2], P[3])
				if c.is_empty() and p.chaine.is_empty(): c = [0, p.cases()[0]]
				var ev := p.tirer() if c.is_empty() else p.pose(c[0], c[1])
				for e in ev:
					if e.t == "tir": tirs.append([id, e.valeur]); acts += 1
					if e.t == "perdu": acts += 1
					if e.t == "gagne": but = true; stop = true
					if e.t == "fini": stop = true
			if not but: break
			gagnes[id] = gagnes.get(id, 0)+1; vic += 1; actr += p.actions; choisir(p, qui); p.match_suivant()
		des += p.stats.des; perdus += p.stats.perdus; ud += p.stats.unedeux
	var l := ""
	for i in 16: if joues.has(i): var v := tirs.filter(func(x): return x[0] == i).map(func(x): return x[1]); v.sort(); l += "%d.%d %d%%/%d tir%d  " % [i/2+1, i%2+1, 100*gagnes.get(i, 0)/joues[i], joues[i], v[v.size()/2] if v.size() else 0]
	print("BRUT ", JSON.stringify({"qui": qui, "n": fait, "j": joues, "g": gagnes})); print(qui, " ", fait, " parties : ", l, "| dés/action ", snappedf(des/float(acts), .01), " perdus/action ", snappedf(perdus/float(acts), .01), " une-deux/action ", snappedf(ud/float(acts), .01), " tirs gardés/victoire ", snappedf(actr/float(maxi(1, vic)), .01)); quit()
func choisir(p: Partie, qui: String) -> void:
	var l := p.propose(); var o: Dictionary = l[r.randi() % l.size()]
	if qui != "debutant": for x in l: if x.t == "remp" and r.randf() < .8: o = x
	var c = null
	if o.t == "don":
		var tri := p.equipe.duplicate(); tri.sort_custom(func(x, y): return x.v < y.v); c = tri[0] if o.id != "jumeau" else tri[-1]
	p.prend(o, c)
