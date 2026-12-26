extends Node
## Chef d'orchestre : menu, échelons, match, mercato, album, défi, réglages, fin de partie.
var table: Table3D
var ui: CanvasLayer
var ecran: Control
var dessus: Control
var rideau: ColorRect
var partie: Partie
var jour := 0
var demo := false
var qualite := 0           # baisse toute seule si la machine peine
var lentes := 0
var repos := 3.0
var bloque := false        # fenêtre de résultat : il faut choisir un bouton
func _ready() -> void:
	table = Table3D.new(); add_child(table); ui = CanvasLayer.new(); add_child(ui); var r := Control.new(); ui.add_child(r); Ui.plein(r); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.set_meta("racine", r)
	rideau = ColorRect.new(); rideau.color = Color("0f1330"); rideau.mouse_filter = Control.MOUSE_FILTER_IGNORE; var c2 := CanvasLayer.new(); c2.layer = 5; add_child(c2); c2.add_child(rideau); Ui.plein(rideau); get_tree().set_auto_accept_quit(false); menu()
	create_tween().tween_property(rideau, "modulate:a", 0.0, .5)
func _notification(w: int) -> void: if w == NOTIFICATION_WM_CLOSE_REQUEST: Profil.sauver(); get_tree().quit()
func _process(d: float) -> void:
	repos -= d
	if repos > 0 or not get_window().has_focus(): return
	repos = 1.0; lentes = lentes+1 if Engine.get_frames_per_second() < 45 else 0
	if lentes >= 3 and qualite < 3: qualite += 1; lentes = 0; repos = 3.0; _qualite()
func _qualite() -> void:
	var v := get_viewport(); v.msaa_3d = Viewport.MSAA_2X if qualite == 0 else Viewport.MSAA_DISABLED; v.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED; v.scaling_3d_scale = [1.0, 1.0, .77, .77][qualite]; table.soleil.shadow_enabled = qualite < 3
func _racine() -> Control: return ui.get_meta("racine")
func _change(c: Control) -> void:
	if dessus: dessus.queue_free(); dessus = null
	if ecran: ecran.queue_free()
	ecran = c; _racine().add_child(c); Ui.plein(c)
func _fondu(f: Callable) -> void:
	rideau.mouse_filter = Control.MOUSE_FILTER_STOP; var t := create_tween(); t.tween_property(rideau, "modulate:a", 1.0, .18); await t.finished; f.call(); await get_tree().process_frame; await get_tree().process_frame; var u := create_tween(); u.tween_property(rideau, "modulate:a", 0.0, .25); rideau.mouse_filter = Control.MOUSE_FILTER_IGNORE
func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and e.physical_keycode == KEY_F11: plein_ecran(not Profil.opt.plein)
	elif e.pressed and e.physical_keycode == KEY_ESCAPE and dessus and not bloque: _ferme_dessus()
func plein_ecran(o: bool) -> void: Profil.opt.plein = o; DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if o else DisplayServer.WINDOW_MODE_WINDOWED); Profil.sauver()

