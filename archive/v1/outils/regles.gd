extends SceneTree
## Vérifie chaque règle, chaque remplaçant et chaque gardien : godot --headless -s outils/regles.gd
var ok := 0; var ko := 0
func v(nom: String, a, b) -> void:
	if (a == b) or (a is float and absf(a-float(b)) < .001): ok += 1
	else: ko += 1; print("ÉCHEC ", nom, " : obtenu ", a, ", attendu ", b)
func c(p: String, x: int, e := "") -> Dictionary: return {"p": p, "v": x, "n": 0, "e": e}
func neuve(banc := [], boss := "", ech := 0) -> Partie:
	var p := Partie.new(); p.commencer("quartier", 3, 9); p.echelon = ech; p.boss = boss
	for id in banc: p.banc.append({"id": id, "n": Donnees.REMP[id].get("dep", 0)})
	p.pv_max = 99999; p.coup_denvoi(); return p
## pose les cartes l'une après l'autre avec une défense imposée
func action(p: Partie, cartes: Array, def := []) -> Partie:
	for i in cartes.size():
		p.defense = [def[i-1] if i > 0 and i-1 < def.size() else "vent"]; p.main.push_front(cartes[i]); p.passe(0)
	return p
func pe(p: Partie) -> Array: return [p.points, p.elan]
func _init() -> void:
	var D1 := c("D", 1); var D3 := c("D", 3); var M4 := c("M", 4); var M5 := c("M", 5); var A7 := c("A", 7); var A8 := c("A", 8); var A10 := c("A", 10)
	v("montée", pe(action(neuve(), [D1, M4, A7])), [12, 3]); v("une-deux", pe(action(neuve(), [M4, c("D", 4)])), [8, 3]); v("retrait", pe(action(neuve(), [M5, M4])), [9, 1]); v("attaquant ×2", action(neuve(), [D1, A7]).valeur(), 32); v("milieu ×1", action(neuve(), [D1, M4]).valeur(), 10)
	v("pressing", pe(action(neuve(), [D1, M4, A7], ["pressing"])), [12, 2]); v("faute", pe(action(neuve(), [D1, M4], ["faute"])), [15, 2]); var f := action(neuve(), [D1, M4, A7], ["faute", "tacle"]); v("faute protège", pe(f), [22, 3])
	var t := action(neuve(), [D1, M4], ["tacle"]); v("tacle vide l'action", [t.chaine.size(), t.actions, t.points], [0, 3, 0]); v("élan min 1", action(neuve(), [D1, c("D", 1), D1], ["pressing", "pressing"]).elan >= 1, true)
	v("doré", action(neuve(), [c("D", 1, "dore")]).elan, 2); v("brillant", action(neuve(), [c("D", 1, "brillant")]).points, 11); v("tibia", action(neuve(), [D1, c("M", 4, "tibia")], ["tacle"]).chaine.size(), 2)
	for x in [["supporter", [D1], [1, 2]], ["prof", [M4], [10, 1]], ["poete", [M5], [11, 1]], ["capitaine", [D1], [9, 1]], ["factrice", [M5, M4], [24, 1]], ["jardinier", [D1, M4], [10, 2]], ["mamie", [D1], [13, 1]], ["fusee", [D1, M5], [24, 2]], ["metronome", [M4, M5], [9, 3]], ["jumelles", [M4, c("M", 4)], [8, 5]], ["dix", [A10], [10, 3]], ["alpiniste", [M4, M5], [9, 3]], ["magicien", [M4], [4, 1]]]: v(x[0], pe(action(neuve([x[0]]), x[1])), x[2])
	v("fanfare", action(neuve(["fanfare"]), [D1, c("D", 2), D3, M4, M5]).elan, 7); v("magicien copie", action(neuve(["magicien", "capitaine"]), [D1]).points, 17); v("tireur", action(neuve(["tireur"]), [D1, M4], ["faute"]).points, 45); v("coach", action(neuve(["coach"]), [D1, M4], ["pressing"]).elan, 2)
	v("boulanger", action(neuve(["boulanger"]), [M4]).valeur(), 10); v("boule", action(neuve(["boule"]), [M4]).valeur(), 8); v("collection", action(neuve(["collection"]), [M4]).valeur(), 8); v("volant", action(neuve(["volant"]), [D3]).valeur(), 9); v("cheffe", action(neuve(["cheffe"]), [D1, M4, A7]).valeur(), 108); v("buteuse", action(neuve(["buteuse"]), [A7]).valeur(), 21); v("légende", action(neuve(["legende"]), [M4]).valeur(), 8)
	var b := neuve(["banquier"]); b.pieces = 17; v("banquier", action(b, [M4]).valeur(), 12); var s := neuve(["sauveur"]); v("sauveur avant", action(s, [M4]).valeur(), 4); s.actions = 1; v("sauveur fin", s.valeur(), 8)
	v("sprinteuse", action(neuve(["sprinteuse"]), [D1, M4], ["tacle"]).chaine.size(), 2); v("sprinteuse 2e", action(neuve(["sprinteuse"]), [D1, M4, M5], ["vent", "tacle"]).chaine.size(), 0); v("fantôme", action(neuve(["fantome"]), [M5, M4], ["tacle"]).chaine.size(), 2); v("fantôme avant", action(neuve(["fantome"]), [M4, M5], ["tacle"]).chaine.size(), 0)
	var k := action(neuve(["kine"]), [D1, M4, M5], ["tacle", "vent"]); v("kiné", k.chaine.size(), 3); action(k, [A7]); k.defense = ["tacle"]; k.main.push_front(A8); k.passe(0); v("kiné une fois", k.chaine.size(), 0)
	var g := 0
	for i in 600: var q := neuve(["chat"]); q.rng.seed = i*7919+1; if action(q, [D1, M4], ["tacle"]).chaine.size() == 2: g += 1
	v("chat ~1/3", absf(g/600.0-.333) < .06, true); v("risque chat", snappedf((func(): var q := neuve(["chat"]); action(q, [D1]); q.defense = ["tacle", "vent"]; return q.risque()).call(), .001), .333)
	v("géant", neuve(["geant"]).main.size(), 6); v("coiffeur", neuve(["coiffeur"]).changements, 5); v("arbitre", neuve(["arbitre"]).defense.count("faute"), 4); v("videur", neuve(["videur"], "", 2).defense.count("tacle"), 2)
	for x in [["presidente", 4], ["radin", 0]]: var q := neuve([x[0]]); q.boss = ""; q.actions = 0; v(x[0], q.recompense().total-(func(): var z := neuve(); z.actions = 0; return z.recompense().total).call(), x[1])
	var r1 := neuve(["radin"]); var r0 := neuve(); r1.actions = 2; r0.actions = 2; v("radin 2 actions", r1.recompense().total-r0.recompense().total, 4)
	var bo := neuve(["boulanger", "boule"]); bo.recompense(); bo.match_suivant(); v("boulanger monte", [bo.banc[0].n, bo.banc[1].n], [12, 2])
	v("mur", action(neuve([], "mur"), [D3, M4]).points, 4); v("pieuvre", neuve([], "pieuvre").defense.count("tacle"), neuve().defense.count("tacle")+1); v("robot", neuve([], "robot").actions, 3); v("glaçon", neuve([], "glacon").changements, 0); v("chat boss", neuve([], "chat").main.size(), 4); v("miroir", action(neuve([], "miroir"), [D1, M4, M5, M4]).elan, 2); v("astro", [neuve([], "astro").actions, neuve([], "astro").defense.count("tacle")], [3, 2])
	var su := neuve([], "sumo"); su.pv_max = 1000; su.pv = 1000; action(su, [M4, A8]); su.tirer(); print("sumo : tir de 48 sur 1000, reste ", su.pv)
	# tir, sauvegarde, défi, aperçu fidèle
	var w := neuve(); w.pv = 20; w.pv_max = 20; action(w, [D1, A7]); var ev := w.tirer(); v("but", ev.any(func(e): return e.t == "gagne"), true); var a := neuve(["dix", "cheffe", "boulanger"]); action(a, [D1, M4]); var ap: int = a.apercu(A10).valeur; action(a, [A10]); v("aperçu = réalité", a.valeur(), ap)
	var j := Partie.depuis(JSON.parse_string(JSON.stringify(a.vers_dict()))); v("sauvegarde", [j.pieces, j.banc.size(), j.equipe.size(), j.equipe[5].v], [a.pieces, 3, 24, a.equipe[5].v]); v("défi identique", Partie.defi("2026-12-26").banc, Partie.defi("2026-12-26").banc); v("défi varie", Partie.defi("2026-12-26").banc != Partie.defi("2026-12-27").banc, true)
	var do := Partie.new(); do.doux = true; do.commencer("quartier", 3, 1); v("gardiens faibles", do.pv_max, 40); print("%d règles bonnes, %d échecs" % [ok, ko]); quit()
