extends Node
## Joue au vrai jeu tout seul, par la vraie interface.
##   godot --headless outils/essai.tscn -- --test partie [vitesse] [graine] [fort]    une ascension entière
##   godot --headless outils/essai.tscn -- --test course [vitesse] [graine] [fort]    une Course de défi
##   godot --headless outils/essai.tscn -- --test vues x souris|reprise|objets|ecole  essais des commandes
##   bash outils/photos.sh dossier scenario                                           photos d'écran
var jeu: Node
var dos := ""
var args: PackedStringArray
var fort := false
func _ready() -> void:
	args = OS.get_cmdline_user_args(); DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	jeu = load("res://principal.tscn").instantiate(); add_child(jeu); await get_tree().process_frame
	if args[1] in ["partie", "course"]: await partie()
	else: dos = args[2]; await call(args[3])
	print("FIN "+args[1]); get_tree().quit()
func att(s: float) -> void: await get_tree().create_timer(s).timeout
func photo(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dos+"/"+n+".png"); print("photo ", n)
func dit(n: String, ok: bool) -> void: print("BON   " if ok else "RATÉ  ", n)
func libre() -> void:
	for i in 6000:
		if not jeu.ecran is EcranMatch or not jeu.ecran.occupe or jeu.ecran.termine or jeu.dessus: return
		await get_tree().process_frame
func clique(n: Node, t: String) -> bool:
	var l := n.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and not b.disabled and b.text.begins_with(t))
	if l.size(): l[0].pressed.emit()
	return l.size() > 0
## un essai complet : la vraie solution, ou des coups au hasard
var n_essai := 0
var objets_vus := 0
var perdus := 0
func coup() -> void:
	var e: EcranMatch = jeu.ecran; var p := e.p
	if e.main.size() != p.main.size(): print("MAIN FAUSSE écran ", e.main.size(), " règles ", p.main.size())
	for k in Partie.N: if (p.s.adv[k] > 0) != e.table.advs.has(k): print("ADVERSAIRE MAL PLACÉ case ", k); break
	if p.lim_c: reduits[p.lim_c] = reduits.get(p.lim_c, 0)+1
	if p.lim_b: reduits.banc = reduits.get("banc", 0)+1; if p.chaine.is_empty(): for id in p.actifs_sol: if not id in p.actifs: e._change_banc(e.banc[p.banc.find(id)]); await get_tree().process_frame
	n_essai += 1; var sur: bool = fort or n_essai % 7 != 0
	if p.objets.size() and p.chaine.is_empty() and randf() < .5:          # un objet, sur une case au hasard
		var id: String = p.objets.pick_random(); var vi := p.vise(id); e._objet(id)
		if vi.size() and e.arme: e._vise(vi.pick_random())
		if e.arme: e._lache_objet()
		objets_vus += 1; await get_tree().process_frame
	if p.peut_tirer() and (p.valeur() >= p.cible): e.tirer()
	elif p.bloque(): e.recommencer()
	else:
		var f := p.cherche(140 if fort else 60, 1.0, p.s, p.main); var c = null; var k := -1
		if sur and f.s.size(): c = f.s[0][0]; k = f.s[0][1]
		else:
			for q in p.main: if p.cases(q).size(): c = q; k = p.cases(q)[randi() % p.cases(q).size()]; break
		for u in e.main: if is_same(u.data, c): e.jouer(u, k); break
	await get_tree().process_frame; await libre()
func partie() -> void:
	Profil.opt.vitesse = 2.0; Engine.time_scale = float(args[2]) if args.size() > 2 else 6.0; Engine.max_fps = 0; var g := int(args[3]) if args.size() > 3 else 5; seed(g); fort = args.size() > 4; Profil.lecons = [0]; var course := args[1] == "course"
	if course:
		Profil.records.sommet = 1; Profil.debloques = Donnees.ORDRE.duplicate(); jeu.course_menu(); await att(1.5); var d: EcranDeck = jeu.ecran; d.hasard(); if "loin" in args: d.budget = 34; d.hasard()
		dit("deck au hasard dans le budget", d.cout() <= d.budget and d.cartes.size() == 6); d.valide()
		if "loin" in args: await att(1.0); jeu.partie.etape = 17; jeu.partie.banc = ["supporter", "jumelles", "prof", "alpiniste"]; jeu.partie._lieu(); jeu.partie.trace_routes(); jeu.route()
	else: await jeu.nouvelle(); jeu.partie.rng.seed = g; jeu.partie.preparer()
	await att(1.5); var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec()-t0 < 45000:
		var p: Partie = jeu.partie
		if jeu.dessus:
			if clique(jeu.dessus, "Super"): debl += 1; await att(.8); continue
			if clique(jeu.dessus, "Continuer") and not (fort and p.echelon >= 9): perdus += 1; await att(1.2); continue
			break
		if fort and not course and p.echelon >= 9: break
		if jeu.ecran is EcranMatch:
			await libre()
			if jeu.ecran is EcranMatch and not jeu.ecran.occupe: await coup()
			else: await att(.2)
		elif jeu.ecran is EcranChoix:
			var e: EcranChoix = jeu.ecran; var av := [p.equipe.size(), p.banc.size(), p.objets.size()]
			if not e.fait and p.choix.size(): var o: Dictionary = p.choix.pick_random(); vus[o.get("id", "joueur")] = 1; e._prend(o); await att(.3)
			if not e.fait: var cs := e.centre.find_children("*", "", true, false).filter(func(c): return c is CarteUI); cs[randi() % cs.size()].cliquee.emit(cs[0])
			if p.equipe.size() > 6 or p.banc.size() > 4 or p.objets.size() > 3 or p.equipe.size() < av[0]: print("ÉQUIPE FAUSSE ", av, p.equipe.size(), p.banc.size())
			for i in 400:
				if jeu.ecran != e: break
				await get_tree().process_frame
			await att(1.0)
		elif jeu.ecran is EcranRoute:
			var e: EcranRoute = jeu.ecran; clique(e, "Jouer")
			for i in 600:
				if jeu.ecran != e: break
				await get_tree().process_frame
			await att(.6)
		else: clique(jeu.ecran, "C'est parti") or clique(jeu.ecran, "Jouer"); await att(1.4)
	var p: Partie = jeu.partie; print("fin : ", ("étape %d place %d vies %d" % [p.etape+1, p.place, p.vies]) if course else ("échelon %d match %d" % [p.echelon+1, p.manche+1]), " | buts ", p.stats.buts, " perdus ", perdus, " objets utilisés ", objets_vus, " bonus différents pris ", vus.size(), " débloqués ", Profil.debloques.size(), " fenêtres ", debl, " banc ", p.banc, " réduits ", reduits)