# ---------------------------------------------------------------- menu
func menu() -> void:
	partie = null; Son.musique("menu"); Son.chaleur(0); var m := Control.new(); m.mouse_filter = Control.MOUSE_FILTER_IGNORE; _change(m); table.vit = .8; table.lieu(mini(7, Profil.records.echelon)); table.garde("", "Rosa"); _demo()
	var ombre := TextureRect.new(); var g := GradientTexture2D.new(); var gr := Gradient.new(); gr.colors = [Color(.06, .08, .2, .82), Color(.06, .08, .2, 0)]; g.gradient = gr; g.fill_to = Vector2(1, 0); ombre.texture = g; m.add_child(ombre); ombre.anchor_bottom = 1; ombre.offset_right = 860; ombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := Ui.image(load("res://assets/titre.png"), Vector2(720, 216)); m.add_child(t); t.position = Vector2(30, 34); t.pivot_offset = t.size/2; var w := t.create_tween().set_loops(); w.tween_property(t, "rotation", .012, 1.6).set_trans(Tween.TRANS_SINE); w.tween_property(t, "rotation", -.012, 1.6).set_trans(Tween.TRANS_SINE)
	var v := Ui.pile(true, 14); m.add_child(v); Ui.ancre(v, Vector2(0, .5), Vector2(72, -166), Vector2(430, 520)); var enc = Profil.partie
	if enc: var b := Ui.bouton("Continuer", Ui.OR, 36, Vector2(430, 92)); v.add_child(b); b.pressed.connect(func(): _reprendre())
	var b1 := Ui.bouton("Nouvelle ascension" if enc else "JOUER", Ui.OR if not enc else Color("35b06f"), 26 if enc else 44, Vector2(430, 66 if enc else 104)); v.add_child(b1); b1.pressed.connect(func(): (_confirme.bind("Recommencer à zéro ?", "L'ascension en cours sera perdue.", clubs) if enc else clubs).call())
	var b2 := Ui.bouton("Défi du jour", Color("8a5bd0"), 26, Vector2(430, 66), "defi"); v.add_child(b2); b2.pressed.connect(func(): jour = 0; defi_menu()); var b3 := Ui.bouton("Album   %d / %d" % [Profil.nb_album(), Profil.total_album()], Color("2f6fe0"), 26, Vector2(430, 66), "album"); v.add_child(b3); b3.pressed.connect(func(): album())
	var h := Ui.pile(false, 14); v.add_child(h); var b4 := Ui.bouton("Réglages", Color("35406b"), 22, Vector2(208, 60), "reglages"); h.add_child(b4); b4.pressed.connect(func(): reglages()); var b5 := Ui.bouton("Quitter", Color("35406b"), 22, Vector2(208, 60)); h.add_child(b5); b5.pressed.connect(func(): Profil.sauver(); get_tree().quit())
	var n := _barre_niveau(430); v.add_child(n)
	if Profil.records.tir > 0: var r := Ui.contour(Ui.label("Record au tir : %s" % Ui.nombre(Profil.records.tir), 26, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_RIGHT), 10); m.add_child(r); Ui.ancre(r, Vector2(1, 1), Vector2(-560, -58), Vector2(530, 40))
func _barre_niveau(l: float) -> Control:
	var v := Ui.pile(true, 5); var niv := Profil.niveau(); var fin: bool = niv >= Donnees.NIVEAUX.size(); var a: int = Donnees.NIVEAUX[niv-1]; var b: int = a+1 if fin else Donnees.NIVEAUX[niv]; v.add_child(Ui.contour(Ui.label("Club niveau %d" % niv, 20, Ui.CREME, "Black"), 6)); var p := ProgressBar.new(); p.show_percentage = false; p.custom_minimum_size = Vector2(l, 16); p.max_value = b-a; p.value = b-a if fin else Profil.buts-a; p.add_theme_stylebox_override("background", Ui.boite(Color("0c0e22"), 8)); p.add_theme_stylebox_override("fill", Ui.boite(Ui.OR, 8)); v.add_child(p)
	if not fin:
		var d := Donnees.debloques_au(niv+1); v.add_child(Ui.contour(Ui.label("Encore %d but%s%s" % [b-Profil.buts, "s" if b-Profil.buts > 1 else "", " : "+", ".join(d.slice(0, 2)) if d.size() else " pour le niveau suivant"], 16, Ui.CREME, "Bold"), 5))
	return v
## sur le menu, des joueurs se font des passes tout seuls
func _demo() -> void:
	if demo: return
	demo = true
	while ecran and partie == null and is_inside_tree():
		var moi := ecran; table.range_table(); await get_tree().create_timer(.6).timeout; var v := 3; var ok := true
		for i in 4:
			if ecran != moi or partie: ok = false; break
			v += randi_range(1, 2); var post := "D" if v < 5 else ("M" if v < 8 else "A"); var pool := range(24).filter(func(k): return Donnees.JOUEURS[k][0] == post); table.pose({"p": post, "v": v, "n": pool.pick_random(), "e": ""}, table.emplacement(v))
			if i == 0: await table.engage()
			else: await table.passe_vers(i, i+1)
			await get_tree().create_timer(.45).timeout
		if ok and ecran == moi and not partie: await table.tir(true, .4); table.celebre(); await get_tree().create_timer(2.2).timeout; table.replace_gardien()
		elif partie == null: await get_tree().create_timer(.3).timeout
	demo = false

