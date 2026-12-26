extends Node
## Chef d'orchestre : menu, échelons, match, récompense, album, défi, réglages, fin de partie.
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
	rideau = ColorRect.new(); rideau.color = Color("0f1330"); rideau.mouse_filter = Control.MOUSE_FILTER_IGNORE; var c2 := CanvasLayer.new(); c2.layer = 5; add_child(c2); c2.add_child(rideau); Ui.plein(rideau); get_tree().set_auto_accept_quit(false); get_tree().quit_on_go_back = false
	if Ui.tactile: Partie.essais_gen = 7; _marges(); get_window().size_changed.connect(_marges); qualite = 1; _qualite(); Engine.max_fps = 60; DisplayServer.screen_set_keep_on(true)
	menu()
	create_tween().tween_property(rideau, "modulate:a", 0.0, .5)
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_CLOSE_REQUEST: Profil.sauver(); get_tree().quit()
	elif w == NOTIFICATION_APPLICATION_PAUSED: Profil.sauver()          # le téléphone peut fermer le jeu sans prévenir
	elif w == NOTIFICATION_WM_GO_BACK_REQUEST: _arriere()
## le bouton retour du téléphone : ferme la fenêtre, sinon pause, sinon menu, sinon on quitte
func _arriere() -> void:
	if calcul or rideau.modulate.a > .5: return
	if dessus:
		if not bloque: _ferme_dessus()
	elif ecran is EcranMatch or ecran is EcranChoix or ecran is EcranRoute: reglages(true)
	elif ecran is EcranDeck: _fondu(menu)
	elif partie: Profil.sauver(); _fondu(menu)
	else: Profil.sauver(); get_tree().quit()
## l'encoche et les coins arrondis : la même marge des deux côtés, pour que tout reste centré
func _marges() -> void:
	if not Ui.tactile: return
	var z := DisplayServer.get_display_safe_area(); var e := DisplayServer.window_get_size(); var m := 0.0
	if z.size.x > 0 and e.x > 0 and e.x > e.y: m = maxf(z.position.x, e.x-z.end.x)*get_viewport().get_visible_rect().size.x/e.x
	m = clampf(m, 14, 150); Ui.marge = m; _racine().offset_left = m; _racine().offset_right = -m
func _process(d: float) -> void:
	repos -= d
	if repos > 0 or not get_window().has_focus(): return
	repos = 1.0; lentes = lentes+1 if Engine.get_frames_per_second() < 45 else 0
	if lentes >= 3 and qualite < 3: qualite += 1; lentes = 0; repos = 3.0; _qualite()
func _qualite() -> void:
	var v := get_viewport(); v.msaa_3d = Viewport.MSAA_2X if qualite == 0 else Viewport.MSAA_DISABLED; v.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED; v.scaling_3d_scale = ([1.0, 1.0, .77, .77] if not Ui.tactile else [1.0, .85, .7, .6])[qualite]; table.soleil.shadow_enabled = qualite < 3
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
	partie = null; Son.musique("menu"); Son.chaleur(0); var m := Control.new(); m.mouse_filter = Control.MOUSE_FILTER_IGNORE; _change(m); table.vit = .8; table.terrain(vide()); table.lieu(mini(7, Profil.records.echelon)); table.garde("", "Rosa"); _demo()
	var ombre := TextureRect.new(); var g := GradientTexture2D.new(); var gr := Gradient.new(); gr.colors = [Color(.06, .08, .2, .82), Color(.06, .08, .2, 0)]; g.gradient = gr; g.fill_to = Vector2(1, 0); ombre.texture = g; m.add_child(ombre); ombre.anchor_bottom = 1; ombre.offset_left = -400 if Ui.tactile else 0; ombre.offset_right = 860; ombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := Ui.image(load("res://assets/titre.png"), Vector2(720, 216)); m.add_child(t); t.position = Vector2(30, 34); t.pivot_offset = t.size/2; var w := t.create_tween().set_loops(); w.tween_property(t, "rotation", .012, 1.6).set_trans(Tween.TRANS_SINE); w.tween_property(t, "rotation", -.012, 1.6).set_trans(Tween.TRANS_SINE)
	var v := Ui.pile(true, 11); m.add_child(v); Ui.ancre(v, Vector2(0, .5), Vector2(72, -190 if not Ui.tactile else -208), Vector2(430, 560)); var enc = Profil.partie
	if enc: var b := Ui.bouton("Continuer", Ui.OR, 36, Vector2(430, 92)); v.add_child(b); b.pressed.connect(func(): _reprendre(Profil.partie))
	var b1 := Ui.bouton("Nouvelle ascension" if enc else "JOUER", Ui.OR if not enc else Color("35b06f"), 26 if enc else 44, Vector2(430, 66 if enc else 104)); v.add_child(b1); b1.pressed.connect(func(): (_confirme.bind("Recommencer à zéro ?", "L'ascension en cours sera perdue.", jouer) if enc else jouer).call())
	var libre: bool = Profil.records.sommet > 0; var bc := Ui.bouton("Course de défi", Ui.ROUGE if libre else Color("3a3f63"), 30 if libre else 24, Vector2(430, 82 if libre else 62), "coupe" if libre else "cadenas"); v.add_child(bc); bc.pressed.connect(course_menu)
	var bl := Ui.bouton("Didacticiel   %d / %d" % [Profil.lecons.size(), Donnees.LECONS.size()], Color("4fb6a8"), 24, Vector2(430, 58), "etoile"); v.add_child(bl); bl.pressed.connect(ecole)
	if Profil.records.echelon >= 1:      # le reste arrive quand on connaît le jeu
		var b2 := Ui.bouton("Défi du jour", Color("8a5bd0"), 24, Vector2(430, 58), "defi"); v.add_child(b2); b2.pressed.connect(func(): jour = 0; defi_menu()); var b3 := Ui.bouton("Album   %d / %d" % [Profil.nb_album(), Profil.total_album()], Color("2f6fe0"), 24, Vector2(430, 58), "album"); v.add_child(b3); b3.pressed.connect(func(): album())
	if table.menaces.size(): for k in Partie.N: table.menace(k, 0); table.peint(k, Color(1, 1, 1, .1))
	var h := Ui.pile(false, 14); v.add_child(h); var b4 := Ui.bouton("Réglages", Color("35406b"), 22, Vector2(208 if not Ui.tactile else 430, 60), "reglages"); h.add_child(b4); b4.pressed.connect(func(): reglages())
	if not Ui.tactile: var b5 := Ui.bouton("Quitter", Color("35406b"), 22, Vector2(208, 60)); h.add_child(b5); b5.pressed.connect(func(): Profil.sauver(); get_tree().quit())
	if Profil.records.tir > 0: var r := Ui.contour(Ui.label(("Record : échelon %d, tir à %s" % [Profil.records.echelon+1, Ui.nombre(Profil.records.tir)])+(", %s mondial" % EcranMatch.rang(Profil.records.place) if Profil.records.place < Partie.DERNIER else ""), 26, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_RIGHT), 10); m.add_child(r); Ui.ancre(r, Vector2(1, 1), Vector2(-960, -58), Vector2(930, 40))
	if Profil.a_montrer.size(): nouveautes.call_deferred(func(): pass)
