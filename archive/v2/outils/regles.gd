extends SceneTree
## Vérifie chaque règle, chaque remplaçant et chaque gardien : godot --headless -s outils/regles.gd
var ok := 0; var ko := 0
func v(nom: String, a, b) -> void:
	if a == b: ok += 1
	else: ko += 1; print("ÉCHEC ", nom, " : obtenu ", a, ", attendu ", b)
func neuve(banc := [], boss := "", ech := 0, manche := 0) -> Partie:
	var p := Partie.new(); p.commencer(3); p.echelon = ech; p.manche = manche; p.boss = boss; p.banc = banc; p.pv_max = 9999; p.coup_denvoi(); return p
## joue une suite [carte, case] sur un terrain imposé {case: chiffre} ; de = "bon", "rate" ou ""
func joue(p: Partie, adv: Dictionary, coups: Array, de := "") -> Partie:
	p.s.adv.fill(0)
	for k in adv: p.s.adv[k] = adv[k]
	for c in coups:
		p.main.push_front({"v": c[0]}); var x := p.examine(c[0], c[1])
		if x.rouge > 0 and de:
			for z in 500:
				p.rng.seed = z; var e := p.rng.state; var f := p.rng.randi_range(1, 6)
				if (f > x.rouge) == (de == "bon"): p.rng.state = e; break
		p.pose(0, c[1])
	return p