# ---------------------------------------------------------------- fenêtres par-dessus
func _fenetre(titre: String, larg := 760.0) -> VBoxContainer:
	if dessus: dessus.queue_free()
	bloque = titre.begins_with("But") or " est battu" in titre or titre in ["Tu es au sommet !", "Fin de l'ascension", "Défi terminé", "Nouveau record !"]; dessus = Control.new(); _racine().add_child(dessus); Ui.plein(dessus); var f := ColorRect.new(); f.color = Color(.04, .05, .14, .72); dessus.add_child(f); Ui.plein(f); var c := CenterContainer.new(); dessus.add_child(c); Ui.plein(c); var p := Ui.panneau(Color("252b52"), 30, 34); p.custom_minimum_size.x = larg; c.add_child(p); var v := Ui.pile(true, 18); p.add_child(v); v.add_child(Ui.label(titre, 42, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER)); dessus.z_index = 80
	if ecran is EcranMatch: ecran.gele = true
	return v
func _ferme_dessus() -> void:
	if dessus: dessus.queue_free(); dessus = null
	if is_instance_valid(ecran) and ecran is EcranMatch: ecran.gele = false
func _rangee(v: Control) -> HBoxContainer: var h := Ui.pile(false, 18); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h); return h
func _confirme(titre: String, txt: String, oui: Callable) -> void:
	var v := _fenetre(titre); v.add_child(Ui.label(txt, 24, Ui.CREME, "SemiBold", HORIZONTAL_ALIGNMENT_CENTER)); var h := _rangee(v); var a := Ui.bouton("Non", Color("4a548a"), 26, Vector2(200, 70)); h.add_child(a); a.pressed.connect(_ferme_dessus); var b := Ui.bouton("Oui", Ui.ROUGE, 26, Vector2(200, 70)); h.add_child(b); b.pressed.connect(func(): _ferme_dessus(); oui.call())