var reduits := {}
var debl := 0
var vus := {}
func ecole() -> void:             # toutes les leçons, avec le bouton « Montre-moi »
	Engine.time_scale = 4.0; Profil.opt.vitesse = 2.0
	for i in Donnees.LECONS.size():
		jeu.lecon(i); await att(2.5); var ok := false
		for t in 60:
			await libre(); var e = jeu.ecran
			if jeu.dessus: ok = true; break
			if e.p.peut_tirer(): e.tirer(); await att(.3); continue
			e.montre_moi()
			if e.montre >= 0: e.jouer(e.sel, e.montre)
			else: e.recommencer()
			await att(.2)
		dit("leçon %d, %s (essais ratés %d)" % [i+1, Donnees.LECONS[i].nom, jeu.partie.essais], ok); jeu._ferme_dessus()
# --- photos
func prepa(ech: int, manche: int, banc: Array, g := 7) -> void:
	Profil.lecons = range(11); var p := Partie.new(); p.commencer(g); p.echelon = ech; p.manche = manche; p.banc = banc; p.equipe = []
	for i in mini(6, 3+int(ech*.7)+manche): p.equipe.append({"v": clampi(1+i+int(ech*.6)-(1 if i % 3 == 2 else 0), 1, 10), "t": ["", "costaud", "", "etoile", "", "ailes"][i] if ech > 1 else ""})
	p.preparer(); jeu.partie = p; jeu.match_()
func menus() -> void:
	Profil.lecons = range(4); Profil.records.tir = 248; Profil.records.echelon = 3; Profil.album.joueurs = range(1, 9); Profil.album.remp = ["supporter", "jumelles", "boulanger"]; Profil.records.sommet = 1; Profil.debloques = Donnees.ORDRE.slice(0, 12); Profil.album.gardiens = ["chat", "mur"]; jeu.menu(); await att(3.6); await photo("menu"); jeu.ecole(); await att(.4); await photo("ecole"); jeu.defi_menu(); await att(.5); await photo("defi"); jeu.regles(); await att(.3); await photo("regles"); jeu.album("bonus"); await att(.3); await photo("album"); jeu._ferme_dessus()
func match_vue() -> void:
	var e := int(args[4]); prepa(e, int(args[5]), ["supporter", "magicien", "jumelles", "kine"].slice(0, mini(3, e)), 7+e); await att(1.3); await photo("m%d_intro" % e); jeu.ecran.saute_intro = true; await att(1.6); await libre(); await att(.4); var f := jeu.ecran as EcranMatch; await photo("m%d_debut" % e); print("photo cible ", f.p.cible, " lucarne ", f.p.lucarne, " solution ", f.p.solution.map(func(q): return [q[0].v, q[1]]))
	for i in f.p.solution.size():
		var q: Array = f.p.solution[i]
		for c in f.main:
			if is_same(c.data, q[0]):
				f.sel = c; f._ranger(.1); f._regarde(); f.cible = q[1]; f.dessin.queue_redraw(); await att(.3)
				if i == 1: await photo("m%d_verdict" % e)
				f.jouer(c, q[1]); break
		await att(.25); await libre(); await att(.3)
		if i == 1: await photo("m%d_apres" % e)
	await photo("m%d_fin" % e); f.tirer(); await att(1.3); await photo("m%d_but" % e)
func choix_vue() -> void:
	prepa(2, 0, ["supporter", "kine", "prof", "alpiniste"]); var p: Partie = jeu.partie; p.stats.record = 88; p.objets = ["oeil"]; p.choix = [{"t": "joueur", "v": 6, "tal": "revenant"}, {"t": "remp", "id": "poete"}, {"t": "objet", "id": "craie"}, {"t": "don", "id": "escalier"}]; jeu.choix(true, true); await att(1.5); await photo("choix"); jeu.ecran._prend(p.choix[1]); await att(.3); await photo("cible"); jeu.match_(); await att(1.0); jeu.ecran.saute_intro = true; await att(2); await libre(); p.actions = 0; jeu.ecran.termine = true; Profil.debloques = []; Profil.debloque(5); jeu.fin(false); await att(1.8); await photo("nouveautes"); clique(jeu.dessus, "Super"); await att(.4); await photo("fin")
