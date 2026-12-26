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
func tout(p: Partie, s: Partie.Etat, m: Array) -> int:
	var b := p.valeur(s) if p.cadre(s) else 0
	for i in m.size(): var c: Dictionary = m[i]; for k in p.cases(c, s):
		var x := p.examine(c, k, s)
		if x.rouge == 0: b = maxi(b, tout(p, p.applique(c, k, x, s), p.reste(m, i)))
	return b
func _init() -> void:
	nouveau()
	v("base", e(joue(p_([3, 5, 9]), [[3, 1], [5, 4], [9, 7]])), [17, 3, 51]); v("suite", e(joue(p_([1, 2, 3]), [[1, 1], [2, 4], [3, 7]])), [6, 5, 30]); v("suite à l'envers", e(joue(p_([1, 2, 3]), [[3, 1], [2, 4], [1, 7]])), [6, 3, 18]); v("une-deux", e(joue(p_([3, 3], {"adv": {4: 9}}), [[3, 0], [3, 3]])), [15, 3, 45])
	v("duel", e(joue(p_([1, 5], {"adv": {4: 4}}), [[1, 0], [5, 3]])), [10, 2, 20]); var r := joue(p_([2, 4], {"adv": {4: 6}}), [[2, 0], [4, 3]], "rate"); v("dé raté : essai perdu, terrain et cartes reviennent", [r.actions, r.essais, r.main.size(), r.s.adv[4]], [2, 1, 2, 6]); v("dé réussi", joue(p_([2, 4], {"adv": {4: 6}}), [[2, 0], [4, 3]], "bon").valeur(), 24)
	v("étoile", joue(p_([2, 5], {"sol": {4: 1}}), [[2, 1], [5, 4]]).s.points, 12); var fl := joue(p_([2, 5], {"sol": {4: 2}}), [[2, 1]]); v("flaque", 4 in fl.cases(fl.main[0]), false); fl.bm = Partie.B_FANTOME; v("fantôme sur la flaque", 4 in fl.cases(fl.main[0]), true); var t := joue(p_([2, 5], {"sol": {1: 3}}), [[2, 1]]); v("tremplin", 7 in t.cases(t.main[0]), true); t = joue(p_([2, 5]), [[2, 1]]); v("sans tremplin", 7 in t.cases(t.main[0]), false)
	var a := p_([1, 1, 1, 9], {"adv": {6: 4}, "pat": {6: 1}}); v("flèche", a.ira(6), 7); joue(a, [[1, 1]]); v("patrouille avance", [a.s.adv[6], a.s.adv[7]], [0, 4]); joue(a, [[1, 0]]); v("patrouille encore", a.s.adv[8], 4); joue(a, [[1, 3]]); v("demi-tour", a.s.adv[7], 4); a = p_([1, 1, 9], {"adv": {6: 4}, "pat": {6: 1}, "sol": {7: 2}}); joue(a, [[1, 1]]); v("patrouille coincée", a.s.adv[6], 4)
	var c := p_([2, 3, 6], {"adv": {4: 3, 10: 4}, "chef": 4}); v("chef", [c.chiffre(4), c.chiffre(10)], [3, 6]); joue(c, [[2, 0], [3, 3]]); v("chef battu", c.chiffre(10), 4)
	var tal := func(x: String, adv := {}) -> Partie: return p_([2, [4, x]], {"adv": adv})
	v("costaud", joue(tal.call("costaud", {4: 7}), [[2, 0], [4, 3]]).s.points, 13); v("vedette", joue(tal.call("etoile"), [[2, 0], [4, 3]]).s.points, 10); var q := joue(tal.call("ailes"), [[2, 0]]); v("ailes", 6 in q.cases(q.main[0]), true); v("caméléon", e(joue(tal.call("cameleon", {4: 9}), [[2, 0], [4, 3]])), [13, 3, 39])
	v("supporter", joue(p_([3], {}, ["supporter"]), [[3, 1]]).multi(), 2); v("boulanger", joue(p_([3], {}, ["boulanger"]), [[3, 1]]).valeur(), 7); v("capitaine", joue(p_([1, 5], {"adv": {4: 4}}, ["capitaine"]), [[1, 0], [5, 3]]).s.points, 13); v("mamie", joue(p_([1], {"adv": {4: 9}}, ["mamie"]), [[1, 1]]).s.points, 10); v("jumelles", joue(p_([3, 3], {}, ["jumelles"]), [[3, 1], [3, 4]]).multi(), 4); v("alpiniste", joue(p_([3, 4], {}, ["alpiniste"]), [[3, 1], [4, 4]]).multi(), 4)
	v("kiné", (func(): var z := joue(p_([4], {"adv": {4: 9}}, ["kine"]), [[4, 1]], "rate"); return [z.chaine.size(), z.actions]).call(), [1, 3]); v("magicien", joue(p_([4], {"adv": {4: 6}}, ["magicien"]), [[4, 1]], "bon").multi(), 3); v("chat noir", (func(): var z := p_([4], {"adv": {4: 6}}, ["chat"]); return z.examine(z.main[0], 1).rouge).call(), 1); v("géant", joue(p_([2, 5], {}, ["geant"]), [[5, 1], [2, 4]]).s.points, 12); v("légende", joue(p_([1, 1, 1, 1, 1], {}, ["legende"]), [[1, 1], [1, 4], [1, 7], [1, 10], [1, 13]]).valeur(), 60)
	v("mur", joue(p_([2, 5], {}, [], "mur"), [[2, 1], [5, 4]]).s.points, 5); v("sorcière", joue(p_([3, 3], {}, [], "miroir"), [[3, 1], [3, 4]]).multi(), 2); v("chat gardien", p_([2, 5, 1], {}, [], "chat").main.size(), 2); v("sumo", [joue(p_([2, 5], {}, [], "sumo"), [[2, 1], [5, 4]]).peut_tirer()], [false]); v("yéti", p_([2], {}, [], "glacon").gele(9), true)
	# --- version 4 : un une-deux par chiffre, contres, bonus, consignes, objets
	var u := joue(p_([3, 3, 3], {"adv": {4: 9, 7: 9}}), [[3, 0], [3, 3]]); var ux := u.examine(u.main[0], 6); v("deuxième une-deux du même chiffre refusé", [ux.ud, ux.use, ux.rouge, ux.mult], [false, true, 5, 0]); u = joue(p_([3, 3, 3], {}, ["arbitre"]), [[3, 0], [3, 3]]); v("arbitre", u.examine(u.main[0], 6).ud, true); joue(u, [[3, 6]]); v("arbitre : deux, pas trois", u.s.bonus, 2)
	u = joue(p_([3, 3, 4, 4]), [[3, 0], [3, 3], [4, 6], [4, 9]]); v("un une-deux par chiffre, une suite au milieu", [u.s.bonus, u.s.combos], [3, 3])
	var g := p_([3, 3, 5], {"adv": {4: 5}, "typ": {4: 1}}); joue(g, [[3, 0]]); var gx := g.examine(g.main[0], 3); v("vigile contre une-deux", [gx.ud, gx.rouge], [true, 2]); v("vigile battu par son chiffre", g.examine(g.main[1], 3).rouge, 0)
	var ja := p_([2, 3, 9], {"adv": {10: 4}, "typ": {10: 2}}); joue(ja, [[2, 0], [3, 3]]); v("jaloux", ja.chiffre(10), 5); var co := p_([2, 5, 6], {"adv": {4: 8, 10: 1}, "typ": {4: 3, 10: 3}}); v("copieur au départ", co.chiffre(4), 8); joue(co, [[2, 2]]); v("copieur ensuite", [co.chiffre(4), co.chiffre(10)], [3, 3]); joue(co, [[5, 5]]); v("copieur suit", co.chiffre(10), 6)
	var sa := p_([2, 3, 4], {"adv": {11: 1}, "typ": {11: 4}}); joue(sa, [[2, 0], [3, 3]]); v("saboteur", sa.s.bonus, 0); sa = p_([2, 3, 4], {"adv": {4: 2}, "typ": {4: 4}}); joue(sa, [[2, 1], [3, 3], [4, 6]]); v("saboteur battu : les suites reviennent", sa.s.bonus, 2)
	v("chef sans effet sur le copieur", (func(): var z := p_([2], {"adv": {4: 3, 10: 4}, "typ": {10: 3}, "chef": 4}); return z.chiffre(10)).call(), 4); var pt := p_([1, 9], {"adv": {6: 4}, "pat": {6: 1}, "typ": {6: 1}}); joue(pt, [[1, 1]]); v("un vigile en patrouille reste un vigile", [pt.s.typ[6], pt.s.typ[7]], [0, 1])
	var tu := joue(p_([2, 5], {"sol": {4: 4, 13: 4}}), [[2, 1]]); joue(tu, [[5, 4]]); tu = joue(p_([2, 5, 6], {"sol": {4: 4, 13: 4}}), [[2, 1], [5, 4]]); v("tunnel", 13 in tu.cases(tu.main[0]), true); var ba := joue(p_([4, 4, 5], {"sol": {4: 5}}), [[4, 1]]); v("case basse", [4 in ba.cases(ba.main[0]), 4 in ba.cases(ba.main[1])], [true, false])
	var banc := func(id: String, eq: Array, coups: Array, d := {}) -> Array: var z := joue(p_(eq, d, [id]), coups); return [z.s.points, z.multi(), z.valeur()]
	v("prof", banc.call("prof", [3], [[3, 1]]), [6, 1, 6]); v("coiffeur", banc.call("coiffeur", [4], [[4, 1]]), [7, 1, 7]); v("dix", banc.call("dix", [4], [[4, 1]], {"adv": {4: 4}}), [8, 2, 16]); v("fusée", banc.call("fusee", [3, 5], [[3, 1], [5, 4]]), [10, 2, 20]); v("métronome", banc.call("metronome", [1, 3, 5], [[1, 1], [3, 4], [5, 7]]), [14, 3, 42]); v("tireur", banc.call("tireur", [3], [[3, 1]]), [3, 3, 9]); v("volant", banc.call("volant", [3], [[3, 1]]), [3, 3, 9]); v("poète", banc.call("poete", [4, 3], [[4, 1], [3, 4]]), [7, 3, 21])
	v("boule de neige", banc.call("boule", [9], [[9, 1]], {"adv": {4: 2, 0: 2}}), [13, 3, 39]); v("factrice", banc.call("factrice", [2, 5], [[2, 1], [5, 7]], {"sol": {1: 3}}), [7, 5, 35]); v("fanfare", banc.call("fanfare", [1, 2, 3], [[1, 1], [2, 4], [3, 7]]), [6, 6, 36]); v("radin", banc.call("radin", [3, 9, 9], [[3, 1]]), [3, 1, 13]); v("buteuse", banc.call("buteuse", [5], [[5, 1]]), [5, 1, 15]); v("collectionneuse", banc.call("collection", [1, 3, 5, 7], [[1, 1], [3, 4], [5, 7], [7, 10]]), [16, 6, 96]); v("banquier", banc.call("banquier", [9, 7, 5], [[9, 1], [7, 4], [5, 7]]), [21, 4, 84]); v("présidente", banc.call("presidente", [2, 5], [[2, 1], [5, 4]]), [7, 5, 35]); v("entraîneuse", banc.call("coach", [[3, "ailes"]], [[3, 1]]), [7, 1, 7])
	v("sprinteuse", (func(): var z := joue(p_([5, 2], {}, ["sprinteuse"]), [[5, 1]]); return 7 in z.cases(z.main[0])).call(), true); v("sauveur", p_([1], {}, ["sauveur"]).nb_essais(), 4)
	var ta := func(x: String, eq: Array, coups: Array, d := {}) -> Array: var z := joue(p_(eq+[[4, x]], d), coups); return [z.s.points, z.multi(), z.main.size()]
	v("meneur", ta.call("meneur", [], [[4, 1]]), [4, 2, 0]); v("finisseur", ta.call("buteur", [], [[4, 1]]), [4, 3, 0]); v("endurance", ta.call("endurant", [1, 1], [[1, 1], [1, 4], [4, 7]]), [10, 4, 0]); v("relais", ta.call("relais", [9], [[9, 1], [4, 4]]), [13, 3, 0]); v("tornade", ta.call("tornade", [], [[4, 1]], {"adv": {3: 4, 5: 6}}), [8, 1, 0]); v("double jeu", ta.call("revenant", [], [[4, 1], [4, 4]]), [8, 3, 0])
	for cs in [["petite", [2, 5], [[2, 1], [5, 4]], [[5, 1], [2, 4]]], ["tous", [2, 5], [[5, 1]], [[5, 1], [2, 4]]], ["milieu", [2, 5], [[5, 0]], [[5, 1]]], ["combos", [2, 2, 3, 4], [[2, 1], [2, 4], [3, 7]], [[2, 1], [2, 4], [3, 7], [4, 10]]], ["zones", [1, 1, 1, 1, 1], [[1, 1], [1, 4], [1, 7], [1, 10]], [[1, 1], [1, 4], [1, 7], [1, 10], [1, 13]]]]: v("consigne "+cs[0], [joue(p_(cs[1], {"consigne": cs[0]}), cs[2]).cadre(), joue(p_(cs[1], {"consigne": cs[0]}), cs[3]).cadre()], [false, true])
	var av := joue(p_([2, 5, 3], {"consigne": "avant"}), [[2, 1], [5, 4]]); v("consigne : jamais en arrière", av.cases(av.main[0]).all(func(k): return Partie.zone(k) >= 2), true)
	var ob := p_([2, 5], {"adv": {4: 9}}); ob.objets = ["croche", "craie", "sifflet", "gants", "planche"]; ob.cible = 14; v("croche-pied", [ob.utilise("croche", 4), ob.s.adv[4], ob.cible <= 14], [true, 0, true]); v("craie", [ob.utilise("craie", 4), ob.sol[4]], [true, 1]); v("planche hors case libre refusée", ob.utilise("planche", 4), false); v("sifflet", [ob.utilise("sifflet"), ob.actions, ob.essais_max], [true, 4, 4]); ob.cible = 100; ob.utilise("gants"); v("gants", ob.cible, 85); v("objets consommés", ob.objets, ["planche"]); ob.pose(0, 1); v("objet refusé après une passe", ob.utilise("planche", 7), false)
	var pr := Partie.new(); pr.equipe = [3, 5, 5, 5, 2, 9].map(func(n): return {"v": n, "t": ""}); pr.prend({"t": "don", "id": "escalier"}); v("escalier", pr.equipe.map(func(c): return c.v), [3, 5, 6, 7, 2, 9]); pr.prend({"t": "don", "id": "equipe"}); pr.prend({"t": "joueur", "v": 8, "tal": "ailes"}, pr.equipe[4]); v("esprit d'équipe puis échange", pr.equipe.map(func(c): return c.v), [4, 6, 6, 7, 8, 9]); pr.banc = ["kine", "chat", "geant", "prof"]; pr.prend({"t": "remp", "id": "dix"}, "chat"); v("banc plein : échange", pr.banc, ["kine", "dix", "geant", "prof"])
	for i in Donnees.LECONS.size():
		var d: Dictionary = Donnees.LECONS[i]; var l := Partie.lecon(d); l.coup_denvoi(); var gr := RandomNumberGenerator.new(); gr.seed = 1; var f := 0
		for z in 40: if l.presse(.5, gr) >= l.cible: f += 1
		if i != 4: v("leçon %d : objectif = meilleur tir" % (i+1), l.cible, (l._bancs() if l.lim_b else [l.actifs]).map(func(b): l.actifs = b; return tout(l, l.neuf(), l.joueurs())).max())
		if i >= 5: print("leçon %d cible %d solution %s" % [i+1, l.cible, str(l.solution.map(func(q): return [q[0].v, q[1]]))])
		if i >= 5: v("leçon %d demande de réfléchir (pressé %d/40)" % [i+1, f], f <= 10, true)
	v("leçon tremplin : il est indispensable", (func(): var d: Dictionary = Donnees.LECONS[7].duplicate(true); d.sol.erase(1); var l := Partie.lecon(d); return tout(l, l.neuf(), l.joueurs()) < Partie.lecon(Donnees.LECONS[7]).cible).call(), true)
	var pire := 1.0; var bon := true
	for i in 10:
		var z := Partie.new(); z.rng.seed = i+1; z.echelon = i % 8; z.manche = int(i/8.0); z.equipe = [1, 2, 4, 5].map(func(n): return {"v": n+int(i/3.0), "t": ""}); z.preparer(); var m := z.valeur_de(z.solution)
		if m < z.cible or z.cible < 1: bon = false; print("énigme ", i, " cible ", z.cible, " solution ", m)
		if i < 4: pire = minf(pire, m/float(tout(z, z.neuf(), z.joueurs())))
		var y := Partie.depuis(JSON.parse_string(JSON.stringify(z.vers_dict()))); if y.valeur_de(y.solution) < y.cible or y.cible != z.cible: bon = false; print("sauvegarde ", i)
		z.coup_denvoi()
		for uu in z.solution: z.pose(z.main.find(uu[0]), uu[1])
		if not z.peut_tirer() or z.actions != z.nb_essais(): bon = false; print("solution injouable ", i)
	v("chaque énigme a une solution sans dé, même après sauvegarde", bon, true); print("le chercheur trouve au moins ", int(pire*100), " % du vrai maximum")
	for i in 6:                 # la course : routes, consignes, sauvegarde, solution toujours jouable
		var z := Partie.new(); z.commencer_course([2, 2, 3, 3, 4, 5].map(func(n): return {"v": n+i, "t": ["", "revenant", "tornade"][n % 3]}), ["poete"], i+5); z.etape = i*5+i % 5; z._lieu(); z.trace_routes(); z.prend_route(1); z.preparer(); var y := Partie.depuis(JSON.parse_string(JSON.stringify(z.vers_dict())))
		for w in [z, y]:
			w.coup_denvoi()
			for uu in w.solution: w.pose(w.main.find(uu[0]), uu[1])
			if not w.peut_tirer() or w.actions != w.nb_essais() or w.route.is_empty(): bon = false; print("course injouable étape ", z.etape, " consigne ", w.consigne, " valeur ", w.valeur(), " cible ", w.cible)
	v("course : chaque match a une solution sans dé, même après sauvegarde", bon, true)
	v("défi identique", Partie.defi("2026-12-26").adv0, Partie.defi("2026-12-26").adv0); print("%d contrôles bons, %d échecs" % [ok, ko]); quit()