func vide() -> Partie: var p := Partie.lecon({"equipe": [1], "cible": 1}); return p
## sur le menu, des joueurs se font des passes tout seuls
func _demo() -> void:
	if demo: return
	demo = true
	while ecran and partie == null and is_inside_tree():
		var moi := ecran; table.range_table(); table.vide_adversaires(); await get_tree().create_timer(.5).timeout; var ok := true; var l := [1, 5, 6, 10, 13]
		if ecran != moi or partie: continue
		table._adversaire(9, 4); table._adversaire(2, 2)
		for i in 5:
			if ecran != moi or partie: ok = false; break
			table.pose({"v": [3, 5, 6, 8, 9][i], "t": ""}, Table3D.centre(l[i]))
			if i == 0: await table.engage()
			else: await table.passe_vers(i, i+1)
			if ecran != moi or partie: ok = false; break
			for q in Partie.touche(l[i]): table.bat(q)
			await get_tree().create_timer(.45).timeout
		if ok and ecran == moi and not partie:
			await table.tir(true, .4)
			if ecran != moi or partie: continue
			table.celebre(); await get_tree().create_timer(2.2).timeout
			if ecran == moi: table.replace_gardien()
		elif partie == null: await get_tree().create_timer(.3).timeout
	demo = false

# ---------------------------------------------------------------- fenêtres par-dessus
func _fenetre(titre: String, larg := 760.0) -> VBoxContainer:
	if dessus: dessus.queue_free()
	bloque = titre.begins_with("But") or titre in ["Tu es au sommet !", "Fin de l'ascension", "Défi terminé", "Nouveau record !", "Match perdu", "Fin de la course", "Course terminée !"] or titre.begins_with("Nouveau"); dessus = Control.new(); _racine().add_child(dessus); Ui.plein(dessus); var f := ColorRect.new(); f.color = Color(.04, .05, .14, .72); dessus.add_child(f); Ui.fond(f); var c := CenterContainer.new(); dessus.add_child(c); Ui.plein(c); var p := Ui.panneau(Color("252b52"), 30, 34); p.custom_minimum_size.x = larg; c.add_child(p); var v := Ui.pile(true, 18); p.add_child(v); v.add_child(Ui.label(titre, 42, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER)); dessus.z_index = 80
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
		var h := _rangee(v); var l := Ui.label(k[1], 26); l.custom_minimum_size.x = 220; h.add_child(l); var s := HSlider.new(); s.custom_minimum_size = Vector2(380, 40 if not Ui.tactile else 66); s.max_value = 1; s.step = .05; s.value = Profil.opt[k[0]]; s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.add_theme_stylebox_override("slider", Ui.boite(Color("0c0e22"), 8)); s.add_theme_stylebox_override("grabber_area", Ui.boite(Ui.OR, 8)); s.add_theme_stylebox_override("grabber_area_highlight", Ui.boite(Ui.OR, 8)); (s.get_theme_stylebox("slider") as StyleBoxFlat).content_margin_top = 14; h.add_child(s); s.value_changed.connect(func(x): Profil.opt[k[0]] = x; Son.volumes(); Son.joue("passe", .6 if k[0] == "sons" else 0.0))
	var h2 := _rangee(v); var l2 := Ui.label("Vitesse", 26); l2.custom_minimum_size.x = 220; h2.add_child(l2)
	for x in [1.0, 1.5, 2.0]: var b := Ui.bouton("×%s" % str(x).replace(".0", "").replace(".", ","), Ui.OR if Profil.opt.vitesse == x else Color("4a548a"), 24, Vector2(116, 58)); h2.add_child(b); b.pressed.connect(func(): _vitesse(x); reglages(en_partie))
	for k in [["plein", "Plein écran (F11)"], ["doux", "Énigmes plus douces"]].slice(1 if Ui.tactile else 0):
		var h := _rangee(v); var l := Ui.label(k[1], 26); l.custom_minimum_size.x = 380; h.add_child(l); var b := Ui.bouton("Oui" if Profil.opt[k[0]] else "Non", Color("35b06f") if Profil.opt[k[0]] else Color("4a548a"), 24, Vector2(220, 58)); h.add_child(b); b.pressed.connect(func(): _bascule(k[0]); reglages(en_partie))
	if not en_partie: var ht := _rangee(v); var bt := Ui.bouton("Transférer ma progression", Color("2f6fe0"), 24, Vector2(618, 58), "changer"); ht.add_child(bt); bt.pressed.connect(transfert)
	if Profil.opt.doux: v.add_child(Ui.label("Les prochaines énigmes demandent un cinquième de points en moins.", 18, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	var f := _rangee(v)
	if en_partie: var q := Ui.bouton("Menu", Color("4a548a"), 26, Vector2(220, 74)); f.add_child(q); q.pressed.connect(func(): Profil.sauver(); _ferme_dessus(); _fondu(menu))
	var o := Ui.bouton("Reprendre" if en_partie else "Fermer", Ui.OR, 28, Vector2(260, 74)); f.add_child(o); o.pressed.connect(func(): Profil.sauver(); _ferme_dessus())
	if en_partie: v.add_child(Ui.label("L'énigme et tes essais restants sont gardés.", 17, Ui.GRIS.lightened(.3), "SemiBold", HORIZONTAL_ALIGNMENT_CENTER))
## passer sa progression d'un appareil à l'autre, avec un code à copier et à coller
func transfert(mot := "") -> void:
	var v := _fenetre("Transférer ma progression", 980)
	for l in ["1.  Ici, copie ton code.", "2.  Envoie-le-toi : message, mail, note partagée.", "3.  Sur l'autre appareil, copie-le en entier, puis reviens ici le coller."]: v.add_child(Ui.label(l, 23, Ui.CREME, "Bold"))
	var h := _rangee(v); var a := Ui.bouton("Copier mon code", Ui.OR, 26, Vector2(340, 84), "double"); h.add_child(a); a.pressed.connect(func(): DisplayServer.clipboard_set(Profil.code()); Son.joue("magie", .7); transfert("Code copié ! Tu peux maintenant te l'envoyer."))
	var b := Ui.bouton("Coller un code", Color("35b06f"), 26, Vector2(340, 84), "liste"); h.add_child(b); b.pressed.connect(func(): recois(DisplayServer.clipboard_get()))
	v.add_child(Ui.label(mot if mot else "Sur cet appareil : "+_resume(Profil.tout()), 21, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); var f := _rangee(v)
	if Profil.peut_revenir(): var r := Ui.bouton("Annuler le dernier transfert", Color("4a548a"), 21, Vector2(380, 70)); f.add_child(r); r.pressed.connect(func(): _confirme("Revenir en arrière ?", "Tu retrouves : "+_resume(Profil.avant), func(): Profil.reviens(); _apres_transfert("C'est annulé.")))
	var o := Ui.bouton("Fermer", Color("4a548a"), 24, Vector2(200, 70)); f.add_child(o); o.pressed.connect(_ferme_dessus)
func _resume(d: Dictionary) -> String:
	var r: Dictionary = d.records; var l := ["%d leçon%s" % [d.lecons.size(), "s" if d.lecons.size() > 1 else ""], "échelon %d" % (r.get("echelon", 0)+1), "%d bonus débloqués" % d.debloques.size()]
	if r.get("place", 128) < Partie.DERNIER: l.append("%s mondial" % EcranMatch.rang(r.place))
	return ", ".join(l)
func recois(t: String) -> void:
	var d := Profil.lit_code(t)
	if d.is_empty(): Son.joue("refus", .5); transfert("Ce code est incomplet. Recopie-le en entier." if Profil.MARQUE in t else "Aucun code copié sur cet appareil. Copie d'abord ton code."); return
	_confirme("Remplacer ta progression ?", "Tu reçois : %s.\nTu as ici : %s." % [_resume(d), _resume(Profil.tout())], func(): Profil.remplace(d); _apres_transfert("C'est fait ! Bon match."))
func _apres_transfert(mot: String) -> void: Son.joue("echelon", .8); menu(); transfert(mot)
func _vitesse(x: float) -> void:
	Profil.opt.vitesse = x; table.vit = x
	if ecran is EcranMatch: ecran.vit = x
func _bascule(k: String) -> void:
	if k == "plein": plein_ecran(not Profil.opt.plein)
	else: Profil.opt[k] = not Profil.opt[k]
func album(page := "joueurs") -> void:
	var v := _fenetre("Album", 1400); var h := _rangee(v)
	for k in [["joueurs", "Joueurs", Donnees.PERSOS.size()*Donnees.VISAGES], ["remp", "Remplaçants", Donnees.REMP.size()], ["bonus", "Bonus", Donnees.TALENTS.size()+Donnees.CADEAUX.size()+Donnees.OBJETS.size()], ["gardiens", "Gardiens", Donnees.GARDIENS.size()]]: var b := Ui.bouton("%s  %d/%d" % [k[1], Profil.album[k[0]].size(), k[2]], Ui.OR if k[0] == page else Color("4a548a"), 21, Vector2(290, 60)); h.add_child(b); b.pressed.connect(func(): album(k[0]))
	var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(1330, 400 if page != "gardiens" else 200); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc); var g := GridContainer.new(); g.columns = 9; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 14); sc.add_child(g); var info := Ui.label("Touche une vignette" if Ui.tactile else "Passe la souris sur une vignette", 21, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER); g.columns = 8 if page == "joueurs" else 9; if page == "joueurs": g.add_theme_constant_override("h_separation", 32)
	var ids: Array = Donnees.PERSOS.keys().reduce(func(l, x): return l+range(Donnees.VISAGES).map(func(n): return x*100+n), []) if page == "joueurs" else (Donnees.REMP.keys() if page == "remp" else (Donnees.TALENTS.keys()+Donnees.CADEAUX.keys()+Donnees.OBJETS.keys() if page == "bonus" else Donnees.GARDIENS.keys()))
	for id in ids:
		var eu: bool = id in Profil.album[page]; var b := Control.new(); b.custom_minimum_size = CarteUI.T*.85; b.mouse_filter = Control.MOUSE_FILTER_PASS; g.add_child(b); var c: CarteUI; var tx := ""
		if page == "joueurs": var nv := int(id/100.0); c = CarteUI.joueur({"v": nv, "t": "", "n": id % 100}); c.dos = not eu; tx = "%s, un %d" % [Donnees.nom(nv, id % 100), nv] if eu else "Un %d que tu n'as pas encore croisé" % nv
		elif page != "gardiens": var ouv: bool = id in Profil.ouverts() or id == "trousse"; c = CarteUI.bonus(id); c.inconnue = not ouv and not eu; c.modulate = Color.WHITE if eu else Color(.75, .75, .82); tx = Donnees.infos(id).nom+" : "+Donnees.infos(id).txt+("" if eu else "  (débloqué, jamais pris)") if ouv or eu else "À débloquer en terminant des campagnes"
		else:
			c = CarteUI.fiche("plus"); c.visible = false; var q := Ui.panneau(Color("5b3a8c") if eu else Color("1b1f3b"), 16, 6); q.size = CarteUI.T*.85; q.mouse_filter = Control.MOUSE_FILTER_PASS; b.add_child(q); var qv := Ui.pile(true, 2); q.add_child(qv); qv.add_child(Ui.image(Ui.tete("b_"+id), Vector2(118, 138), Color.WHITE if eu else Color(0, 0, 0, .6))); qv.add_child(Ui.label(Donnees.GARDIENS[id].nom if eu else "?", 16, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER)); tx = Donnees.GARDIENS[id].nom+" : "+Donnees.GARDIENS[id].txt if eu else "À battre en grand match"; q.mouse_entered.connect(func(): info.text = tx)
		c.scale = Vector2(.85, .85); c.pivot_offset = Vector2.ZERO; b.add_child(c); c.survolee.connect(func(_c, oui): if oui: info.text = tx)
	v.add_child(info); var f := _rangee(v); var o := Ui.bouton("Fermer", Ui.OR, 26, Vector2(240, 66)); f.add_child(o); o.pressed.connect(_ferme_dessus)

# ---------------------------------------------------------------- ascension
func jouer() -> void:
	if Profil.lecons.is_empty(): lecon(0)
	else: nouvelle()
## calcule une énigme sans figer l'image
var calcul := false
func _calcule(f: Callable) -> void:
	calcul = true; var t := WorkerThreadPool.add_task(f); var t0 := Time.get_ticks_msec(); var voile := Control.new(); voile.z_index = 90; _racine().add_child(voile); Ui.fond(voile); var b: TextureRect = null      # le voile arrête les doubles appuis
	while not WorkerThreadPool.is_task_completed(t):
		if b == null and Time.get_ticks_msec()-t0 > 350: b = Ui.image(Ui.ico("ballon"), Vector2(96, 96)); voile.add_child(b); Ui.ancre(b, Vector2(.5, .5), Vector2(-48, -48), Vector2(96, 96)); b.pivot_offset = Vector2(48, 48)
		if b: b.rotation += get_process_delta_time()*6
		await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(t); voile.queue_free(); calcul = false
func nouvelle() -> void:
	var p := Partie.new(); p.doux = Profil.opt.doux; p.ouverts = Profil.ouverts(); await _calcule(p.commencer); partie = p; Profil.records.parties += 1; _garder("echelle"); _fondu(match_ if Profil.records.parties == 1 else echelle.bind(true))
func _garder(ou: String, bonus := []) -> void:
	var d := partie.vers_dict(); d["ou"] = ou; d["bonus"] = bonus
	if partie.mode == "course": Profil.course = d
	else: Profil.partie = d
	Profil.sauver()
func _reprendre(d: Dictionary) -> void:
	if calcul: return
	var lu := []; await _calcule(func(): lu.append(Partie.depuis(d)))
	partie = lu[0]; partie.ouverts = Profil.ouverts(); var ou: String = d.get("ou", "match"); var b: Array = d.get("bonus", [])
	if b.size() < 2: b = [false, false]
	if ou == "suite": await _calcule(partie.preparer)
	_fondu({"choix": choix.bind(b[0], b[1]), "echelle": echelle.bind(true), "route": route.bind(0)}.get(ou, match_))
func _ouvre_match(l := {}) -> EcranMatch:
	var m := EcranMatch.new(); m.lecon = l; _change(m); m.pause.connect(func(): reglages(true)); m.aide.connect(regles); return m
func match_() -> void:
	_garder("match"); var m := _ouvre_match(); m.fini.connect(_apres_match); m.essai_perdu.connect(func(): _garder("match")); m.ouvre(partie, table)
func _apres_match(gagne: bool) -> void:
	Profil.records.tir = maxi(Profil.records.tir, partie.stats.record)
	if partie.mode == "defi": _fin_defi(); return
	if partie.mode == "course": _apres_course(gagne); return
	if not gagne: Profil.partie = null; Profil.debloque(_gains(partie.stats.buts)); Profil.sauver(); await get_tree().create_timer(.2).timeout; fin(false); return
	if partie.boss: Profil.colle("gardiens", partie.boss)
	var a: bool = ecran.premier; var b: bool = ecran.est_lucarne; partie.propose(a, b); _garder("choix", [a, b]); _fondu(choix.bind(a, b))
func choix(premier: bool, lucarne: bool) -> void:
	table.range_table(); table.vide_adversaires(); var m := EcranChoix.new(); _change(m); m.pause.connect(func(): reglages(true)); m.pris.connect(_apres_choix); m.ouvre(partie, premier, lucarne)
func _apres_choix() -> void:
	if partie.mode == "course": _etape_suivante(); return
	var sommet := partie.echelon == 7 and partie.manche == 1; var monte := partie.match_suivant(); Profil.records.echelon = maxi(Profil.records.echelon, partie.echelon); _garder("suite"); await _calcule(partie.preparer); _garder("match")
	if sommet: Profil.records.sommet += 1; Profil.debloque(_gains(partie.stats.buts)); _fondu(fin.bind(true))
	else: _fondu(echelle.bind(false) if monte else match_)

# ---------------------------------------------------------------- bonus débloqués : plus on joue de campagnes, plus il y en a
func _gains(buts: int) -> int: return clampi(1+int(buts/3.0), 1, 6)
## montre les bonus gagnés, puis continue
func nouveautes(suite: Callable) -> void:
	var l: Array = Profil.a_montrer.slice(0, 5); Profil.a_montrer = Profil.a_montrer.slice(5); Profil.sauver()
	if l.is_empty(): suite.call(); return
	var v := _fenetre("Nouveaux bonus !" if l.size() > 1 else "Nouveau bonus !", 1180); v.add_child(Ui.label("Ils peuvent maintenant apparaître dans tes récompenses.", 22, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var h := _rangee(v); var i := 0
	for id in l:
		var w := Ui.pile(true, 8); h.add_child(w); w.add_child(Ui.label({"remp": "REMPLAÇANT", "talent": "TALENT", "don": "ENTRAÎNEMENT", "objet": "OBJET"}[Donnees.genre(id)], 15, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER)); var c := CarteUI.bonus(id); c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; c.dos = true; w.add_child(c); var t := Ui.label(Donnees.infos(id).txt, 16, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); t.autowrap_mode = TextServer.AUTOWRAP_WORD; t.custom_minimum_size = Vector2(198, 88); w.add_child(t)
		var tw := c.create_tween(); tw.tween_interval(.25+.22*i); tw.tween_callback(func(): Son.joue("retourne", .8, 1.0+.08*h.get_child_count()); c.retourne()); i += 1
	var reste := Donnees.ORDRE.size()-Profil.debloques.size(); v.add_child(Ui.label("Encore %d bonus à débloquer" % reste if reste > 0 else "Tu as tout débloqué !", 19, Ui.GRIS.lightened(.3), "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var f := _rangee(v); var o := Ui.bouton("Super !", Ui.OR, 30, Vector2(280, 78)); f.add_child(o); o.pressed.connect(func(): _ferme_dessus(); _suite_nouveautes(suite))
func _suite_nouveautes(suite: Callable) -> void:
	if Profil.a_montrer.size(): nouveautes(suite)
	else: suite.call()

# ---------------------------------------------------------------- Course de défi
func budget() -> int: return Donnees.BUDGET+2*int(Profil.records.etape/float(Donnees.PAR_DIVISION))
func course_menu() -> void:
	if Profil.records.sommet < 1:
		var w := _fenetre("Course de défi", 760); w.add_child(Ui.label("Termine l'ascension pour l'ouvrir.\nTu y composeras ton propre deck, pour une longue\naventure de 30 matchs et un classement mondial.", 24, Ui.CREME, "SemiBold", HORIZONTAL_ALIGNMENT_CENTER)); var g := _rangee(w); var k := Ui.bouton("D'accord", Ui.OR, 26, Vector2(240, 70)); g.add_child(k); k.pressed.connect(_ferme_dessus); return
	if not Profil.course: _fondu(compose); return
	var d: Dictionary = Profil.course; var v := _fenetre("Course de défi", 760); v.add_child(Ui.label("Course en cours : %s, match %d sur 30" % [EcranMatch.rang(d.place), d.etape+1], 26, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); var f := _rangee(v); var a := Ui.bouton("Fermer", Color("4a548a"), 24, Vector2(170, 76)); f.add_child(a); a.pressed.connect(_ferme_dessus); var n := Ui.bouton("Nouveau deck", Color("35b06f"), 24, Vector2(230, 76)); f.add_child(n); n.pressed.connect(func(): _confirme("Abandonner cette course ?", "Ton deck et ta place seront perdus.", func(): _fondu(compose))); var c := Ui.bouton("Continuer", Ui.OR, 28, Vector2(240, 76)); f.add_child(c); c.pressed.connect(func(): _ferme_dessus(); _reprendre(Profil.course))
func compose() -> void:
	partie = null; table.range_table(); table.vide_adversaires(); var m := EcranDeck.new(); _change(m); m.retour.connect(func(): _fondu(menu)); m.pret.connect(_depart_course); m.ouvre(budget())
func _depart_course(cartes: Array, remp: Array) -> void:
	var p := Partie.new(); p.doux = Profil.opt.doux; p.ouverts = Profil.ouverts(); p.commencer_course(cartes, remp); partie = p; Profil.records.courses += 1; _garder("route"); _fondu(route.bind(0))
func route(gain := 0) -> void:
	table.range_table(); table.vide_adversaires(); var m := EcranRoute.new(); _change(m); m.pause.connect(func(): reglages(true)); m.pris.connect(_prend_route); m.ouvre(partie, gain)
func _prend_route(i: int) -> void: partie.prend_route(i); await _calcule(partie.preparer); _garder("match"); _fondu(match_)
var _gain := 0
func _apres_course(gagne: bool) -> void:
	if gagne:
		if partie.boss: Profil.colle("gardiens", partie.boss)
		var a: bool = ecran.premier; var b: bool = ecran.est_lucarne; _gain = partie.classe(true, a, b); Profil.records.place = mini(Profil.records.place, partie.place); partie.propose(a, b); _garder("choix", [a, b]); _fondu(choix.bind(a, b)); return
	_gain = partie.classe(false)
	if partie.vies <= 0: Profil.course = null; Profil.debloque(_gains(partie.stats.buts)); Profil.sauver(); await get_tree().create_timer(.2).timeout; fin_course(false); return
	partie.trace_routes(); _garder("route"); await get_tree().create_timer(.2).timeout; _perdu()
func _perdu() -> void:
	var v := _fenetre("Match perdu", 720); v.add_child(Ui.label("Une vie en moins. Il t'en reste %d." % partie.vies, 25, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var h := _rangee(v)
	for i in Partie.VIES: h.add_child(Ui.image(Ui.ico("coeur"), Vector2(56, 56), Ui.ROUGE if i < partie.vies else Color(1, 1, 1, .15)))
	var f := _rangee(v); var so := Ui.bouton("Voir la solution", Color("8a5bd0"), 24, Vector2(270, 78)); f.add_child(so); so.pressed.connect(func(): _ferme_dessus(); ecran.vu.connect(_perdu, CONNECT_ONE_SHOT); ecran.montre_solution()); var b := Ui.bouton("Continuer", Ui.OR, 30, Vector2(280, 78)); f.add_child(b); b.pressed.connect(func(): _ferme_dessus(); _fondu(route.bind(_gain)))
func _etape_suivante() -> void:
	partie.match_suivant(); Profil.records.etape = maxi(Profil.records.etape, partie.etape); partie.trace_routes(); _garder("route")
	if partie.etape == Donnees.PAR_DIVISION*Donnees.DIVISIONS.size(): Profil.debloque(6); Profil.sauver(); _fondu(fin_course.bind(true))
	else: _fondu(route.bind(_gain))
func fin_course(victoire: bool, deja := false) -> void:
	if not deja and Profil.a_montrer.size(): nouveautes(fin_course.bind(victoire, true)); return
	Son.musique("menu"); Son.joue("echelon" if victoire else "perdu", .8); var v := _fenetre("Course terminée !" if victoire else "Fin de la course", 860); v.add_child(Ui.label(EcranMatch.rang(partie.place)+" mondial", 72, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(Ui.label("Les 30 matchs sont gagnés. Immense." if victoire else "%s, match %d sur 5. Il fallait un tir à %s." % [Donnees.DIVISIONS[partie.division()].nom, partie.etape % 5+1, Ui.nombre(partie.cible)], 23, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); _chiffres(v)
	v.add_child(Ui.label("Budget pour ton prochain deck : %d" % budget(), 22, Color("8ff0bd"), "Black", HORIZONTAL_ALIGNMENT_CENTER)); var f := _rangee(v); var a := Ui.bouton("Menu", Color("4a548a"), 26, Vector2(170, 78)); f.add_child(a); a.pressed.connect(func(): _ferme_dessus(); _fondu(menu))
	if not victoire and ecran is EcranMatch: var so := Ui.bouton("Voir la solution", Color("8a5bd0"), 24, Vector2(270, 78)); f.add_child(so); so.pressed.connect(func(): _ferme_dessus(); ecran.vu.connect(func(): fin_course(false, true), CONNECT_ONE_SHOT); ecran.montre_solution())
	var b := Ui.bouton("Continuer au-delà" if victoire else "Nouveau deck", Ui.OR, 28, Vector2(320, 78)); f.add_child(b); b.pressed.connect(func(): _ferme_dessus(); _fondu(route.bind(0) if victoire else compose)); Profil.sauver()

# ---------------------------------------------------------------- didacticiel
func ecole() -> void:
	var v := _fenetre("Didacticiel", 1260); v.add_child(Ui.label("Une petite énigme par mécanique. Rejoue-les quand tu veux.", 22, Ui.CREME, "SemiBold", HORIZONTAL_ALIGNMENT_CENTER)); var g := GridContainer.new(); g.columns = 4; g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 14); v.add_child(g)
	for i in Donnees.LECONS.size(): var fait: bool = i in Profil.lecons; var b := Ui.bouton("%d. %s" % [i+1, Donnees.LECONS[i].nom], Color("35b06f") if fait else (Ui.OR if i == 0 or i-1 in Profil.lecons else Color("4a548a")), 19, Vector2(290, 64)); g.add_child(b); b.pressed.connect(func(): _ferme_dessus(); lecon(i))
	var f := _rangee(v); var o := Ui.bouton("Fermer", Color("4a548a"), 24, Vector2(220, 66)); f.add_child(o); o.pressed.connect(_ferme_dessus)
func lecon(i: int) -> void:
	_fondu(func(): partie = Partie.lecon(Donnees.LECONS[i]); partie.echelon = Donnees.LECONS[i].get("lieu", [0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5][mini(i, 10)]); var m := _ouvre_match(Donnees.LECONS[i]); m.fini.connect(func(_g): _fin_lecon(i)); m.ouvre(partie, table))
func _fin_lecon(i: int) -> void:
	if not i in Profil.lecons: Profil.lecons.append(i)
	Profil.sauver(); var n := Donnees.LECONS.size(); var v := _fenetre("Bien joué !", 720); v.add_child(Ui.label("%s, c'est compris." % Donnees.LECONS[i].nom, 25, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	if i == 5: v.add_child(Ui.label("Tu connais les bases. Les leçons suivantes montrent\nles surprises qui arrivent plus haut.", 21, Ui.CREME, "SemiBold", HORIZONTAL_ALIGNMENT_CENTER))
	var f := _rangee(v); var a := Ui.bouton("Menu", Color("4a548a"), 24, Vector2(170, 78)); f.add_child(a); a.pressed.connect(func(): _ferme_dessus(); _fondu(menu))
	if i >= 5 and not Profil.partie: var j := Ui.bouton("L'ascension", Ui.OR if i == n-1 else Color("35b06f"), 26, Vector2(240, 78)); f.add_child(j); j.pressed.connect(func(): _ferme_dessus(); nouvelle())
	if i < n-1: var b := Ui.bouton("Suivante", Ui.OR, 28, Vector2(240, 78)); f.add_child(b); b.pressed.connect(func(): _ferme_dessus(); lecon(i+1))
## la règle du jeu en quelques lignes
func regles() -> void:
	var v := _fenetre("Comment ça marche", 1020)
	for l in [["ballon", Ui.CREME, "Trouve UN tir qui atteint l'objectif. Il existe toujours une solution sans le dé."], ["defi", Ui.OR, "Tir = points × multi. Le multi, c'est ta zone plus tes combos."], ["bouclier", Color("b79cff"), "Case 7+ : il faut un 7 ou plus. Adversaire battu : tu prends ses points."], ["double", Color("6cf0a8"), "Une-deux (3 puis 3) : bat tout le monde, +1 multi. Un seul par chiffre à chaque tir."], ["relais", Color("8ff0bd"), "Suite (3 puis 4) : +1 multi, autant de fois que tu veux."], ["tacle", Color("ff6a5c"), "Trop petit ? Un point d'écart = une face rouge. Rouge : l'essai est perdu."], ["etoile", Ui.OR, "Lucarne : dépasse l'objectif jusqu'à l'étoile pour une récompense de plus."], ["oeil", Color("9fd8f0"), "Une case ou un adversaire bizarre ? %s, il s'explique." % ("Touche-le" if Ui.tactile else "Passe la souris dessus")]]:
		var h := Ui.pile(false, 22); v.add_child(h); h.add_child(Ui.image(Ui.ico(l[0]), Vector2(50, 50), l[1])); var t := Ui.label(l[2], 23, Ui.CREME, "Bold"); h.add_child(t)
	var f := _rangee(v); var o := Ui.bouton("Compris", Ui.OR, 28, Vector2(260, 74)); f.add_child(o); o.pressed.connect(_ferme_dessus)
## l'échelle des huit terrains ; le ballon grimpe
func echelle(debut: bool) -> void:
	Son.musique("menu"); var c := Control.new(); _change(c); var f := ColorRect.new(); f.color = Color("1b1f3b"); c.add_child(f); Ui.fond(f); var sz := _racine().size; var e := partie.echelon; var n := maxi(8, e+1); var pos := func(i: int) -> Vector2: return Vector2(sz.x*.5+sin(i*1.25)*sz.x*.17, sz.y-120-i*(sz.y-250)/(n-1.0))
	var tr := Line2D.new(); tr.width = 12; tr.default_color = Color(1, 1, 1, .14); c.add_child(tr)
	for i in n: tr.add_point(pos.call(i))
	for i in n:
		var d: Dictionary = Donnees.ECHELONS[mini(i, 7)]; var a: bool = i <= e; var p := Ui.panneau(Color(d.sol).darkened(.12) if a else Color("2b3158"), 20, 10); c.add_child(p); p.size = Vector2(330, 62); p.position = pos.call(i)-Vector2(165, 31); var l := Ui.label("%d. %s" % [i+1, d.nom if i < 8 else "Au-delà"], 23, Color.WHITE if a else Color(1, 1, 1, .4), "Black", HORIZONTAL_ALIGNMENT_CENTER); Ui.contour(l, 6, Color(0, 0, 0, .35)); p.add_child(l)
	var b := Ui.image(Ui.ico("ballon"), Vector2(64, 64)); c.add_child(b); var dec := Vector2(-225, -32); b.position = pos.call(e if debut else maxi(0, e-1))+dec; b.pivot_offset = Vector2(32, 32); var ti := Ui.label("L'ascension" if debut else "Échelon %d !" % (e+1), 58, Ui.OR, "Black"); c.add_child(ti); ti.position = Vector2(50, 36); var so := Ui.label("Deux matchs par échelon.\nLe deuxième est un grand match." if debut else (Donnees.ECHELONS[e].nom if e < 8 else "Plus personne n'est monté si haut"), 25, Ui.CREME, "Bold"); c.add_child(so); so.position = Vector2(54, 116)
	var bt := Ui.bouton("C'est parti !" if debut else "Jouer", Ui.OR, 34, Vector2(330, 88)); c.add_child(bt); Ui.ancre(bt, Vector2(1, 1), Vector2(-370, -124), Vector2(330, 88)); bt.pressed.connect(func(): _fondu(match_))
	if not debut: Son.joue("echelon", .9); var t := b.create_tween(); t.tween_interval(.35); t.tween_property(b, "position", pos.call(e)+dec, .7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(b, "rotation", TAU*2, .7).set_ease(Tween.EASE_OUT)
func _chiffres(v: Control) -> void:
	var s: Dictionary = partie.stats
	var g := GridContainer.new(); g.columns = 3; g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; g.add_theme_constant_override("h_separation", 16); g.add_theme_constant_override("v_separation", 16); v.add_child(g)
	for k in [["Meilleur tir", Ui.nombre(s.record)], ["Buts", str(s.buts)], ["Adversaires battus", str(s.battus)], ["Combos", str(s.combos)], ["Dés réussis", "%d sur %d" % [s.des_ok, s.des]], ["Lucarnes", str(s.lucarnes)]]: var q := Ui.panneau(Color("1b1f3b"), 16, 12); q.custom_minimum_size = Vector2(230, 92); g.add_child(q); var w := Ui.pile(true, 0); w.alignment = BoxContainer.ALIGNMENT_CENTER; q.add_child(w); w.add_child(Ui.label(k[1], 32, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); w.add_child(Ui.label(k[0], 16, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
func fin(victoire: bool, deja := false) -> void:
	if not deja and Profil.a_montrer.size(): nouveautes(fin.bind(victoire, true)); return
	Son.musique("menu"); if not deja: Son.joue("echelon" if victoire else "perdu", .8)
	var s: Dictionary = partie.stats; var v := _fenetre("Tu es au sommet !" if victoire else "Fin de l'ascension", 820); if victoire: v.add_child(Ui.label("Huit échelons, seize buts. Chapeau. La Course de défi est ouverte !", 24, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	else: v.add_child(Ui.label("Échelon %d, %s. Il fallait un tir à %s." % [partie.echelon+1, "grand match" if partie.manche else "match", Ui.nombre(partie.cible)], 24, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	_chiffres(v)
	if s.record >= Profil.records.tir and s.record > 0: v.add_child(Ui.label("Nouveau record au tir !", 26, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER))
	var f := _rangee(v); var a := Ui.bouton("Menu", Color("4a548a"), 26, Vector2(170, 78)); f.add_child(a); a.pressed.connect(func(): _ferme_dessus(); _fondu(menu))
	if not victoire: var so := Ui.bouton("Voir la solution", Color("8a5bd0"), 24, Vector2(270, 78)); f.add_child(so); so.pressed.connect(func(): _ferme_dessus(); ecran.vu.connect(func(): fin(false, true), CONNECT_ONE_SHOT); ecran.montre_solution())
	var b := Ui.bouton("Continuer au-delà" if victoire else "Rejouer", Ui.OR, 30, Vector2(360, 78)); f.add_child(b); b.pressed.connect(func(): _ferme_dessus(); (_fondu.bind(echelle.bind(false)) if victoire else jouer).call()); Profil.sauver()

# ---------------------------------------------------------------- défi du jour
func defi_menu() -> void:
	if calcul: return
	var d := Profil.aujourdhui(jour); var lu := []; await _calcule(func(): lu.append(Partie.defi(d, Profil.defis.has(d))))
	var q: Partie = lu[0]; var v := _fenetre("Défi du jour", 1140); var h := _rangee(v); var g := Ui.bouton("", Color("4a548a"), 24, Vector2(64, 60), "gauche"); h.add_child(g); g.disabled = jour <= -30; g.pressed.connect(func(): jour -= 1; defi_menu()); var m := d.split("-"); var l := Ui.label("Aujourd'hui" if jour == 0 else "%d %s" % [int(m[2]), ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"][int(m[1])-1]], 30, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER); l.custom_minimum_size.x = 340; h.add_child(l); var r := Ui.bouton("", Color("4a548a"), 24, Vector2(64, 60), "droite"); r.disabled = jour >= 0; h.add_child(r); r.pressed.connect(func(): jour += 1; defi_menu())
	v.add_child(Ui.label("Une seule énigme pour toute la journée, 3 essais à chaque fois.\nTrouve le plus gros tir possible.", 22, Ui.CREME, "SemiBold", HORIZONTAL_ALIGNMENT_CENTER)); var c := _rangee(v)
	for b in q.equipe+q.banc: var w := Ui.pile(true, 6); c.add_child(w); var k := CarteUI.remp(b) if b is String else CarteUI.joueur(b); k.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; w.add_child(k); var t := Ui.label(Donnees.REMP[b].txt if b is String else (Donnees.TALENTS[b.t].txt if b.t else ""), 14, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); t.autowrap_mode = TextServer.AUTOWRAP_WORD; t.custom_minimum_size = Vector2(156, 62); w.add_child(t)
	v.add_child(Ui.label(("Ton record : %s     Sans dé, on peut faire %s" % [Ui.nombre(Profil.defis[d]), Ui.nombre(q.lucarne)]) if Profil.defis.has(d) else "Pas encore joué", 28, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); var f := _rangee(v); var a := Ui.bouton("Retour", Color("4a548a"), 24, Vector2(200, 76)); f.add_child(a); a.pressed.connect(_ferme_dessus); var o := Ui.bouton("Jouer", Ui.OR, 32, Vector2(300, 76)); f.add_child(o); o.pressed.connect(func(): _ferme_dessus(); _lance_defi(d))
func _lance_defi(d: String) -> void:
	if calcul: return
	var lu := []; await _calcule(func(): lu.append(Partie.defi(d)))
	partie = lu[0]; partie.set_meta("jour", d); _fondu(func(): var m := _ouvre_match(); m.fini.connect(_apres_match); m.ouvre(partie, table))
func _fin_defi() -> void:
	var d: String = partie.get_meta("jour"); var av: int = Profil.defis.get(d, 0); var s := partie.meilleur; if s > av: Profil.defis[d] = s
	Profil.sauver(); Son.joue("echelon" if s > av else "faute", .8); var v := _fenetre("Nouveau record !" if s > av else "Défi terminé", 700); v.add_child(Ui.label(Ui.nombre(s), 96, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(Ui.label("points" if s > av else "Ton record : %s" % Ui.nombre(av), 24, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(Ui.label("Bravo, c'est le maximum sans dé !" if s >= partie.lucarne else "Sans dé, on peut faire %s" % Ui.nombre(partie.lucarne), 24, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var f := _rangee(v); var a := Ui.bouton("Menu", Color("4a548a"), 26, Vector2(200, 78)); f.add_child(a); a.pressed.connect(func(): _ferme_dessus(); _fondu(menu)); var b := Ui.bouton("Encore !", Ui.OR, 32, Vector2(300, 78)); f.add_child(b); b.pressed.connect(func(): _ferme_dessus(); _lance_defi(d))