## la Course de défi : deck, routes, trois matchs, défaite
func course_vue() -> void:
	Profil.records.sommet = 1; Profil.records.etape = 5; Profil.debloques = Donnees.ORDRE.slice(0, 26); Profil.deck = [[1, ""], [2, "revenant"], [2, ""], [3, ""], [3, "costaud"], [3, ""]].map(func(q): return {"v": q[0], "t": q[1]}); Profil.deck_remp = "poete"; jeu.compose(); await att(.8); await photo("deck"); jeu.ecran.valide(); await att(1.4); await photo("route0")
	var p: Partie = jeu.partie; p.rng.seed = 12; p.etape = 12; p.place = 57; p.vies = 2; p.objets = ["oeil", "croche", "craie"]; p.banc = ["poete", "jumelles", "prof", "fusee"]
	for c in p.equipe: c.v += 2
	p._lieu(); p.trace_routes(); jeu.route(5); await att(1.5); await photo("route1"); p.etape = 14; p._lieu(); p.trace_routes(); jeu.route(); await att(1.2); await photo("finale")
	p.etape = 13; p._lieu(); p.routes[0] = {"mods": ["vigile", "saboteur"], "chaud": true, "boss": "", "consigne": "trois", "prix": "remp"}; jeu._prend_route(0); await att(2.6); await photo("c1_intro"); jeu.ecran.saute_intro = true; await att(1.8); await libre(); await att(.4); await photo("c1"); jeu.ecran._objet("croche"); await att(.2); await photo("c1_objet"); jeu.ecran._lache_objet(); jeu.ecran._objet("oeil"); await att(.3); await photo("c1_oeil")
	p.etape = 21; p._lieu(); p.routes[0] = {"mods": ["copieur", "basses", "tunnel"], "chaud": true, "boss": "", "consigne": "petite", "prix": "remp"}; jeu._prend_route(0); await att(2.6); jeu.ecran.saute_intro = true; await att(1.8); await libre(); await att(.4); await photo("c2"); p.classe(false); jeu._perdu(); await att(.4); await photo("perdu"); p.vies = 0; jeu.fin_course(false, true); await att(.4); await photo("fin_course")
## objets, consigne et compteurs, par la vraie interface
func objets() -> void:
	Profil.lecons = range(18); var p := Partie.lecon({"equipe": [1, 2, 3, 5, 6], "adv": {4: 9, 14: 9}, "cible": 500}); p.mode = "ascension"; p.cible = 60; p.lucarne = 90; p.objets = ["croche", "craie", "oeil"]; jeu.partie = p; jeu.match_(); await att(.8); jeu.ecran.saute_intro = true; await att(2.4); await libre(); await att(.4); var f := jeu.ecran as EcranMatch
	f._objet("croche"); dit("objet choisi", f.arme == "croche"); await clic_souris(case(7)); dit("case refusée, objet gardé", f.arme == "" and p.objets.size() == 3); f._objet("croche"); await clic_souris(case(4)); await att(.6); dit("adversaire retiré", p.adv0[4] == 0 and not jeu.table.advs.has(4) and p.objets.size() == 2)
	f._objet("craie"); await touche(KEY_ESCAPE); dit("Échap lâche l'objet", f.arme == "" and jeu.dessus == null); f._objet("craie"); await clic_souris(case(4)); await att(.4); dit("étoile dessinée", p.sol[4] == 1 and p.objets == ["oeil"]); f._objet("oeil"); await att(.2); dit("coup d'œil montre une passe", f.montre >= 0 and f.sel != null and p.objets.is_empty()); f.jouer(f.sel, f.montre); await att(1); await libre(); dit("la passe montrée se joue", p.chaine.size() == 1); f.recommencer(); await att(1.5); await libre(); dit("après un essai raté, l'objet reste actif", p.adv0[4] == 0 and p.sol[4] == 1 and p.s.adv[4] == 0)
func lecons_vue() -> void:
	for i in [17, 18, 19]: jeu.lecon(i); await att(2.2); await libre(); await att(.4); jeu.ecran.montre_moi(); await att(.3); await photo("l%d" % (i+1))
func fps() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); prepa(5, 1, ["supporter"]); await att(3.5); await libre(); var f := jeu.ecran as EcranMatch; var n0 := Engine.get_frames_drawn(); var t0 := Time.get_ticks_msec(); var pire := 0.0
	while Time.get_ticks_msec()-t0 < 9000:
		if not f.occupe and not jeu.dessus and jeu.ecran == f: f.p.cible = 99999; f.p.actions = 3; coup()
		var a := Time.get_ticks_usec(); await get_tree().process_frame; pire = maxf(pire, (Time.get_ticks_usec()-a)/1000.0)
	print("photo images par seconde ", (Engine.get_frames_drawn()-n0)*1000/(Time.get_ticks_msec()-t0), " pire image ", snappedf(pire, .1), " ms")
