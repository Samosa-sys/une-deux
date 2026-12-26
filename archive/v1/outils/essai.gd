extends Node
## Joue au vrai jeu tout seul, par la vraie interface.
##   godot outils/essai.tscn -- --test partie [vitesse] [graine]     une ascension entière
##   godot outils/essai.tscn -- --test vues dossier scenario         des photos d'écran
var jeu: Node
var dos := ""
var args: PackedStringArray
func _ready() -> void:
	args = OS.get_cmdline_user_args(); DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	jeu = load("res://principal.tscn").instantiate(); add_child(jeu); await get_tree().process_frame
	if args[1] == "partie": await partie()
	else: dos = args[2]; await call(args[3])
	print("FIN "+args[1]); get_tree().quit()
func att(s: float) -> void: await get_tree().create_timer(s).timeout
func photo(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dos+"/"+n+".png"); print("photo ", n)
func libre() -> void:
	for i in 4000:
		if not is_instance_valid(jeu.ecran) or not jeu.ecran is EcranMatch or not jeu.ecran.occupe or jeu.dessus: return
		await get_tree().process_frame
var fort := false
func coup() -> void:        # un coup de robot raisonnable, par l'interface
	var e: EcranMatch = jeu.ecran; var p := e.p
	if e.main.size() != p.main.size() or p.main.size() != p.taille_main(): print("MAIN FAUSSE écran ", e.main.size(), " règles ", p.main.size(), " voulu ", p.taille_main(), " pioche ", p.pioche.size(), " chaîne ", p.chaine.size())
	if fort: p.pv = 1
	if p.chaine.size() and (p.valeur() >= p.pv or (p.risque() > .1 and p.chaine.size() >= 5 and p.chaine[-1].p == "A")) or p.main.is_empty(): e.tirer(); await libre(); return
	var m: CarteUI = null; var s := -1.0
	for c in e.main:
		var a := p.apercu(c.data); var k: float = (100.0-c.data.v) if p.chaine.is_empty() else {"unedeux": 60, "avant": 50, "retrait": 1}[a.g]-c.data.v*.8
		if k > s: s = k; m = c
	if p.chaine.size() and p.apercu(m.data).g == "retrait": e.tirer()
	else: e.jouer(m)
	await get_tree().process_frame; await libre()
func boutons(n: Node, t: String) -> Array: return n.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and not b.disabled and b.text.begins_with(t))
func clique(n: Node, t: String) -> bool:
	var l := boutons(n, t)
	if l.size(): l[0].pressed.emit()
	return l.size() > 0
func partie() -> void:
	Profil.opt.vitesse = 2.0; Engine.time_scale = float(args[2]) if args.size() > 2 else 6.0; Engine.max_fps = 0; Profil.tuto = 0; var g := int(args[3]) if args.size() > 3 else 5; seed(g); fort = args.size() > 4 and args[4] == "fort"; jeu.nouvelle(args[5] if args.size() > 5 else "quartier"); jeu.partie.rng.seed = g; await att(1.5); var matchs := 0; var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec()-t0 < 48000:
		if jeu.dessus:
			var ok := false
			for t in ["Mercato", "Monter", "Continuer au-delà"]:
				if not ok: ok = clique(jeu.dessus, t)
			if not ok: print("fin de partie : échelon ", jeu.partie.echelon+1, " match ", jeu.partie.manche+1, " record ", jeu.partie.stats.record, " matchs ", matchs, " banc ", jeu.partie.banc.map(func(b): return b.id)); return
			if fort and jeu.partie.echelon >= 9: print("au-delà atteint, échelon ", jeu.partie.echelon+1, " buts ", jeu.partie.stats.buts, " sommet ", Profil.records.sommet, " niveau ", Profil.niveau(), " album ", Profil.nb_album()); return
			await att(1.2); continue
		if jeu.ecran is EcranMatch:
			await libre()
			if jeu.dessus: matchs += 1; continue
			if jeu.ecran is EcranMatch and not jeu.ecran.occupe: await coup()
			else: await att(.2)
			continue
		if jeu.ecran is EcranMercato:
			var e: EcranMercato = jeu.ecran
			for k in 5:
				if e.voile.visible:
					await att(1.2); var cs: Array = e.voile.find_children("*", "", true, false).filter(func(c): return c is CarteUI)
					if boutons(e.voile, "Valider").size(): clique(e.voile, "Valider"); await att(.2); continue
					cs[randi() % cs.size()].cliquee.emit(cs[0]); await att(.2); continue
				if not (clique(e, "Acheter") or clique(e, "Ouvrir")): break
				await att(.3)
			for k in 6:
				if not e.voile.visible: break
				await att(1.0)
				if clique(e.voile, "Valider"): continue
				var cs: Array = e.voile.find_children("*", "", true, false).filter(func(c): return c is CarteUI); var c: CarteUI = cs[randi() % cs.size()]; c.cliquee.emit(c); await att(.3)
			clique(e, "JOUER"); await att(1.2); continue
		if not clique(jeu.ecran, "C'est parti"): clique(jeu.ecran, "Mercato")
		await att(1.2)
	print("TEMPS ÉCOULÉ échelon ", jeu.partie.echelon+1)
