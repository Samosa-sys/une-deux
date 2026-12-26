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
## meilleur coup immédiat, avec le risque
func coup() -> void:
	var e: EcranMatch = jeu.ecran; var p := e.p
	if e.main.size() != p.main.size(): print("MAIN FAUSSE écran ", e.main.size(), " règles ", p.main.size())
	if e.table.advs.size() != Array(p.s.adv).filter(func(v): return v > 0).size(): print("ADVERSAIRES FAUX écran ", e.table.advs.size())
	if fort: p.pv = 1
	var m: CarteUI = null; var ou := -1; var s: float = p.valeur() if p.chaine.size() else -1.0
	for c in e.main: for k in p.cases(): var x := p.apercu(c.data, k); var u: float = (x.valeur+4*Partie.zone(k)+x.mult*8)*(1-x.rouge/6.0); if u > s: s = u; m = c; ou = k
	if m == null or p.valeur() >= p.pv and p.chaine.size(): e.tirer()
	else: e.jouer(m, ou)
	await get_tree().process_frame; await libre()
func partie() -> void:
	Profil.opt.vitesse = 2.0; Engine.time_scale = float(args[2]) if args.size() > 2 else 6.0; Engine.max_fps = 0; var g := int(args[3]) if args.size() > 3 else 5; seed(g); fort = args.size() > 4; jeu.nouvelle(); jeu.partie.rng.seed = g; jeu.partie.preparer(); await att(1.5); var t0 := Time.get_ticks_msec()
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
			if not e.fait and p_ok(e): e._prend(e.p.choix[randi() % e.p.choix.size()]); await att(.3)
			if not e.fait: var cs := e.centre.find_children("*", "", true, false).filter(func(c): return c is CarteUI); cs[randi() % cs.size()].cliquee.emit(cs[0])
			await att(1.4)
		else: clique(jeu.ecran, "C'est parti") or clique(jeu.ecran, "Jouer"); await att(1.4)
	print("TEMPS ÉCOULÉ échelon ", jeu.partie.echelon+1)
func p_ok(e: EcranChoix) -> bool: return e.p.choix.size() > 0
# --- photos
func prepa(ech: int, manche: int, banc: Array, g := 7) -> void:
	Profil.tuto = 99; var p := Partie.new(); p.commencer(g); p.echelon = ech; p.manche = manche; p.banc = banc
	for i in ech: p.equipe.append({"v": mini(10, 6+i)})
	p.preparer(); jeu.partie = p; jeu.match_()
func menus() -> void:
	Profil.tuto = 99; Profil.records.tir = 248; Profil.records.echelon = 3; Profil.album.joueurs = range(1, 9); Profil.album.remp = ["supporter", "jumelles", "boulanger"]; Profil.album.gardiens = ["chat", "mur"]; jeu.menu(); await att(3.6); await photo("menu"); jeu.album("remp"); await att(.4); await photo("album"); jeu.album("joueurs"); await att(.4); await photo("album_j"); jeu.defi_menu(); await att(.3); await photo("defi"); jeu.regles(); await att(.3); await photo("regles"); jeu._ferme_dessus()
func match_vue() -> void:
	var e := int(args[4]); prepa(e, int(args[5]), ["supporter", "magicien", "jumelles", "kine"].slice(0, mini(4, e)), 7+e); await att(1.0); await photo("m%d_intro" % e); await att(1.8); await libre(); await att(.4); var f := jeu.ecran as EcranMatch; await photo("m%d_debut" % e)
	f._clic(f.main[1]); await att(.25); await photo("m%d_choix" % e); f.jouer(f.main[1], f.p.cases()[0]); await att(.4); await libre()
	f._clic(f.main[2]); f.cible = f.p.cases()[0]; await att(.25); await photo("m%d_verdict" % e); var ok := false
	for n in 3:
		for c in f.main:
			if f.p.chaine.is_empty(): break
			for k in f.p.cases():
				var x := f.p.apercu(c.data, k)
				if x.rouge >= 1 and not ok: ok = true; f.p.kine = true; f.jouer(c, k); await att(.75); await photo("m%d_de" % e); await att(.55); await photo("m%d_de2" % e); await libre(); break
			if ok: break
		if ok: break
		await coup()
	await att(.2); await photo("m%d_apres" % e); f.tirer(); await att(.95); await photo("m%d_tir" % e)
func choix_vue() -> void:
	var p := Partie.new(); p.commencer(9); p.echelon = 2; p.banc = ["supporter", "jumelles"]; p.equipe.append({"v": 7}); p.actions = 1; p.stats.record = 188; p.stats.battus = 21; p.stats.des = 9; p.stats.des_ok = 6; jeu.partie = p; p.propose(); jeu.choix(188, 1); await att(1.2); await photo("choix"); jeu.ecran._cible({"t": "don", "id": "jumeau"}); await att(.3); await photo("cible"); jeu.echelle(false); await att(1.3); await photo("echelle"); p.pv = 34; jeu.fin(false); await att(.4); await photo("fin")