# --- commandes
func _ev(e: InputEventMouse, q: Vector2) -> void: e.position = get_viewport().get_screen_transform()*q; e.global_position = e.position; Input.parse_input_event(e); Input.flush_buffered_events()
func clic_souris(p: Vector2, vers = null) -> void:
	_ev(InputEventMouseMotion.new(), p); await get_tree().process_frame; var b := InputEventMouseButton.new(); b.button_index = MOUSE_BUTTON_LEFT; b.pressed = true; b.button_mask = MOUSE_BUTTON_MASK_LEFT; _ev(b, p); await get_tree().process_frame
	if vers != null:
		for i in 6: var m := InputEventMouseMotion.new(); m.button_mask = MOUSE_BUTTON_MASK_LEFT; _ev(m, p.lerp(vers, (i+1)/6.0)); await get_tree().process_frame
	var r := InputEventMouseButton.new(); r.button_index = MOUSE_BUTTON_LEFT; _ev(r, vers if vers != null else p); await get_tree().process_frame
func touche(k: int) -> void:
	for a in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = a; Input.parse_input_event(e); Input.flush_buffered_events(); await get_tree().process_frame
func centre(c: Control) -> Vector2: return c.get_global_transform()*(c.size/2)
func case(k: int) -> Vector2: return jeu.table.ecran(Table3D.centre(k))
func souris() -> void:
	Profil.lecons = range(11); var p := Partie.lecon({"equipe": [1, 2, 3, 5, 6], "adv": {14: 9}, "cible": 500}); p.mode = "ascension"; p.cible = 60; p.lucarne = 90; p.boss = ""; jeu.partie = p; jeu.match_(); await att(.8); jeu.ecran.saute_intro = true; await att(2.4); await libre(); await att(.4); var f := jeu.ecran as EcranMatch; var bon := true
	for k in 15: if jeu.table.case_sous(case(k)) != k: bon = false
	dit("chaque case répond sous le pointeur", bon)
	var cg := centre(f.main[0]); _ev(InputEventMouseMotion.new(), cg); await get_tree().process_frame; var bg := InputEventMouseButton.new(); bg.button_index = MOUSE_BUTTON_LEFT; bg.pressed = true; bg.button_mask = MOUSE_BUTTON_MASK_LEFT; _ev(bg, cg); await get_tree().process_frame
	for i in 6: var mg := InputEventMouseMotion.new(); mg.button_mask = MOUSE_BUTTON_MASK_LEFT; _ev(mg, cg.lerp(case(1), (i+1)/6.0)); await get_tree().process_frame
	dit("en glissant, la case visée s'allume et le tir s'affiche", f.cible == 1 and f.info.visible); var rg := InputEventMouseButton.new(); rg.button_index = MOUSE_BUTTON_LEFT; _ev(rg, cg); await att(.3)
	await clic_souris(centre(f.main[0]), case(1)); await att(.3); await libre(); dit("glisser pose la carte", f.p.chaine.size() == 1 and f.p.s.k == 1); await att(.4)
	await clic_souris(centre(f.main[0]), case(13)); await att(.4); dit("trop loin : la carte revient", f.p.chaine.size() == 1 and f.main.size() == 4 and f.main.all(func(c): return c.scale.x > .95))
	await clic_souris(centre(f.main[0])); dit("clic choisit", f.sel == f.main[0] and f.verdicts.size() > 0); await clic_souris(case(4)); await att(.3); await libre(); dit("clic sur la case joue", f.p.s.k == 4); await att(.4)
	dit("tir trop faible refusé", f.b_tir.disabled and f.p.actions == 3); await touche(KEY_SPACE); await att(.2); dit("Espace ne gâche pas d'essai", f.p.actions == 3 and f.p.chaine.size() == 2)
	await touche(KEY_1); dit("touche 1 choisit", f.sel == f.main[0]); await touche(KEY_ESCAPE); dit("Échap lâche la carte", f.sel == null and jeu.dessus == null)
	var c0: CarteUI = f.main[0]; var c1: CarteUI = f.main[1]; f.jouer(c0, 7); f.jouer(c1, 10); await att(1.6); await libre(); dit("deux coups rapides s'enchaînent", f.p.chaine.size() == 4 and f.p.s.k == 10); await att(.3)
	await touche(KEY_ESCAPE); dit("Échap ouvre la pause", jeu.dessus != null); await touche(KEY_SPACE); await att(.2); dit("rien ne part pendant la pause", f.p.chaine.size() == 4); await touche(KEY_ESCAPE); dit("Échap ferme la pause", jeu.dessus == null)
	await clic_souris(centre(f.b_encore)); await att(.6); await libre(); await att(.4); dit("Recommencer coûte un essai et rend les cartes", f.p.actions == 2 and f.main.size() == 5 and f.p.chaine.is_empty() and jeu.table.advs.has(14))