func reglages(en_partie := false) -> void:
	var v := _fenetre("Pause" if en_partie else "Réglages")
	for k in [["musique", "Musique"], ["sons", "Bruitages"]]:
		var h := _rangee(v); var l := Ui.label(k[1], 26); l.custom_minimum_size.x = 220; h.add_child(l); var s := HSlider.new(); s.custom_minimum_size = Vector2(380, 40); s.max_value = 1; s.step = .05; s.value = Profil.opt[k[0]]; s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.add_theme_stylebox_override("slider", Ui.boite(Color("0c0e22"), 8)); s.add_theme_stylebox_override("grabber_area", Ui.boite(Ui.OR, 8)); s.add_theme_stylebox_override("grabber_area_highlight", Ui.boite(Ui.OR, 8)); (s.get_theme_stylebox("slider") as StyleBoxFlat).content_margin_top = 14; h.add_child(s); s.value_changed.connect(func(x): Profil.opt[k[0]] = x; Son.volumes(); Son.joue("passe", .6 if k[0] == "sons" else 0.0))
	var h2 := _rangee(v); var l2 := Ui.label("Vitesse", 26); l2.custom_minimum_size.x = 220; h2.add_child(l2)
	for x in [1.0, 1.5, 2.0]: var b := Ui.bouton("×%s" % str(x).replace(".0", "").replace(".", ","), Ui.OR if Profil.opt.vitesse == x else Color("4a548a"), 24, Vector2(116, 58)); h2.add_child(b); b.pressed.connect(func(): _vitesse(x); reglages(en_partie))
	for k in [["plein", "Plein écran (F11)"], ["doux", "Gardiens plus faibles"]]:
		var h := _rangee(v); var l := Ui.label(k[1], 26); l.custom_minimum_size.x = 380; h.add_child(l); var b := Ui.bouton("Oui" if Profil.opt[k[0]] else "Non", Color("35b06f") if Profil.opt[k[0]] else Color("4a548a"), 24, Vector2(220, 58)); h.add_child(b); b.pressed.connect(func(): _bascule(k[0]); reglages(en_partie))
	if Profil.opt.doux: v.add_child(Ui.label("Les prochains gardiens ont un tiers de force en moins.", 18, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	var f := _rangee(v)
	if en_partie: var q := Ui.bouton("Menu", Color("4a548a"), 26, Vector2(220, 74)); f.add_child(q); q.pressed.connect(func(): Profil.sauver(); _ferme_dessus(); _fondu(menu))
	else: var q := Ui.bouton("Revoir les leçons", Color("4a548a"), 22, Vector2(280, 74)); f.add_child(q); q.pressed.connect(func(): Profil.tuto = 0; Profil.sauver(); q.text = "C'est noté"; q.disabled = true)
	var o := Ui.bouton("Reprendre" if en_partie else "Fermer", Ui.OR, 28, Vector2(260, 74)); f.add_child(o); o.pressed.connect(func(): Profil.sauver(); _ferme_dessus())
	if en_partie: v.add_child(Ui.label("Un match quitté se rejoue depuis le coup d'envoi.", 17, Ui.GRIS.lightened(.3), "SemiBold", HORIZONTAL_ALIGNMENT_CENTER))
func _vitesse(x: float) -> void:
	Profil.opt.vitesse = x; table.vit = x
	if ecran is EcranMatch: ecran.vit = x
func _bascule(k: String) -> void:
	if k == "plein": plein_ecran(not Profil.opt.plein)
	else: Profil.opt[k] = not Profil.opt[k]
func album(page := "joueurs") -> void:
	var v := _fenetre("Album", 1400); var h := _rangee(v)
	for k in [["joueurs", "Joueurs", Donnees.JOUEURS.size()], ["remp", "Remplaçants", Donnees.REMP.size()], ["gardiens", "Gardiens", Donnees.GARDIENS.size()]]: var b := Ui.bouton("%s  %d/%d" % [k[1], Profil.album[k[0]].size(), k[2]], Ui.OR if k[0] == page else Color("4a548a"), 23, Vector2(300, 60)); h.add_child(b); b.pressed.connect(func(): album(k[0]))
	var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(1330, 520 if page != "gardiens" else 210); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc); var g := GridContainer.new(); g.columns = 9; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 14); sc.add_child(g); var info := Ui.label("Passe la souris sur une vignette", 21, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER); var ids: Array = range(24) if page == "joueurs" else (Donnees.REMP.keys() if page == "remp" else Donnees.GARDIENS.keys())
	for id in ids:
		var eu: bool = id in Profil.album[page]; var b := Control.new(); b.custom_minimum_size = CarteUI.T*.85; g.add_child(b); var c: CarteUI; var tx := ""
		if page == "joueurs": var j: Array = Donnees.JOUEURS[id]; c = CarteUI.joueur({"p": j[0], "v": j[1], "n": id, "e": ""}); c.dos = not eu; tx = "%s, %s" % [j[2], Donnees.POSTES[j[0]].to_lower()] if eu else "À découvrir"
		elif page == "remp": c = CarteUI.remp(id); c.inconnue = not eu; tx = (Donnees.REMP[id].nom+" : "+Donnees.texte_remp(id)) if eu else ("À recruter au mercato" if Donnees.REMP[id].niv <= Profil.niveau() else "Se débloque au niveau de club %d" % Donnees.REMP[id].niv)
		else:
			c = CarteUI.defense("vent"); c.visible = false; var q := Ui.panneau(Color("5b3a8c") if eu else Color("1b1f3b"), 16, 6); q.size = CarteUI.T*.85; q.mouse_filter = Control.MOUSE_FILTER_PASS; b.add_child(q); var qv := Ui.pile(true, 2); q.add_child(qv); qv.add_child(Ui.image(Ui.tete("b_"+id), Vector2(118, 138), Color.WHITE if eu else Color(0, 0, 0, .6))); qv.add_child(Ui.label(Donnees.GARDIENS[id].nom if eu else "?", 16, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER)); tx = Donnees.GARDIENS[id].nom+" : "+Donnees.GARDIENS[id].txt if eu else "À battre en grand match"; q.mouse_entered.connect(func(): info.text = tx)
		c.scale = Vector2(.85, .85); c.pivot_offset = Vector2.ZERO; b.add_child(c); c.survolee.connect(func(_c, oui): if oui: info.text = tx)
	v.add_child(info); var f := _rangee(v); var o := Ui.bouton("Fermer", Ui.OR, 26, Vector2(240, 66)); f.add_child(o); o.pressed.connect(_ferme_dessus)