func tuto_vue() -> void:
	Profil.tuto = 0; jeu.nouvelle(); jeu.partie.rng.seed = 4; await att(3.2); await libre(); await att(.3); await photo("tuto1"); var f := jeu.ecran as EcranMatch
	for i in 3:
		await coup(); await att(.4); await photo("tuto%d" % (i+2))
func tacle_vue() -> void:
	prepa(1, 0, []); await att(2.6); await libre(); var f := jeu.ecran as EcranMatch
	for g in 40:
		for c in f.main: for k in f.p.cases():
			var x := f.p.apercu(c.data, k)
			if x.rouge >= 2 and f.p.chaine.size():
				for z in 200:
					f.p.rng.seed = z; var et := f.p.rng.state
					if f.p.rng.randi_range(1, 6) <= x.rouge: f.p.rng.state = et; break
				f.jouer(c, k); await att(1.0); await photo("t1"); await att(.55); await photo("t2"); await att(.3); await photo("t3"); await att(.5); await photo("t4"); return
		await coup()
func fps() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); prepa(5, 1, ["supporter"]); await att(3.5); await libre(); var f := jeu.ecran as EcranMatch; var n0 := Engine.get_frames_drawn(); var t0 := Time.get_ticks_msec(); var pire := 0.0
	while Time.get_ticks_msec()-t0 < 9000:
		if not f.occupe and not jeu.dessus and jeu.ecran == f: f.p.pv = 99999; f.p.actions = 3; coup()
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
	prepa(0, 0, []); await att(3.2); await libre(); await att(.4); var f := jeu.ecran as EcranMatch; f.p.pv = 9999; f.p.s.adv.fill(0); jeu.table.vide_adversaires(); f._maj(); print("taille ", f.size)
	var bon := true
	for k in 15: if jeu.table.case_sous(case(k)) != k: bon = false
	dit("chaque case répond sous le pointeur", bon)
	await clic_souris(centre(f.main[0]), case(1)); await att(.3); await libre(); dit("glisser pose la carte dans la case", f.p.chaine.size() == 1 and f.p.s.k == 1); await att(.4)
	await clic_souris(centre(f.main[0]), case(13)); await att(.4); dit("trop loin : la carte revient", f.p.chaine.size() == 1 and f.main.size() == 4 and f.main.all(func(c): return c.scale.x > .95))
	await clic_souris(centre(f.main[0])); dit("clic choisit la carte", f.sel == f.main[0] and f.verdicts.size() > 0); await clic_souris(case(4)); await att(.3); await libre(); dit("clic sur la case joue", f.p.s.k == 4); await att(.4)
	await touche(KEY_1); dit("touche 1 choisit", f.sel == f.main[0]); await touche(KEY_ESCAPE); dit("Échap lâche la carte", f.sel == null and jeu.dessus == null)
	var c0: CarteUI = f.main[0]; var c1: CarteUI = f.main[1]; f.jouer(c0, 7); f.jouer(c1, 10); await att(1.6); await libre(); dit("deux coups rapides s'enchaînent", f.p.chaine.size() == 4 and f.p.s.k == 10); await att(.3)
	await touche(KEY_ESCAPE); dit("Échap ouvre la pause", jeu.dessus != null); await touche(KEY_SPACE); await att(.2); dit("rien ne part pendant la pause", f.p.actions == 3); await touche(KEY_ESCAPE); dit("Échap ferme la pause", jeu.dessus == null)
	await clic_souris(centre(f.b_tir)); await att(.6); await libre(); dit("clic TIRER", f.p.actions == 2 and f.p.pv < 9999); await att(.6); dit("main refaite à 5", f.main.size() == 5 and f.p.main.size() == 5)
func reprise() -> void:
	Profil.tuto = 99; jeu.nouvelle(); await att(4.0); await libre(); var a := [jeu.partie.gardien, jeu.partie.pv_max]; await coup(); jeu.menu(); await att(.5); jeu._reprendre(); await att(4.0); await libre(); dit("match repris au coup d'envoi", jeu.ecran is EcranMatch and a == [jeu.partie.gardien, jeu.partie.pv_max] and jeu.partie.chaine.is_empty() and jeu.partie.actions == 3)
	fort = true; await coup(); await coup(); await att(4.0); dit("choix affiché", jeu.ecran is EcranChoix and jeu.partie.choix.size() >= 2); var n: int = jeu.partie.choix.size(); jeu.menu(); await att(.4); jeu._reprendre(); await att(1.2); dit("choix repris", jeu.ecran is EcranChoix and jeu.partie.choix.size() == n); var t: int = jeu.partie.equipe.size(); jeu.ecran._prend(jeu.partie.choix[0]); await att(3.0); dit("recrue dans l'équipe, match suivant", jeu.partie.equipe.size() == t+1 and jeu.partie.manche == 1 and jeu.ecran is EcranMatch)
	fort = false; var d := Profil.aujourdhui(0); jeu._lance_defi(d); await att(4.0); await libre()
	for i in 40: if not jeu.dessus and jeu.ecran is EcranMatch and not jeu.ecran.termine: await coup()
	await att(2.0); dit("défi noté", jeu.dessus != null and Profil.defis.get(d, 0) > 0); print("score du défi ", Profil.defis.get(d, 0), " ascension gardée ", Profil.partie != null)
