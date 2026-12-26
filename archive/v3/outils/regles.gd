extends SceneTree
## Vérifie les règles, les leçons et les énigmes : godot --headless -s outils/regles.gd
var ok := 0; var ko := 0
func v(nom: String, a, b) -> void:
	if a == b: ok += 1
	else: ko += 1; print("ÉCHEC ", nom, " : obtenu ", a, ", attendu ", b)
## une partie sur un terrain imposé
func p_(equipe: Array, d := {}, banc := [], boss := "") -> Partie:
	var x := {"equipe": equipe, "cible": 1}; x.merge(d); var p := Partie.lecon(x); p.mode = "ascension"; p.banc = banc; p.boss = boss; p.vmax = 0; p.coup_denvoi(); return p
func joue(p: Partie, coups: Array, de := "") -> Partie:
	for c in coups:
		var i := 0
		while i < p.main.size() and p.main[i].v != c[0]: i += 1
		var x := p.examine(p.main[i], c[1])
		if x.rouge > 0 and de:
			for z in 500:
				p.rng.seed = z; var e := p.rng.state; var f := p.rng.randi_range(1, 6)
				if (f > x.rouge) == (de == "bon"): p.rng.state = e; break
		p.pose(i, c[1])
	return p
func e(p: Partie) -> Array: return [p.s.points, p.multi(), p.valeur()]
## toutes les suites de coups sans dé (petites équipes seulement)
func tout(p: Partie, s: Dictionary, m: Array) -> int:
	var b := p.valeur(s) if p.cadre(s) else 0
	for c in m: for k in p.cases(c, s):
		var x := p.examine(c, k, s)
		if x.rouge == 0: var m2 := m.duplicate(); m2.erase(c); b = maxi(b, tout(p, p.applique(c, k, x, s), m2))
	return b