func e(p: Partie) -> Array: return [p.s.points, p.mult(), p.valeur()]
func _init() -> void:
	v("première carte", e(joue(neuve(), {}, [[3, 0]])), [3, 1, 3]); v("avancer", e(joue(neuve(), {}, [[3, 1], [5, 4], [2, 7]])), [10, 3, 30]); v("reculer", e(joue(neuve(), {}, [[3, 1], [5, 4], [2, 0]])), [10, 1, 10]); v("une-deux", e(joue(neuve(), {}, [[3, 1], [3, 4]])), [6, 3, 18])
	v("battre", e(joue(neuve(), {6: 4}, [[2, 1], [5, 3]])), [11, 2, 22]); v("égalité suffit", neuve().examine(4, 3, {"adv": PackedInt32Array([0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0]), "pris": 0, "k": 1, "v": 2, "points": 0, "bonus": 0}).rouge, 0)
	var p := joue(neuve(), {6: 5, 4: 7}, [[2, 0]]); var x := p.examine(6, 3); v("deux adversaires", [x.fort, x.rouge, x.gain, x.bat.size()], [7, 1, 18, 2]); v("une-deux bat tout", p.examine(2, 3).rouge, 0); v("écart max 5", p.examine(1, 3).rouge, 5)
	v("battu sort", joue(neuve(), {6: 4}, [[2, 1], [5, 3]]).s.adv[6], 0); var q := joue(neuve(), {6: 5}, [[2, 1], [3, 3]], "rate"); v("dé raté", [q.chaine.size(), q.actions, q.main.size() >= 5], [0, 2, true]); v("dé réussi", e(joue(neuve(), {6: 5}, [[2, 1], [3, 3]], "bon")), [10, 2, 20])
	var n := 0
	for i in 1200: var r := neuve(); r.rng.seed = i*7919+1; r.s.adv.fill(0); r.s.adv[6] = 5; r.main.push_front({"v": 2}); r.pose(0, 1); r.main.push_front({"v": 3}); if r.pose(0, 3)[1].ok: n += 1
	v("2 faces rouges = 2 fois sur 3", absf(n/1200.0-.667) < .04, true)
	v("passes voisines", neuve().cases({"adv": PackedInt32Array([0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]), "pris": 2, "k": 1}), [4, 5, 0, 2]); v("départ zone 1", joue(neuve(), {}, []).cases(), [0, 1, 2])
	v("supporter", e(joue(neuve(["supporter"]), {}, [[3, 1]])), [3, 2, 6]); v("boulanger", joue(neuve(["boulanger"]), {}, [[3, 1], [5, 4]]).valeur(), 26); v("capitaine", joue(neuve(["capitaine"]), {6: 4}, [[2, 1], [5, 3]]).s.points, 15); v("magicien", joue(neuve(["magicien"]), {6: 5}, [[2, 1], [3, 3]], "bon").s.points, 20); v("magicien sans dé", joue(neuve(["magicien"]), {6: 3}, [[2, 1], [3, 3]]).s.points, 8)
	v("mamie", joue(neuve(["mamie"]), {4: 9}, [[1, 1]]).s.points, 10); v("jumelles", joue(neuve(["jumelles"]), {}, [[3, 1], [3, 4]]).mult(), 4); v("alpiniste", joue(neuve(["alpiniste"]), {}, [[3, 1], [4, 4]]).mult(), 3); v("alpiniste non", joue(neuve(["alpiniste"]), {}, [[3, 1], [5, 4]]).mult(), 2); v("chat", (func(): var r := joue(neuve(["chat"]), {4: 6}, []); return r.examine(4, 1).rouge).call(), 1)
	var k := joue(neuve(["kine"]), {4: 9}, [[4, 1]], "rate"); v("kiné sauve", [k.chaine.size(), k.s.points, k.kine], [1, 13, false]); v("géant", neuve(["geant"]).main.size(), 6); v("légende", joue(neuve(["legende"]), {}, [[1, 1], [2, 4], [3, 7], [4, 10], [5, 13]]).valeur(), 150)
	var na := func(r: Partie) -> int: return Array(r.s.adv).filter(func(z): return z > 0).size()
	v("adversaires", na.call(neuve([], "", 2)), 4); v("videur", na.call(neuve(["videur"], "", 2)), 3); v("pieuvre", na.call(neuve([], "pieuvre", 2, 1)), 6); v("robot", neuve([], "robot").actions, 2); v("astro", [neuve([], "astro", 7, 1).actions, na.call(neuve([], "astro", 7, 1))], [2, 8]); v("chat gardien", neuve([], "chat").main.size(), 4)
	v("mur", joue(neuve([], "mur"), {}, [[2, 1], [5, 4]]).s.points, 5); v("sorcière", e(joue(neuve([], "miroir"), {4: 9}, [[3, 0], [3, 1]])), [15, 1, 15]); v("yéti", joue(neuve([], "glacon"), {}, [[1, 1], [2, 4], [3, 7], [4, 10]]).cases().all(func(z): return z < 12), true)
	var s := neuve([], "sumo"); s.pv = 800; s.pv_max = 800; joue(s, {}, [[5, 1], [6, 4]]); s.tirer(); v("sumo", s.pv, 800); s.pv = 500; joue(s, {}, [[5, 1], [6, 4]]); s.tirer(); v("sumo reprend", s.pv, 578)
	var b := neuve(); b.pv = 20; joue(b, {}, [[5, 1], [6, 4]]); v("but", b.tirer().any(func(z): return z.t == "gagne"), true); b.actions = 2; b.manche = 1; v("choix = 2 + tirs gardés", b.propose().size(), 4)
	var bon := true; var fort := true
	for i in 400:
		var r := neuve([], ["", "pieuvre", "astro"][i % 3], i % 8, i % 2); r.rng.seed = i+1; r.nouvelle_action(); if not r.chemin(): bon = false
		var l := []; for z in range(3, 15): if r.s.adv[z] > 0: l.append([Partie.zone(z), r.s.adv[z]])
		for z in l.size()-1: if l[z][1] > l[z+1][1] and l[z][0] < l[z+1][0]: fort = false
	v("il y a toujours un chemin", bon, true); v("les plus forts gardent le but", fort, true)
	for i in 300:
		var r := neuve(["alpiniste", "capitaine", "magicien"], "", i % 6); r.rng.seed = i+9; r.nouvelle_action()
		while not r.bloque() and r.chaine.size() < 4:
			var c: Array = r.cases(); var z: int = c[i % c.size()]; var a := r.apercu(r.main[0], z); r.pose(0, z)
			if r.chaine.is_empty(): break
			if a.valeur != r.valeur(): v("aperçu = réalité", r.valeur(), a.valeur)
	var o := neuve(["geant"]); var j := Partie.depuis(JSON.parse_string(JSON.stringify(o.vers_dict()))); v("sauvegarde", [j.banc, j.equipe.size(), j.equipe[5].v, j.pv_max], [["geant"], 12, o.equipe[5].v, 9999]); v("défi identique", Partie.defi("2026-12-26").banc, Partie.defi("2026-12-26").banc)
	print("%d règles bonnes, %d échecs" % [ok, ko]); quit()