## version 5 : effectif réduit, banc réduit, visages
func nouveau() -> void:
	var p := p_([1, 2, 3, 4], {"lim_c": 3}); joue(p, [[1, 1], [2, 4], [3, 7]]); v("trois cartes posées, plus aucune case", [p.main.size(), p.cases(p.main[0]).size(), p.bloque()], [1, 0, true]); v("le tir vaut toujours", e(p), [6, 5, 30])
	v("toute l'équipe = les cartes permises", p.neuf() != null and p.plein == 3 and p.tot == 4, true)
	p = p_([1, 2, 3, 4], {"lim_c": 3}, ["presidente"]); joue(p, [[1, 1], [2, 4], [3, 7]]); v("Présidente avec effectif réduit", p.multi(), 8)
	p = p_([1, 2, 3], {"lim_b": 1}); p.banc = ["supporter", "alpiniste", "videur"]; p.actifs = ["supporter"]; p.coup_denvoi(); v("un seul actif", [p.a("supporter"), p.a("alpiniste"), p.a("videur"), p.s.bonus], [true, false, true, 1])
	v("changer", [p.change("alpiniste"), p.actifs, p.s.bonus], [true, ["alpiniste"], 0]); v("le Videur ne se change pas", p.change("videur"), false); joue(p, [[1, 1]]); v("plus de changement après la première passe", p.change("supporter"), false); joue(p, [[2, 4], [3, 7]]); v("Alpiniste actif, Supporter assis", p.multi(), 7)
	for g in 40:              # le chercheur ne dépasse jamais les limites, et trouve le vrai maximum
		var r := RandomNumberGenerator.new(); r.seed = g; var eq := []; for i in 4: eq.append(r.randi_range(1, 6))
		p = p_(eq, {"adv": {r.randi_range(3, 7): r.randi_range(3, 6), r.randi_range(8, 12): r.randi_range(3, 7)}, "lim_c": 3}); var f := p.cherche(200); v("limite respectée %d" % g, f.s.size() <= 3, true); v("vrai maximum à trois cartes %d" % g, f.v, tout(p, p.s, p.main))
	var tetes := 0; var ordre := 0; var dur := 0; var duo := 0; var facile := 0
	for g in 60:              # course : les effectifs réduits n'arrivent qu'à partir du National, et toujours jouables
		p = Partie.new(); p.commencer_course([1, 2, 2, 3, 3, 4].map(func(x): return {"v": x, "t": ""}), ["supporter", "jumelles", "prof", "alpiniste"], g+1); p.etape = g % 30; p._lieu(); p.trace_routes()
		var l: Array = p.routes[0].mods+p.routes[1].mods; var red := l.filter(func(m): return Donnees.PIMENTS[m].has("lim"))
		if p.division() < 2 and red.size(): facile += 1
		if p.division() >= 3 and red.size(): dur += 1
		if p.division() >= 3: duo += 1
		for z in p.routes: if "cinq" in z.mods and z.consigne == "tous": ordre += 1
		var vus := {}
		for c in p.equipe: vus[[c.v, c.n]] = 1
		if vus.size() == 6: tetes += 1
	v("six visages différents", tetes, 60); v("pas d'effectif réduit au début", facile, 0); v("toujours un effectif réduit possible en haut", dur, duo); v("consignes possibles", ordre, 0)
	for g in 3:
		p = Partie.new(); p.commencer_course([2, 3, 4, 5, 5, 6].map(func(x): return {"v": x, "t": ""}), ["supporter", "jumelles", "prof", "alpiniste"], g+50); p.etape = 26; p._lieu(); p.routes = [{"mods": [["cinq"], ["banc"], ["cinq", "banc"]][g], "chaud": true, "boss": "", "consigne": "", "prix": "remp"}]; p.prend_route(0); p.preparer(); p.coup_denvoi()
		v("limites posées", [p.lim_c, p.lim_b], [[5, 0], [0, 2], [5, 2]][g]); if p.lim_b: p.actifs = p.actifs_sol.duplicate(); p.remise()
		for q in p.solution: p.pose(p.main.find(q[0]), q[1])
		v("la solution marche sans dé", [p.valeur() >= p.cible, p.stats.des, p.chaine.size() <= (p.lim_c if p.lim_c else 6)], [true, 0, true]); var d := JSON.parse_string(JSON.stringify(p.vers_dict())) as Dictionary; var p2 := Partie.depuis(d); v("sauvegarde", [p2.lim_c, p2.lim_b, p2.cible, p2.actifs], [p.lim_c, p.lim_b, p.cible, p.actifs])
	for n in [[8, 0], [8, 1], [9, 0], [10, 1], [12, 1], [7, 1]]:
		p = Partie.new(); p.equipe = [4, 5, 5, 6, 6, 7].map(func(x): return {"v": x, "t": ""}); p.banc = ["supporter", "jumelles", "prof", "alpiniste"]; p.echelon = n[0]; p.manche = n[1]; p._limites(); v("ascension %s" % [n], [p.lim_c, p.lim_b], {[8, 0]: [5, 0], [8, 1]: [0, 2], [9, 0]: [5, 2], [10, 1]: [5, 2], [12, 1]: [5, 2], [7, 1]: [0, 0]}[n])
	p = Partie.new(); p.equipe = [{"v": 3, "t": "", "n": 0}, {"v": 2, "t": "", "n": 0}, {"v": 3, "t": "", "n": 1}]; p.prend({"t": "don", "id": "plus"}, p.equipe[1]); v("une carte entraînée prend une tête libre, les autres gardent la leur", [p.equipe[0].n, p.equipe[2].n, p.equipe[1].v, p.equipe[1].n], [0, 1, 3, 2])