func _init() -> void:
	v("base", e(joue(p_([3, 5, 9]), [[3, 1], [5, 4], [9, 7]])), [17, 3, 51]); v("suite", e(joue(p_([1, 2, 3]), [[1, 1], [2, 4], [3, 7]])), [6, 5, 30]); v("suite à l'envers", e(joue(p_([1, 2, 3]), [[3, 1], [2, 4], [1, 7]])), [6, 3, 18]); v("une-deux", e(joue(p_([3, 3], {"adv": {4: 9}}), [[3, 0], [3, 3]])), [15, 3, 45])
	v("duel", e(joue(p_([1, 5], {"adv": {4: 4}}), [[1, 0], [5, 3]])), [10, 2, 20]); var r := joue(p_([2, 4], {"adv": {4: 6}}), [[2, 0], [4, 3]], "rate"); v("dé raté : essai perdu, terrain et cartes reviennent", [r.actions, r.essais, r.main.size(), r.s.adv[4]], [2, 1, 2, 6]); v("dé réussi", joue(p_([2, 4], {"adv": {4: 6}}), [[2, 0], [4, 3]], "bon").valeur(), 24)
	v("étoile", joue(p_([2, 5], {"sol": {4: 1}}), [[2, 1], [5, 4]]).s.points, 12); v("flaque", 4 in p_([2, 5], {"sol": {4: 2}}).cases({"v": 2, "t": ""}, {"adv": PackedInt32Array([0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]), "pris": 2, "k": 1}), false); var t := joue(p_([2, 5], {"sol": {1: 3}}), [[2, 1]]); v("tremplin", 7 in t.cases(t.main[0]), true); t = joue(p_([2, 5]), [[2, 1]]); v("sans tremplin", 7 in t.cases(t.main[0]), false)
	var a := p_([1, 1, 1, 9], {"adv": {6: 4}, "pat": {6: 1}}); v("flèche", a.ira(6), 7); joue(a, [[1, 1]]); v("patrouille avance", [a.s.adv[6], a.s.adv[7]], [0, 4]); joue(a, [[1, 0]]); v("patrouille encore", a.s.adv[8], 4); joue(a, [[1, 3]]); v("demi-tour", a.s.adv[7], 4); a = p_([1, 1, 9], {"adv": {6: 4}, "pat": {6: 1}, "sol": {7: 2}}); joue(a, [[1, 1]]); v("patrouille coincée", a.s.adv[6], 4)
	var c := p_([2, 3, 6], {"adv": {4: 3, 10: 4}, "chef": 4}); v("chef", [c.chiffre(4), c.chiffre(10)], [3, 6]); joue(c, [[2, 0], [3, 3]]); v("chef battu", c.chiffre(10), 4)
	var tal := func(x: String, adv := {}) -> Partie: return p_([2, [4, x]], {"adv": adv})
	v("costaud", joue(tal.call("costaud", {4: 7}), [[2, 0], [4, 3]]).s.points, 13); v("vedette", joue(tal.call("etoile"), [[2, 0], [4, 3]]).s.points, 10); var q := joue(tal.call("ailes"), [[2, 0]]); v("ailes", 6 in q.cases(q.main[0]), true); v("caméléon", e(joue(tal.call("cameleon", {4: 9}), [[2, 0], [4, 3]])), [13, 3, 39])
	v("supporter", joue(p_([3], {}, ["supporter"]), [[3, 1]]).multi(), 2); v("boulanger", joue(p_([3], {}, ["boulanger"]), [[3, 1]]).valeur(), 7); v("capitaine", joue(p_([1, 5], {"adv": {4: 4}}, ["capitaine"]), [[1, 0], [5, 3]]).s.points, 13); v("mamie", joue(p_([1], {"adv": {4: 9}}, ["mamie"]), [[1, 1]]).s.points, 10); v("jumelles", joue(p_([3, 3], {}, ["jumelles"]), [[3, 1], [3, 4]]).multi(), 4); v("alpiniste", joue(p_([3, 4], {}, ["alpiniste"]), [[3, 1], [4, 4]]).multi(), 4)
	v("kiné", (func(): var z := joue(p_([4], {"adv": {4: 9}}, ["kine"]), [[4, 1]], "rate"); return [z.chaine.size(), z.actions]).call(), [1, 3]); v("magicien", joue(p_([4], {"adv": {4: 6}}, ["magicien"]), [[4, 1]], "bon").multi(), 3); v("chat noir", (func(): var z := p_([4], {"adv": {4: 6}}, ["chat"]); return z.examine(z.main[0], 1).rouge).call(), 1); v("géant", joue(p_([2, 5], {}, ["geant"]), [[5, 1], [2, 4]]).s.points, 12); v("légende", joue(p_([1, 1, 1, 1, 1], {}, ["legende"]), [[1, 1], [1, 4], [1, 7], [1, 10], [1, 13]]).valeur(), 90)
	v("mur", joue(p_([2, 5], {}, [], "mur"), [[2, 1], [5, 4]]).s.points, 5); v("sorcière", joue(p_([3, 3], {}, [], "miroir"), [[3, 1], [3, 4]]).multi(), 2); v("chat gardien", p_([2, 5, 1], {}, [], "chat").main.size(), 2); v("sumo", [joue(p_([2, 5], {}, [], "sumo"), [[2, 1], [5, 4]]).peut_tirer()], [false]); v("yéti", p_([2], {}, [], "glacon").gele(9), true)
	for i in Donnees.LECONS.size():
		var d: Dictionary = Donnees.LECONS[i]; var l := Partie.lecon(d); l.coup_denvoi(); var g := RandomNumberGenerator.new(); g.seed = 1; var f := 0
		for z in 40: if l.presse(.5, g) >= l.cible: f += 1
		if i != 4: v("leçon %d : objectif = meilleur tir" % (i+1), l.cible, tout(l, l.neuf(), l.joueurs()))
		if i >= 5: v("leçon %d demande de réfléchir (pressé %d/40)" % [i+1, f], f <= 10, true)
	v("leçon tremplin : il est indispensable", (func(): var d: Dictionary = Donnees.LECONS[7].duplicate(true); d.sol.erase(1); var l := Partie.lecon(d); return tout(l, l.neuf(), l.joueurs()) < Partie.lecon(Donnees.LECONS[7]).cible).call(), true)
	var pire := 1.0; var bon := true
	for i in 10:
		var z := Partie.new(); z.rng.seed = i+1; z.echelon = i % 8; z.manche = int(i/8.0); z.equipe = [1, 2, 4, 5].map(func(n): return {"v": n+int(i/3.0), "t": ""}); z.preparer(); var m := z.valeur_de(z.solution)
		if m < z.cible or z.cible < 1: bon = false; print("énigme ", i, " cible ", z.cible, " solution ", m)
		if i < 4: pire = minf(pire, m/float(tout(z, z.neuf(), z.joueurs())))
		var y := Partie.depuis(JSON.parse_string(JSON.stringify(z.vers_dict()))); if y.valeur_de(y.solution) < y.cible or y.cible != z.cible: bon = false; print("sauvegarde ", i)
		z.coup_denvoi()
		for u in z.solution: z.pose(z.main.find(u[0]), u[1])
		if not z.peut_tirer() or z.actions != z.nb_essais(): bon = false; print("solution injouable ", i)
	v("chaque énigme a une solution sans dé, même après sauvegarde", bon, true); print("le chercheur trouve au moins ", int(pire*100), " % du vrai maximum")
	v("défi identique", Partie.defi("2026-12-26").adv0, Partie.defi("2026-12-26").adv0); print("%d contrôles bons, %d échecs" % [ok, ko]); quit()