# --- photos
func menus() -> void:
	Profil.tuto = 99; Profil.records.tir = 1248; Profil.album.joueurs = range(24); Profil.album.remp = ["dix", "jumelles", "boulanger", "coach", "poete"]; Profil.album.gardiens = ["chat", "mur"]; Profil.buts = 5; jeu.menu(); await att(3.4); await photo("menu"); jeu.album("remp"); await att(.4); await photo("album"); jeu.album("gardiens"); await att(.4); await photo("album_g"); jeu.reglages(); await att(.3); await photo("reglages"); jeu.defi_menu(); await att(.3); await photo("defi"); jeu.clubs(); await att(.3); await photo("clubs"); jeu._ferme_dessus()
func prepa(ech: int, manche: int, banc: Array, g := 7) -> void:
	Profil.tuto = 99; var p := Partie.new(); p.commencer("quartier", g, 5); p.echelon = ech; p.manche = manche; p.preparer()
	for id in banc: p.banc.append({"id": id, "n": Donnees.REMP[id].get("dep", 0)})
	jeu.partie = p; jeu.match_()
func match_vue() -> void:
	var e := int(args[4]); prepa(e, int(args[5]), ["dix", "boulanger", "jumelles", "voyante"].slice(0, 1+e % 4)); await att(1.0); await photo("m%d_intro" % e); await att(1.6); await libre(); var f := jeu.ecran as EcranMatch; await photo("m%d_debut" % e)
	for i in 3: f.jouer(f.main[0]); await att(.3); await libre()
	if f.main.size() > 3: f.main[3].survolee.emit(f.main[3], true)
	await att(.2); await photo("m%d_action" % e); f._info("")
	for i in 2: f.jouer(f.main[mini(2, f.main.size()-1)]); await att(.35); await photo("m%d_passe" % e); await libre()
	f.tirer(); await att(.75); await photo("m%d_tir" % e); await att(.4); await photo("m%d_tir2" % e)
func but_vue() -> void:
	prepa(0, 0, ["legende"]); await att(2.6); await libre(); var f := jeu.ecran as EcranMatch
	for i in 3: f.jouer(f.main[-1] if i == 2 else f.main[0]); await att(.3); await libre()
	f.p.pv = 10; f.tirer(); await att(1.5); await photo("but"); await att(2.2); await photo("gain")
func mercato_vue() -> void:
	var p := Partie.new(); Profil.tuto = 99; p.commencer("quartier", 21, 5); p.manche = 1; p.pieces = 14; for id in ["dix", "boulanger", "magicien"]: p.banc.append({"id": id, "n": Donnees.REMP[id].get("dep", 0)})
	p.match_suivant(); jeu.partie = p; jeu.mercato(); await att(.7); await photo("mercato"); var e := jeu.ecran as EcranMercato; e._ouvrir(1, "entrainement"); await att(1.3); await photo("pochette"); e._entrainer("muscu"); await att(.3); await photo("equipe"); e._ferme(); p.echelon = 3; jeu.echelle(false); await att(1.4); await photo("echelle"); p.stats.record = 640; p.pv = 85; jeu.fin(false); await att(.4); await photo("fin")
