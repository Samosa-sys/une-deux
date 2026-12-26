extends SceneTree
## Fait jouer des robots : « humain » (prudent, achète au hasard) et « malin » (calcule l'espérance).
func _init():
	var a := OS.get_cmdline_user_args(); var n := int(a[1]) if a.size() > 1 else 200; var qui: String = a[0] if a.size() else "humain"
	var fin := []; var recs := []; var perdus := {}; var act := 0; var tacles := 0; var nm := 0
	for g in n:
		var p := Partie.new(); p.commencer(a[2] if a.size() > 2 else "quartier", 1000+g, int(a[3]) if a.size() > 3 else 3)
		while true:
			p.coup_denvoi(); nm += 1
			var gagne := jouer(p, qui, act); tacles += p.tacles_match
			if not gagne: perdus["%d-%d" % [p.echelon+1, p.manche+1]] = perdus.get("%d-%d" % [p.echelon+1, p.manche+1], 0)+1; break
			if p.echelon == 7 and p.manche == 2: p.echelon = 8; break
			p.match_suivant(); mercato(p, qui)
		fin.append(p.echelon); recs.append(p.stats.record)
	recs.sort(); var s := "%s  parties %d  " % [qui, n]
	for e in range(1, 9): s += "ech%d:%d%% " % [e, 100.0*fin.filter(func(x): return x >= e).size()/n]
	print(s, " record médian ", recs[n/2], " max ", recs[-1], "  matchs/partie %.1f  tacles/match %.2f" % [float(nm)/n, float(tacles)/nm])
	quit()
func jouer(p: Partie, qui: String, _a) -> bool:
	for tour in 400:
		var ch = choix(p, qui); var ev: Array
		if ch is String:
			ev = p.tirer()
		elif ch is Array: ev = p.changer(ch)
		else: ev = p.passe(ch)
		for e in ev:
			if e.t == "gagne": return true
			if e.t == "fini": return false
	return false
func choix(p: Partie, qui: String):
	var v := p.valeur()
	if p.chaine.size() and v >= p.pv: return "tir"
	var mi := -1; var best := -1.0
	for i in p.main.size():
		var c: Dictionary = p.main[i]; var a := p.apercu(c); var s: float
		if qui == "humain":
			# pose la plus petite carte qui monte ; sans calcul
			if p.chaine.is_empty(): s = 100-c.v
			else: s = {"unedeux": 60, "avant": 50, "retrait": 1}[a.g]-c.v*.8+(12 if c.p == "A" and p.chaine.size() >= 3 else 0)
		else:
			s = a.valeur*(1-a.risque)
			if p.chaine.size() < 3: s = (100-c.v*4 if a.g != "retrait" else 5) + (40 if a.g == "unedeux" else 0)
			s += a.e*2
		if s > best: best = s; mi = i
	if mi < 0: return "tir"
	if p.chaine.is_empty():
		var bas := p.main.filter(func(c): return c.v <= 4).size()
		if p.changements > 0 and bas == 0 and p.rng.randf() < .7:
			var l := []; for i in p.main.size(): if p.main[i].v >= 8 and l.size() < 3: l.append(i)
			if l.size(): return l
		return mi
	var a := p.apercu(p.main[mi])
	if qui == "humain":
		var attaq: bool = p.chaine[-1].p == "A"
		if a.g == "retrait" : return "tir"
		if attaq and p.chaine.size() >= 4 and a.risque > .1: return "tir"
		if p.chaine.size() >= 6 and a.risque > .15: return "tir"
		return mi
	# malin : regarde aussi la carte d'après
	var suite := 0.0
	for i in p.main.size():
		var b := p.apercu(p.main[i]); var esp: float = b.valeur*(1-b.risque)
		var g2 := 0.0
		for j in p.main.size():
			if j == i or p.main[j].v < p.main[i].v: continue
			var gg: float = (p.points+b.p+p.main[j].v)*(p.elan+b.e+1)*(2.0 if p.main[j].p == "A" else 1.0)
			g2 = maxf(g2, gg*(1-b.risque)*(1-b.risque*1.08))
		var t := maxf(esp, g2)
		if t > suite: suite = t; mi = i
	return mi if suite > v*1.02 else "tir"
func mercato(p: Partie, qui: String) -> void:
	for tour in 6:
		var l := []
		for k in p.boutique.remp.size():
			if p.boutique.remp[k] != "" and Donnees.REMP[p.boutique.remp[k]].prix <= p.pieces: l.append(k)
		if p.banc.size() < 5 and l.size():
			if qui == "malin": l.sort_custom(func(a, b): return Donnees.REMP[p.boutique.remp[a]].rar > Donnees.REMP[p.boutique.remp[b]].rar)
			p.acheter(l[0] if qui == "malin" else l[p.rng.randi() % l.size()]); continue
		var k := 0 if p.boutique.pochettes[0] != "" else 1
		if p.pieces >= 4 and p.boutique.pochettes[k] != "":
			var t: String = p.boutique.pochettes[k]; var o := p.ouvrir(k)
			if t == "joueurs": p.equipe.append(o[p.rng.randi() % 3])
			else:
				var id: String = o[p.rng.randi() % 3]; var cs := p.melange(p.equipe.duplicate())
				if id == "adieu": cs.sort_custom(func(a, b): return a.v < b.v)
				p.entrainer(id, cs.slice(0, Donnees.ENTRAINEMENTS[id].n))
			continue
		break