# ---------------------------------------------------------------- ascension
func clubs() -> void:
	if Profil.niveau() < 2: nouvelle("quartier"); return
	var v := _fenetre("Choisis ton club", 900)
	for id in Donnees.CLUBS: var c: Dictionary = Donnees.CLUBS[id]; var ok: bool = c.niv <= Profil.niveau(); var b := Ui.bouton(c.nom+"\n"+(c.txt if ok else "Se débloque au niveau de club %d" % c.niv), Color("2f6fe0") if ok else Color("4a548a"), 23, Vector2(820, 96)); b.disabled = not ok; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(b); b.pressed.connect(func(): _ferme_dessus(); nouvelle(id))
	var f := _rangee(v); var o := Ui.bouton("Retour", Color("4a548a"), 24, Vector2(200, 62)); f.add_child(o); o.pressed.connect(_ferme_dessus)
func nouvelle(club: String) -> void:
	partie = Partie.new(); partie.doux = Profil.opt.doux; partie.commencer(club, 0, Profil.niveau()); Profil.records.parties += 1
	for b in partie.banc: Profil.colle("remp", b.id)
	_garder("echelle"); _fondu(func(): echelle(true))
func _garder(ou: String) -> void: var d := partie.vers_dict(); d["ou"] = ou; Profil.partie = d; Profil.sauver()
func _reprendre() -> void: partie = Partie.depuis(Profil.partie); var ou: String = Profil.partie.get("ou", "match"); _fondu({"mercato": mercato, "echelle": echelle.bind(true)}.get(ou, match_))
func match_() -> void:
	_garder("match"); var m := EcranMatch.new(); _change(m); m.pause.connect(func(): reglages(true)); m.fini.connect(_apres_match); m.ouvre(partie, table)