func reprise() -> void:
	Profil.lecons = [0]; await jeu.nouvelle(); await att(1); jeu.match_(); await att(.8); jeu.ecran.saute_intro = true; await att(2.5); await libre(); var a := [jeu.partie.gardien, jeu.partie.cible, jeu.partie.adv0]; var e: EcranMatch = jeu.ecran; e.jouer(e.main[0], jeu.partie.cases(e.main[0].data)[0]); await att(1); await libre(); if jeu.partie.actions == 3: e.recommencer(); await att(1.5); await libre()
	jeu.menu(); await att(.5); jeu._reprendre(Profil.partie); await att(1.6); jeu.ecran.saute_intro = true; await att(2.5); await libre(); dit("même énigme, essais gardés", jeu.ecran is EcranMatch and a == [jeu.partie.gardien, jeu.partie.cible, jeu.partie.adv0] and jeu.partie.actions == 2)
	fort = true
	for i in 6: if jeu.ecran is EcranMatch and not jeu.ecran.termine: await coup()
	await att(4.0); dit("choix affiché", jeu.ecran is EcranChoix and jeu.partie.choix.size() >= 2); var n: int = jeu.partie.choix.size(); jeu.menu(); await att(.4); jeu._reprendre(Profil.partie); await att(1.2); dit("choix repris", jeu.ecran is EcranChoix and jeu.partie.choix.size() == n); var t: int = jeu.partie.equipe.size(); jeu.ecran._prend(jeu.partie.choix.filter(func(o): return o.t == "joueur")[0]); await att(4.0); dit("recrue dans l'équipe, match suivant", jeu.partie.equipe.size() == t+1 and jeu.partie.manche == 1 and jeu.ecran is EcranMatch)
	fort = false; var d := Profil.aujourdhui(0); jeu._lance_defi(d); await att(1.2); jeu.ecran.saute_intro = true; await att(2.8); await libre()
	for i in 40: if not jeu.dessus and jeu.ecran is EcranMatch and not jeu.ecran.termine: await coup()
	await att(2.0); dit("défi noté", jeu.dessus != null and Profil.defis.get(d, 0) > 0); print("score du défi ", Profil.defis.get(d, 0), " sur ", jeu.partie.lucarne)
## quitter le menu pendant que ses figurants jouent, à plusieurs moments : le terrain de la leçon doit rester intact
func quitte_menu() -> void:
	Profil.lecons = range(11); var d := float(args[4]); var bon := 0; var n := 0
	for i in 9:
		jeu.menu(); await att(.5+d+.41*i); jeu.lecon([1, 3, 9][i % 3]); await att(1.7); await libre(); var p: Partie = jeu.partie; n += 1; var ok: bool = jeu.table.poses.is_empty() and jeu.table.traces.is_empty() and not jeu.table.ballon.visible
		for k in Partie.N: if (p.adv0[k] > 0) != jeu.table.advs.has(k): ok = false; print("adversaire faux en ", k, " essai ", i)
		if ok: bon += 1
	dit("terrain intact après le menu, %d sur %d" % [bon, n], bon == n)
## une partie enregistrée avec la version 3 : elle doit rester jouable
func vieille() -> void:
	if not FileAccess.file_exists("res://archive/v3/sauvegarde.json"): print("pas de sauvegarde de la version 3 ici"); return
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://archive/v3/sauvegarde.json")); Profil.lire(Partie._ent(d)); Profil._reprise(); print("débloqués ", Profil.debloques.size(), " à montrer ", Profil.a_montrer.size(), " objectif avant ", Profil.partie.cible); jeu.menu(); await att(1.0); dit("les nouveaux bonus s'affichent", jeu.dessus != null)
	for i in 4: if jeu.dessus: clique(jeu.dessus, "Super"); await att(.5)
	dit("toutes les fenêtres fermées", jeu.dessus == null and Profil.a_montrer.is_empty()); jeu._reprendre(Profil.partie); await att(1.5); jeu.ecran.saute_intro = true; await att(2.5); await libre(); print("objectif après ", jeu.partie.cible); fort = true
	for i in 12: if jeu.ecran is EcranMatch and not jeu.ecran.termine: await coup()
	await att(3); dit("ancienne partie gagnable", jeu.ecran is EcranChoix)

# --- au doigt : de vrais événements tactiles
func doigt(p: Vector2, vers = null, garde := false) -> void:
	var t := InputEventScreenTouch.new(); t.index = 0; t.pressed = true; t.position = get_viewport().get_screen_transform()*p; Input.parse_input_event(t); Input.flush_buffered_events(); await get_tree().process_frame; var q := p
	if vers != null:
		for i in 8: var g := InputEventScreenDrag.new(); var n := p.lerp(vers, (i+1)/8.0); g.index = 0; g.position = get_viewport().get_screen_transform()*n; g.relative = get_viewport().get_screen_transform().basis_xform(n-q); q = n; Input.parse_input_event(g); Input.flush_buffered_events(); await get_tree().process_frame
	if not garde: await leve(vers if vers != null else p)