func tuto_vue() -> void:
	Profil.tuto = 0; jeu.nouvelle("quartier"); await att(1.0); jeu.match_(); await att(2.4); await libre(); await att(.3); await photo("tuto1"); var f := jeu.ecran as EcranMatch
	for i in 3: f.jouer(f.main[mini(i, f.main.size()-1)]); await att(.3); await libre(); await att(.4); await photo("tuto%d" % (i+2))

# --- interactions
func clic_souris(p: Vector2, vers = null) -> void:
	var ech := get_viewport().get_screen_transform(); var ev := func(e: InputEventMouse, q: Vector2): e.position = ech*q; e.global_position = e.position; Input.parse_input_event(e); Input.flush_buffered_events()
	ev.call(InputEventMouseMotion.new(), p); await get_tree().process_frame; var b := InputEventMouseButton.new(); b.button_index = MOUSE_BUTTON_LEFT; b.pressed = true; b.button_mask = MOUSE_BUTTON_MASK_LEFT; ev.call(b, p); await get_tree().process_frame
	if vers != null:
		for i in 6: var m := InputEventMouseMotion.new(); m.button_mask = MOUSE_BUTTON_MASK_LEFT; ev.call(m, p.lerp(vers, (i+1)/6.0)); await get_tree().process_frame
	var r := InputEventMouseButton.new(); r.button_index = MOUSE_BUTTON_LEFT; ev.call(r, vers if vers != null else p); await get_tree().process_frame
func touche(k: int) -> void:
	for a in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = a; Input.parse_input_event(e); Input.flush_buffered_events(); await get_tree().process_frame
func dit(n: String, ok: bool) -> void: print("BON   " if ok else "RATÉ  ", n)
func centre(c: Control) -> Vector2: return c.get_global_transform()*(c.size/2)
func souris() -> void:
	prepa(0, 0, []); await att(3.0); await libre(); var f := jeu.ecran as EcranMatch; f.p.pv = 9999; f.p.defense = ["vent", "vent", "vent", "vent", "vent", "vent", "vent", "vent", "vent", "vent"]
	await clic_souris(centre(f.main[0])); await att(.2); await libre(); dit("clic pose une carte", f.p.chaine.size() == 1); await att(.4)
	var i := f.main.size()-1; await clic_souris(centre(f.main[i]), Vector2(800, 380)); await att(.2); await libre(); dit("glisser pose une carte", f.p.chaine.size() == 2); print("chaîne ", f.p.chaine.size(), " souris ", f.get_global_mouse_position(), " taille ", f.size, " cartes ", f.main.map(func(c): return c.position)); await att(.4)
	await clic_souris(centre(f.main[2]), centre(f.main[2])+Vector2(60, -20)); await att(.4); dit("petit glisser ne pose rien", f.p.chaine.size() == 2)
	await touche(KEY_1); await att(.2); await libre(); dit("touche 1 pose une carte", f.p.chaine.size() == 3); await att(.4)
	await clic_souris(centre(f.b_change)); dit("bouton Changer", f.mode_change); await clic_souris(centre(f.main[1])); await clic_souris(centre(f.main[3])); dit("deux cartes choisies", f.main.filter(func(c): return c.choisie).size() == 2); await touche(KEY_SPACE); await att(.3); await libre(); print("changements ", f.p.changements, " main ", f.main.size(), " chaîne ", f.p.chaine.size()); dit("changement fait, main pleine", f.p.changements == 2 and f.main.size() == 5 and f.p.chaine.size() == 3); await att(.4)
	await touche(KEY_C); await touche(KEY_ESCAPE); dit("Échap annule Changer", not f.mode_change and not jeu.dessus); await clic_souris(centre(f.b_tir)); await att(.4); await libre(); dit("clic TIRER", f.p.actions == 3 and f.p.pv < 9999); await att(.5)
	await touche(KEY_ESCAPE); dit("Échap ouvre la pause", jeu.dessus != null); await touche(KEY_1); await att(.3); dit("rien ne se pose pendant la pause", f.p.chaine.is_empty()); await touche(KEY_ESCAPE); dit("Échap ferme la pause", jeu.dessus == null)
