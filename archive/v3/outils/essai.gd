extends Node
## Joue au vrai jeu tout seul, par la vraie interface.
##   godot --headless outils/essai.tscn -- --test partie [vitesse] [graine] [fort]    une ascension entière
##   godot --headless outils/essai.tscn -- --test vues x souris|reprise               essais des commandes
##   bash outils/photos.sh dossier scenario                                           photos d'écran
var jeu: Node
var dos := ""
var args: PackedStringArray
var fort := false
func _ready() -> void:
	args = OS.get_cmdline_user_args(); DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	jeu = load("res://principal.tscn").instantiate(); add_child(jeu); await get_tree().process_frame
	if args[1] == "partie": await partie()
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
func coup() -> void:
	var e: EcranMatch = jeu.ecran; var p := e.p
	if e.main.size() != p.main.size(): print("MAIN FAUSSE écran ", e.main.size(), " règles ", p.main.size())
	for k in Partie.N: if (p.s.adv[k] > 0) != e.table.advs.has(k): print("ADVERSAIRE MAL PLACÉ case ", k); break
	n_essai += 1; var sur: bool = fort or n_essai % 7 != 0
	if p.peut_tirer() and (p.valeur() >= p.cible): e.tirer()
	elif p.bloque(): e.recommencer()
	else:
		var f := p.cherche(60, 1.0, p.s, p.main); var c = null; var k := -1
		if sur and f.s.size(): c = f.s[0][0]; k = f.s[0][1]
		else:
			for q in p.main: if p.cases(q).size(): c = q; k = p.cases(q)[randi() % p.cases(q).size()]; break
		for u in e.main: if is_same(u.data, c): e.jouer(u, k); break
	await get_tree().process_frame; await libre()
func partie() -> void:
	Profil.opt.vitesse = 2.0; Engine.time_scale = float(args[2]) if args.size() > 2 else 6.0; Engine.max_fps = 0; var g := int(args[3]) if args.size() > 3 else 5; seed(g); fort = args.size() > 4; Profil.lecons = [0]; await jeu.nouvelle(); jeu.partie.rng.seed = g; jeu.partie.preparer(); await att(1.5); var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec()-t0 < 45000:
		if jeu.dessus:
			if fort and jeu.partie.echelon >= 9: print("au-delà atteint"); return
			if not clique(jeu.dessus, "Continuer au-delà"): print("fin : échelon ", jeu.partie.echelon+1, " match ", jeu.partie.manche+1, " stats ", jeu.partie.stats, " banc ", jeu.partie.banc); return
			await att(1.2); continue
		if fort and jeu.partie.echelon >= 9: print("au-delà atteint, buts ", jeu.partie.stats.buts, " sommet ", Profil.records.sommet, " équipe ", jeu.partie.equipe.size(), " banc ", jeu.partie.banc.size(), " album ", Profil.nb_album(), "/", Profil.total_album()); return
		if jeu.ecran is EcranMatch:
			await libre()
			if jeu.ecran is EcranMatch and not jeu.ecran.occupe: await coup()
			else: await att(.2)
		elif jeu.ecran is EcranChoix:
			var e: EcranChoix = jeu.ecran
			if not e.fait and e.p.choix.size(): e._prend(e.p.choix[randi() % e.p.choix.size()]); await att(.3)
			if not e.fait: var cs := e.centre.find_children("*", "", true, false).filter(func(c): return c is CarteUI); cs[randi() % cs.size()].cliquee.emit(cs[0])
			for i in 400:
				if jeu.ecran != e: break
				await get_tree().process_frame
			await att(1.0)
		else: clique(jeu.ecran, "C'est parti") or clique(jeu.ecran, "Jouer"); await att(1.4)
	print("TEMPS ÉCOULÉ échelon ", jeu.partie.echelon+1)
func ecole() -> void:             # les onze leçons, avec le bouton « Montre-moi »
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
	Profil.lecons = range(4); Profil.records.tir = 248; Profil.records.echelon = 3; Profil.album.joueurs = range(1, 9); Profil.album.remp = ["supporter", "jumelles", "boulanger"]; Profil.album.gardiens = ["chat", "mur"]; jeu.menu(); await att(3.6); await photo("menu"); jeu.ecole(); await att(.4); await photo("ecole"); jeu.defi_menu(); await att(.5); await photo("defi"); jeu.regles(); await att(.3); await photo("regles"); jeu._ferme_dessus()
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
	prepa(2, 0, ["supporter"]); var p: Partie = jeu.partie; p.stats.record = 88; p.propose(true, true); jeu.choix(true, true); await att(1.3); await photo("choix"); jeu.ecran._cible({"t": "talent", "id": "ailes"}); await att(.3); await photo("cible"); jeu.match_(); await att(1.0); jeu.ecran.saute_intro = true; await att(2); await libre(); p.actions = 0; jeu.ecran.termine = true; jeu.fin(false); await att(.5); await photo("fin"); jeu._ferme_dessus(); jeu.ecran.vu.connect(func(): jeu.fin(false, true)); jeu.ecran.montre_solution(); await att(2.6); await photo("solution"); await att(6); await photo("solution_fin")
func lecons_vue() -> void:
	for i in [0, 3, 6, 7, 8, 9]: jeu.lecon(i); await att(2.2); await libre(); await att(.4); jeu.ecran.montre_moi(); await att(.3); await photo("l%d" % (i+1))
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
	jeu.menu(); await att(.5); jeu._reprendre(); await att(1.6); jeu.ecran.saute_intro = true; await att(2.5); await libre(); dit("même énigme, essais gardés", jeu.ecran is EcranMatch and a == [jeu.partie.gardien, jeu.partie.cible, jeu.partie.adv0] and jeu.partie.actions == 2)
	fort = true
	for i in 6: if jeu.ecran is EcranMatch and not jeu.ecran.termine: await coup()
	await att(4.0); dit("choix affiché", jeu.ecran is EcranChoix and jeu.partie.choix.size() >= 2); var n: int = jeu.partie.choix.size(); jeu.menu(); await att(.4); jeu._reprendre(); await att(1.2); dit("choix repris", jeu.ecran is EcranChoix and jeu.partie.choix.size() == n); var t: int = jeu.partie.equipe.size(); jeu.ecran._prend(jeu.partie.choix[0]); await att(4.0); dit("recrue dans l'équipe, match suivant", jeu.partie.equipe.size() == t+1 and jeu.partie.manche == 1 and jeu.ecran is EcranMatch)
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