func _apres_match(gagne: bool) -> void:
	Profil.records.tir = maxi(Profil.records.tir, partie.stats.record)
	if partie.mode == "defi": _fin_defi(); return
	if not gagne: Profil.partie = null; Profil.sauver(); await get_tree().create_timer(.2).timeout; fin(false); return
	Profil.buts += 1; if partie.boss: Profil.colle("gardiens", partie.boss)
	var avant := Donnees.niveau(Profil.buts-1); var r := partie.recompense(); var boss := partie.boss; var sommet := partie.echelon == 7 and partie.manche == 2; partie.niveau_club = Profil.niveau(); var monte := partie.match_suivant(); Profil.records.echelon = maxi(Profil.records.echelon, partie.echelon); if sommet: Profil.records.sommet += 1
	_garder("mercato"); table.range_table(); var v := _fenetre("But !" if not boss else "%s est battu%s !" % [Donnees.GARDIENS[boss].nom, "e" if boss in ["pieuvre", "miroir"] else ""], 640)
	for l in [["Victoire", r.match], ["Actions gardées", r.actions], ["Épargne", r.epargne], ["La Présidente", r.remp]]:
		if l[1] <= 0: continue
		var h := _rangee(v); var a := Ui.label(l[0], 25, Ui.CREME, "Bold"); a.custom_minimum_size.x = 330; h.add_child(a); h.add_child(Ui.image(Ui.ico("piece"), Vector2(30, 30), Ui.OR)); var q := Ui.label("+%d" % l[1], 28, Ui.OR, "Black"); q.custom_minimum_size.x = 70; h.add_child(q); h.modulate.a = 0; var t := h.create_tween(); t.tween_interval(.16*v.get_child_count()); t.tween_callback(func(): Son.joue("piece", .7, 1+.08*l[1])); t.tween_property(h, "modulate:a", 1.0, .12)
	if Profil.niveau() > avant: Son.joue("echelon", .7); v.add_child(Ui.label("Club niveau %d !" % Profil.niveau(), 34, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(Ui.label("Débloqué : "+", ".join(Donnees.debloques_au(Profil.niveau())) if Donnees.debloques_au(Profil.niveau()).size() else "", 19, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	var f := _rangee(v); var b := Ui.bouton("Mercato" if not monte else "Monter !", Ui.OR, 32, Vector2(340, 84)); f.add_child(b); b.pressed.connect(func(): _ferme_dessus(); _fondu(fin.bind(true) if sommet else (echelle.bind(false) if monte else mercato)))
func mercato() -> void:
	_garder("mercato"); var m := EcranMercato.new(); _change(m); m.pause.connect(func(): _garder("mercato"); reglages(true)); m.suivant.connect(func(): _garder("match"); _fondu(match_)); m.ouvre(partie)
## l'échelle des huit terrains ; le ballon grimpe
func echelle(debut: bool) -> void:
	Son.musique("menu"); var c := Control.new(); _change(c); var f := ColorRect.new(); f.color = Color("1b1f3b"); c.add_child(f); Ui.plein(f); var sz := c.get_viewport_rect().size; var e := partie.echelon; var n := maxi(8, e+1); var pos := func(i: int) -> Vector2: return Vector2(sz.x*.5+sin(i*1.25)*sz.x*.17, sz.y-120-i*(sz.y-250)/(n-1.0))
	var tr := Line2D.new(); tr.width = 12; tr.default_color = Color(1, 1, 1, .14); c.add_child(tr)
	for i in n: tr.add_point(pos.call(i))
	for i in n:
		var d: Dictionary = Donnees.ECHELONS[mini(i, 7)]; var a: bool = i <= e; var p := Ui.panneau(Color(d.sol).darkened(.12) if a else Color("2b3158"), 20, 10); c.add_child(p); p.size = Vector2(330, 62); p.position = pos.call(i)-Vector2(165, 31); var l := Ui.label("%d. %s" % [i+1, d.nom if i < 8 else "Au-delà"], 23, Color.WHITE if a else Color(1, 1, 1, .4), "Black", HORIZONTAL_ALIGNMENT_CENTER); Ui.contour(l, 6, Color(0, 0, 0, .35)); p.add_child(l)
	var b := Ui.image(Ui.ico("ballon"), Vector2(64, 64)); c.add_child(b); var dec := Vector2(-225, -32); b.position = pos.call(e if debut else maxi(0, e-1))+dec; b.pivot_offset = Vector2(32, 32); var ti := Ui.label("L'ascension" if debut else "Échelon %d !" % (e+1), 58, Ui.OR, "Black"); c.add_child(ti); ti.position = Vector2(50, 36); var so := Ui.label("Trois matchs par échelon.\nLe troisième est un grand match." if debut else (Donnees.ECHELONS[e].nom if e < 8 else "Plus personne n'est monté si haut"), 25, Ui.CREME, "Bold"); c.add_child(so); so.position = Vector2(54, 116)
	var bt := Ui.bouton("C'est parti !" if debut else "Mercato", Ui.OR, 34, Vector2(330, 88)); c.add_child(bt); Ui.ancre(bt, Vector2(1, 1), Vector2(-370, -124), Vector2(330, 88)); bt.pressed.connect(func(): _fondu(match_ if debut else mercato))
	if not debut: Son.joue("echelon", .9); var t := b.create_tween(); t.tween_interval(.35); t.tween_property(b, "position", pos.call(e)+dec, .7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(b, "rotation", TAU*2, .7).set_ease(Tween.EASE_OUT)
func fin(victoire: bool) -> void:
	Son.musique("menu"); Son.joue("echelon" if victoire else "perdu", .8); var s: Dictionary = partie.stats; var v := _fenetre("Tu es au sommet !" if victoire else "Fin de l'ascension", 820); if victoire: v.add_child(Ui.label("Huit échelons, vingt-quatre buts. Chapeau.", 24, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	else: v.add_child(Ui.label("Échelon %d, match %d. Il manquait %s points." % [partie.echelon+1, partie.manche+1, Ui.nombre(partie.pv)], 24, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	var g := GridContainer.new(); g.columns = 3; g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; g.add_theme_constant_override("h_separation", 16); g.add_theme_constant_override("v_separation", 16); v.add_child(g)
	for k in [["Meilleur tir", Ui.nombre(s.record)], ["Buts", str(s.buts)], ["Plus longue action", "%d cartes" % s.chaine], ["Une-deux", str(s.unedeux)], ["Ballons perdus", str(s.tacles)], ["Total des points", Ui.nombre(s.total)]]: var q := Ui.panneau(Color("1b1f3b"), 16, 12); q.custom_minimum_size = Vector2(230, 92); g.add_child(q); var w := Ui.pile(true, 0); w.alignment = BoxContainer.ALIGNMENT_CENTER; q.add_child(w); w.add_child(Ui.label(k[1], 32, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); w.add_child(Ui.label(k[0], 16, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	if s.record >= Profil.records.tir and s.record > 0: v.add_child(Ui.label("Nouveau record au tir !", 26, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER))
	var n := _barre_niveau(700); n.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(n); var f := _rangee(v); var a := Ui.bouton("Menu", Color("4a548a"), 26, Vector2(200, 78)); f.add_child(a); a.pressed.connect(func(): _ferme_dessus(); _fondu(menu)); var b := Ui.bouton("Continuer au-delà" if victoire else "Rejouer", Ui.OR, 30, Vector2(360, 78)); f.add_child(b); var cl := partie.club; b.pressed.connect(func(): _ferme_dessus(); (_fondu.bind(echelle.bind(false)) if victoire else nouvelle.bind(cl)).call()); Profil.sauver()

# ---------------------------------------------------------------- défi du jour
func defi_menu() -> void:
	var d := Profil.aujourdhui(jour); var q := Partie.defi(d); var v := _fenetre("Défi du jour", 820); var h := _rangee(v); var g := Ui.bouton("", Color("4a548a"), 24, Vector2(64, 60), "gauche"); h.add_child(g); g.disabled = jour <= -30; g.pressed.connect(func(): jour -= 1; defi_menu()); var m := d.split("-"); var l := Ui.label("Aujourd'hui" if jour == 0 else "%d %s" % [int(m[2]), ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"][int(m[1])-1]], 30, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER); l.custom_minimum_size.x = 340; h.add_child(l); var r := Ui.bouton("", Color("4a548a"), 24, Vector2(64, 60), "droite"); r.disabled = jour >= 0; h.add_child(r); r.pressed.connect(func(): jour += 1; defi_menu())
	v.add_child(Ui.label("5 actions, 3 remplaçants imposés.\nMarque le plus de points possible, autant de fois que tu veux.", 22, Ui.CREME, "SemiBold", HORIZONTAL_ALIGNMENT_CENTER)); var c := _rangee(v)
	for b in q.banc: var w := Ui.pile(true, 6); c.add_child(w); var k := CarteUI.remp(b.id, b.n); k.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; w.add_child(k); var t := Ui.label(Donnees.texte_remp(b.id, b.n), 16, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); t.autowrap_mode = TextServer.AUTOWRAP_WORD; t.custom_minimum_size = Vector2(210, 62); w.add_child(t)
	v.add_child(Ui.label("Ton record : %s" % Ui.nombre(Profil.defis[d]) if Profil.defis.has(d) else "Pas encore joué", 28, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); var f := _rangee(v); var a := Ui.bouton("Retour", Color("4a548a"), 24, Vector2(200, 76)); f.add_child(a); a.pressed.connect(_ferme_dessus); var o := Ui.bouton("Jouer", Ui.OR, 32, Vector2(300, 76)); f.add_child(o); o.pressed.connect(func(): _ferme_dessus(); _lance_defi(d))
func _lance_defi(d: String) -> void: partie = Partie.defi(d); partie.set_meta("jour", d); _fondu(func(): var m := EcranMatch.new(); _change(m); m.pause.connect(func(): reglages(true)); m.fini.connect(_apres_match); m.ouvre(partie, table))
func _fin_defi() -> void:
	var d: String = partie.get_meta("jour"); var av: int = Profil.defis.get(d, 0); var s := partie.pv; if s > av: Profil.defis[d] = s
	Profil.sauver(); Son.joue("echelon" if s > av else "faute", .8); var v := _fenetre("Nouveau record !" if s > av else "Défi terminé", 700); v.add_child(Ui.label(Ui.nombre(s), 96, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(Ui.label("points" if s > av else "Ton record : %s" % Ui.nombre(av), 24, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(Ui.label("Meilleur tir : %s" % Ui.nombre(partie.stats.record), 24, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var f := _rangee(v); var a := Ui.bouton("Menu", Color("4a548a"), 26, Vector2(200, 78)); f.add_child(a); a.pressed.connect(func(): _ferme_dessus(); _fondu(menu)); var b := Ui.bouton("Encore !", Ui.OR, 32, Vector2(300, 78)); f.add_child(b); b.pressed.connect(func(): _ferme_dessus(); _lance_defi(d))