func reprise() -> void:
	Profil.tuto = 99; jeu.nouvelle("quartier"); await att(1.0); jeu.match_(); await att(3.0); await libre(); jeu.ecran.jouer(jeu.ecran.main[0]); await att(.5); await libre(); var a := [jeu.partie.gardien, jeu.partie.pv_max]; jeu._fondu(jeu.menu); await att(1.5); jeu._reprendre(); await att(3.5); await libre(); dit("match repris", jeu.ecran is EcranMatch and a == [jeu.partie.gardien, jeu.partie.pv_max] and jeu.partie.chaine.is_empty())
	var f := jeu.ecran as EcranMatch; f.jouer(f.main[0]); await att(.5); await libre(); f.p.pv = 1; f.tirer(); await att(4.0); dit("récompense affichée", jeu.dessus != null); clique(jeu.dessus, "Mercato"); await att(1.0); dit("mercato ouvert", jeu.ecran is EcranMercato); var pi: int = jeu.partie.pieces; var rq: Array = jeu.partie.boutique.remp.duplicate(); jeu.menu(); await att(.5); jeu._reprendre(); await att(1.0); dit("mercato repris à l'identique", jeu.ecran is EcranMercato and jeu.partie.pieces == pi and jeu.partie.boutique.remp == rq)
	jeu.menu(); await att(.3); var d := Profil.aujourdhui(0); jeu._lance_defi(d); await att(3.5); await libre(); var n := 0
	while not jeu.dessus and n < 40:
		if jeu.ecran.occupe: await att(.2); continue
		n += 1; await coup()
	await att(.5); dit("défi terminé et noté", jeu.dessus != null and Profil.defis.get(d, 0) > 0); print("score du défi ", Profil.defis.get(d, 0), ", ascension gardée ", Profil.partie != null)
func fps() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); prepa(5, 2, ["dix", "boulanger", "jumelles", "kine"]); await att(3.5); await libre(); var f := jeu.ecran as EcranMatch; var n0 := Engine.get_frames_drawn(); var t0 := Time.get_ticks_msec(); var pire := 0.0
	while Time.get_ticks_msec()-t0 < 9000:
		if not f.occupe and not jeu.dessus: f.p.pv = 99999; coup()
		var a := Time.get_ticks_usec(); await get_tree().process_frame; pire = maxf(pire, (Time.get_ticks_usec()-a)/1000.0)
	print("photo images par seconde ", (Engine.get_frames_drawn()-n0)*1000/(Time.get_ticks_msec()-t0), " pire image ", snappedf(pire, .1), " ms")
func tacle_vue() -> void:
	prepa(3, 0, ["dix", "kine"]); await att(2.6); await libre(); var f := jeu.ecran as EcranMatch; f.p.kine_dispo = false
	for i in 3:
		f.p.defense = ["vent", "vent", "tacle" if i == 2 else "vent"]; f.jouer(f.main[0]); await att(.3)
		if i < 2: await libre()
	await att(.55); await photo("tacle1"); await att(.25); await photo("tacle2"); await att(.5); await photo("tacle3")
func cout() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var mes := func(n: String) -> void:
		for i in 15: await get_tree().process_frame
		var a := Engine.get_frames_drawn(); var t := Time.get_ticks_usec(); await att(.9); var d := (Time.get_ticks_usec()-t)/1000.0/(Engine.get_frames_drawn()-a); print("photo ", n, " ", snappedf(d, .1), " ms, appels ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), ", triangles ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), ", script ", snappedf(Performance.get_monitor(Performance.TIME_PROCESS)*1000, .1))
	for e in [0, 5]: prepa(e, 0, ["dix", "boulanger"]); await att(2.8); await mes.call("terrain %d" % (e+1))
	var t: Table3D = jeu.table; jeu.ecran.visible = false; await mes.call("sans interface"); jeu.ecran.visible = true
	t.decor.visible = false; await mes.call("sans décor"); t.decor.visible = true; t.soleil.shadow_enabled = false; await mes.call("sans ombres"); t.soleil.shadow_enabled = true; get_viewport().msaa_3d = Viewport.MSAA_DISABLED; await mes.call("sans anticrénelage"); t.visible = false; await mes.call("sans 3D")