func leve(p: Vector2) -> void: var u := InputEventScreenTouch.new(); u.index = 0; u.pressed = false; u.position = get_viewport().get_screen_transform()*p; Input.parse_input_event(u); Input.flush_buffered_events(); await get_tree().process_frame
func rien() -> void: pass
func tactile() -> void:
	jeu.get_window().size = Vector2i(2000, 900); await att(.2); dit("mode tactile", Ui.tactile); Input.emulate_touch_from_mouse = true; Profil.lecons = range(18); var p := Partie.lecon({"equipe": [1, 2, 3, 5, 6], "adv": {13: 9}, "typ": {13: 1}, "cible": 500, "banc": ["supporter", "jumelles", "prof"], "lim_b": 2, "lim_c": 4}); p.mode = "ascension"; p.cible = 60; p.lucarne = 90; p.objets = ["sifflet", "craie"]; p.actifs_sol = ["supporter", "prof"]; jeu.partie = p; jeu.match_(); await att(.8); jeu.ecran.saute_intro = true; await att(2.4); await libre(); await att(.4); var f := jeu.ecran as EcranMatch
	dit("marges symétriques", jeu._racine().offset_left == -jeu._racine().offset_right and jeu._racine().offset_left >= 14)
	var b := f.banc[2]; await doigt(b.get_global_transform()*(b.size/2)); await att(.1); dit("toucher un remplaçant le fait jouer", "prof" in p.actifs and p.actifs.size() == 2 and not "supporter" in p.actifs)
	dit("et explique ce qu'il fait", f.info.visible and "Prof" in f.info_t.text)
	await doigt(case(13)); dit("toucher un adversaire l'explique", f.info.visible and "vigile" in f.info_t.text)
	var ob: Button = f.bac.get_child(0); await doigt(centre(ob)); await att(.1); dit("objet : le premier appui explique", p.objets.size() == 2 and f.info.visible and "Touche encore" in f.info_t.text); ob = f.bac.get_child(0); await doigt(centre(ob)); await att(.2); dit("objet : le deuxième s'en sert", p.objets == ["craie"] and p.actions == 4)
	await doigt(centre(f.main[0]), case(1)+Ui.doigt(), true); await get_tree().process_frame; dit("en glissant, la case visée est au-dessus du doigt", f.cible == 1 and f.info.visible); var haut_: float = case(1).y+Ui.doigt().y-centre(f.sel).y; dit("la carte se voit au-dessus du doigt", absf(haut_-Ui.doigt().y) < 6); await leve(case(1)+Ui.doigt()); await att(.4); await libre(); dit("lâcher pose la carte", p.chaine.size() == 1 and p.s.k == 1); await att(.3)
	await doigt(centre(f.main[0])); dit("toucher choisit", f.sel == f.main[0] and f.verdicts.size() > 0); await doigt(case(4)); await att(.4); await libre(); dit("toucher la case joue", p.s.k == 4); await att(.3)
	await doigt(b.get_global_transform()*(b.size/2)); dit("le banc est figé après la première passe", "prof" in p.actifs)
	for k in [7, 6]: f.jouer(f.main[0], k); await att(.8); await libre()
	dit("quatre cartes posées : c'est fini", p.chaine.size() == 4 and (p.peut_tirer() or f.b_rate.visible) and p.cases(f.main[0].data).is_empty())
	jeu.get_window().propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST); await att(.2); dit("retour ouvre la pause", jeu.dessus != null); jeu.get_window().propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST); await att(.2); dit("retour ferme la pause", jeu.dessus == null)
	Profil.album.joueurs = [100, 101, 300, 703]; jeu.menu(); await att(.4); jeu.album("remp"); await att(.4); var sc: ScrollContainer = jeu.dessus.find_children("*", "ScrollContainer", true, false)[0]; var vi: Array = jeu.dessus.find_children("*", "", true, false).filter(func(c): return c is CarteUI); var c0: Vector2 = vi[10].get_global_transform()*(CarteUI.T/2); await doigt(c0, c0-Vector2(0, 160)); await att(.3); dit("l'album défile au doigt", sc.scroll_vertical > 60)
	jeu.album(); await att(.3); var l: Array = jeu.dessus.find_children("*", "", true, false).filter(func(c): return c is CarteUI); await doigt(l[1].get_global_transform()*(CarteUI.T/2)); await att(.1); dit("toucher une vignette donne son nom", jeu.dessus.find_children("*", "Label", true, false).any(func(x): return x.text == "Fatou, un 1")); dit("quarante joueurs", l.size() == 40)
	Profil.debloques = Donnees.ORDRE.duplicate(); jeu._ferme_dessus(); jeu.compose(); await att(.6); var d: EcranDeck = jeu.ecran; var cs: Array = d.bas.find_children("*", "", true, false).filter(func(c): return c is CarteUI); var id0: String = cs[3].data; await doigt(cs[3].get_global_transform()*(CarteUI.T/2)); await att(.2); dit("deck : toucher choisit le remplaçant et l'explique", d.remp == id0 and Donnees.REMP[id0].nom in d.l_info.text)
	var sd: ScrollContainer = d.bas.find_children("*", "ScrollContainer", true, false)[0]; c0 = d.bas.find_children("*", "", true, false).filter(func(c): return c is CarteUI)[5].get_global_transform()*(CarteUI.T/2); var avant := d.remp; await doigt(c0, c0-Vector2(0, 90)); await att(.3); print("deck ", avant, " -> ", d.remp, " défilé ", sd.scroll_vertical, " sur ", sd.get_v_scroll_bar().max_value-sd.size.y); dit("deck : faire défiler ne choisit rien", d.remp == avant and sd.scroll_vertical > 20)
	jeu.get_window().propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST); await att(1.0); dit("retour du deck au menu", jeu.partie == null and not jeu.ecran is EcranDeck)
## photos des écrans du téléphone
func mobile_vue() -> void:
	Profil.lecons = range(20); Profil.records.tir = 1694; Profil.records.echelon = 5; Profil.records.sommet = 1; Profil.records.etape = 19; Profil.records.place = 60; Profil.debloques = Donnees.ORDRE.slice(0, 30); Profil.album.joueurs = [100, 101, 102, 200, 203, 300, 302, 401, 500, 601, 602, 701, 803, 902, 1003]; Profil.album.remp = ["jumelles", "prof", "alpiniste"]; Profil.partie = {"x": 1}; jeu.menu(); await att(3.0); await photo("t_menu"); Profil.partie = null; jeu.ecole(); await att(.3); await photo("t_ecole"); jeu.reglages(); await att(.3); await photo("t_reglages"); jeu.regles(); await att(.3); await photo("t_regles"); jeu.album(); await att(.3); await photo("t_album"); await jeu.defi_menu(); await att(.4); await photo("t_defi"); jeu._ferme_dessus()
	Profil.deck = [[1, ""], [2, "revenant"], [2, ""], [3, ""], [3, "costaud"], [3, ""]].map(func(q): return {"v": q[0], "t": q[1]}); Profil.deck_remp = "poete"; jeu.compose(); await att(.8); await photo("t_deck"); jeu.ecran.valide(); await att(1.4)
	var p: Partie = jeu.partie; p.rng.seed = 12; p.etape = 26; p.place = 34; p.vies = 2; p.objets = ["oeil", "croche", "craie"]; p.banc = ["poete", "jumelles", "prof", "alpiniste"]
	for c in p.equipe: c.v += 3
	p._visages(); p._lieu(); p.trace_routes(); jeu.route(5); await att(1.5); await photo("t_route"); p.routes = [{"mods": ["cinq", "banc", "basses", "copieur"], "chaud": false, "boss": "", "consigne": "combos", "prix": "remp"}, {"mods": ["cinq", "banc"], "chaud": true, "boss": "", "consigne": "trois", "prix": "remp"}]; jeu.route(); await att(1.0); await photo("t_route2"); jeu._prend_route(1); await att(2.4); await photo("t_intro"); jeu.ecran.saute_intro = true; await att(1.8); await libre(); await att(.4); await photo("t_match"); var f: EcranMatch = jeu.ecran; f._clic(f.main[2]); await att(.3); await photo("t_choisie"); f._clic(f.main[2]); f._change_banc(f.banc[2]); f.banc[2].survolee.emit(f.banc[2], true); await att(.3); await photo("t_banc"); f._bon_banc(); f._info("")
	for i in 3: var q: Array = p.solution[i]; for c in f.main: if is_same(c.data, q[0]): f.jouer(c, q[1]); await att(.7); await libre(); break
	await att(.4); await photo("t_apres"); p.stats.record = 400; p.choix = [{"t": "joueur", "v": 6, "tal": "revenant", "n": 1}, {"t": "remp", "id": "fusee"}, {"t": "objet", "id": "craie"}, {"t": "don", "id": "escalier"}, {"t": "talent", "id": "ailes"}]; jeu.choix(true, true); await att(1.6); await photo("t_choix"); jeu.partie.mode = "ascension"; jeu.partie.echelon = 5; jeu.echelle(true); await att(.6); await photo("t_echelle"); jeu.fin_course(false, true); await att(.4); await photo("t_fin")
func tetes_vue() -> void:
	Profil.lecons = range(20); var p := Partie.new(); p.commencer(3); p.echelon = 9; p.equipe = [3, 3, 3, 3, 5, 5].map(func(x): return {"v": x, "t": ""}); p.banc = ["poete", "jumelles", "prof", "alpiniste"]; p._visages(); p.preparer(); jeu.partie = p; jeu.match_(); await att(1.4); await photo("v_intro"); jeu.ecran.saute_intro = true; await att(2); await libre(); await att(.4); await photo("v_match"); var f: EcranMatch = jeu.ecran; f._bon_banc()
	for q in p.solution.slice(0, 4): for c in f.main: if is_same(c.data, q[0]): f.jouer(c, q[1]); await att(.7); await libre(); break
	await att(.4); await photo("v_apres"); jeu.album(); await att(.4); await photo("v_album")
## les deux leçons d'effectif réduit et le deck, sans rien d'autre
func reduits_vue() -> void:
	for i in [18, 19]: jeu.lecon(i); await att(2.0); await libre(); await att(.3); await photo("l%d" % (i+1))
	Profil.records.sommet = 1; Profil.debloques = Donnees.ORDRE.slice(0, 30); jeu.compose(); await att(.8); await photo("deck")
## le code de progression : aller, retour, codes abîmés
func transfert() -> void:
	var vieux := {}; var sauve := OS.get_environment("SAUVE")
	if sauve: Profil.importe(Partie._ent(JSON.parse_string(FileAccess.get_file_as_string(sauve))))
	else: Profil.lecons = [0, 1]; Profil.records.place = 60; Profil.album.joueurs = [100, 403]
	if "/scratchpad/" in OS.get_environment("XDG_DATA_HOME"): Profil.ephemere = false; print("écriture réelle dans un dossier d'essai")
	vieux = Profil.tout().duplicate(true); var c: String = Profil.code(); print("longueur du code ", c.length()); var d: Dictionary = Profil.lit_code(c); vieux.erase("opt"); dit("aller-retour identique", JSON.stringify(d) == JSON.stringify(Partie._ent(JSON.parse_string(JSON.stringify(vieux)))))
	var coupe := ""; for i in range(0, c.length(), 70): coupe += c.substr(i, 70)+"\n "
	dit("code coupé en lignes, avec du texte autour", Profil.lit_code("Voici mon code :\n"+coupe) == d and Profil.lit_code("coucou "+c+"\n\nEnvoyé") == d)
	var tous := true
	for i in 40: Profil.records.tir = i*37; var q: String = Profil.code(); tous = tous and Profil.lit_code("Tiens "+q+"Envoyé de mon téléphone").get("records", {}).get("tir", -1) == i*37
	Profil.records.tir = d.records.tir; dit("texte collé juste après le code, 40 longueurs", tous)
	var mauvais := ["", "bonjour", c.left(c.length()-30), c.left(40)+"A"+c.substr(41), Profil.MARQUE, Profil.MARQUE+"12345678-", c.replace(c.substr(30, 5), "")]
	for j in [JSON.stringify([1, 2]), JSON.stringify({"album": 3}), "pas du json", JSON.stringify({"album": {}, "records": {}, "defis": {}, "lecons": [], "deck": [], "deck_remp": "", "debloques": [], "a_montrer": []})]: var z := Marshalls.raw_to_base64(j.to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP)); mauvais.append(Profil.MARQUE+z.sha256_text().left(8)+"-"+z+"-FIN")
	dit("onze mauvais codes refusés", mauvais.size() == 11 and mauvais.all(func(m): return Profil.lit_code(m).is_empty()))
	Profil._remets({}); Profil.lecons = [0]; Profil.partie = null; Profil.course = null; Profil.debloques = []; Profil.defis = {}; Profil.deck = []; Profil.opt.musique = .3; jeu.menu(); await att(.5); jeu.reglages(); await att(.2); dit("bouton dans les réglages", clique(jeu.dessus, "Transférer")); await att(.2)
	if dos != "x": Profil.lecons = [0, 7]; clique(jeu.dessus, "Copier"); await att(.4); print("presse-papiers ", Profil.lit_code(DisplayServer.clipboard_get()).get("lecons")); Profil.lecons = [0]
	jeu.recois("n'importe quoi"); await att(.2); dit("mauvais code : rien ne change", Profil.lecons == [0] and not clique(jeu.dessus, "Oui"))
	jeu.recois(c); await att(.2); if dos != "x": await photo("tr_confirme")
	dit("Non : rien ne change", clique(jeu.dessus, "Non") and Profil.lecons == [0]); await att(.2); jeu.recois(c); await att(.2); dit("Oui : progression reçue", clique(jeu.dessus, "Oui")); await att(.3); var n: Dictionary = Profil.tout().duplicate(true); n.erase("opt"); dit("tout est arrivé, le son reste réglé pareil", JSON.stringify(n) == JSON.stringify(d) and Profil.opt.musique == .3)
	if dos != "x": await photo("tr_fait")
	if Profil.course: jeu._ferme_dessus(); await jeu._reprendre(Profil.course); await att(2.0); dit("la course reprend au même endroit", jeu.partie.etape == d.course.etape and jeu.partie.place == d.course.place and jeu.partie.equipe.size() == 6); print("course : ", jeu.partie.etape+1, "e match, ", jeu.partie.place, "e"); jeu.menu(); await att(.5)
	Profil.avant = null if not Profil.ephemere else Profil.avant; jeu.transfert(); await att(.2); dit("annuler", clique(jeu.dessus, "Annuler le dernier")); await att(.2); clique(jeu.dessus, "Oui"); await att(.3); dit("l'ancienne partie revient", Profil.lecons == [0] and Profil.debloques.is_empty()); jeu._ferme_dessus(); jeu.reglages(); await att(.2); if dos != "x": await photo("tr_reglages"); jeu.transfert(); await att(.2); await photo("tr_ecran")
## une carte « Double jeu » laisse un double en main : il doit disparaître quand on recommence
func doublure() -> void:
	Profil.lecons = range(20); var p := Partie.lecon({"equipe": [[2, "revenant"], 3, 5], "cible": 500}); p.mode = "ascension"; p.cible = 400; p.lucarne = 500; jeu.partie = p; jeu.match_(); await att(.8); jeu.ecran.saute_intro = true; await att(2.4); await libre(); var f: EcranMatch = jeu.ecran
	f.jouer(f.main[0], 1); await att(1.5); await libre(); dit("le double revient en main", p.main.size() == 3 and f.main.size() == 3); f.recommencer(); await att(2.0); await libre()
	dit("après un essai raté, écran et règles d'accord (%d et %d)" % [f.main.size(), p.main.size()], f.main.size() == p.main.size() and f.main.all(func(c): return p.main.any(func(q): return is_same(q, c.data)))); dit("les cartes affichées aussi", f.cartes.get_children().filter(func(c): return c is CarteUI and not c.is_queued_for_deletion()).size() == 3)
