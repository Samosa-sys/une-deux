class_name EcranChoix extends Control
## Après un but : une seule récompense à prendre, le prochain adversaire à droite, l'équipe en bas.
signal pris
signal pause
var p: Partie
var centre: VBoxContainer
var suite: Dictionary
var fait := false
func ouvre(partie: Partie, premier: bool, lucarne: bool) -> void:
	p = partie; Ui.plein(self); Son.musique("mercato"); var f := ColorRect.new(); f.color = Color("1f4d56"); add_child(f); Ui.plein(f); f.draw.connect(func(): for i in 16: for j in 9: f.draw_circle(Vector2(i*150+(j % 2)*75, j*125), 5, Color(1, 1, 1, .06)))
	centre = Ui.pile(true, 16); centre.alignment = BoxContainer.ALIGNMENT_CENTER; add_child(centre); Ui.plein(centre); centre.offset_bottom = -210; centre.set_meta("bonus", [premier, lucarne])
	var bp := Ui.bouton("", Color("35406b"), 26, Vector2(58, 58), "pause"); add_child(bp); Ui.ancre(bp, Vector2(1, 0), Vector2(-74, 16), Vector2(58, 62)); bp.pressed.connect(func(): pause.emit())
	_options(); _equipe()
func _vide() -> void: for c in centre.get_children(): centre.remove_child(c); c.queue_free()
func _options() -> void:
	_vide(); centre.add_child(Ui.label("Choisis ta récompense", 52, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER)); var bo: Array = centre.get_meta("bonus"); var t0 := []
	if bo[0]: t0.append("Du premier coup : +1 choix")
	if bo[1]: t0.append("Lucarne : +1 choix")
	centre.add_child(Ui.label("   ".join(t0) if t0.size() else "Réussis du premier coup, ou en lucarne, pour avoir plus de choix", 23, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var h := Ui.pile(false, 26); h.alignment = BoxContainer.ALIGNMENT_CENTER; centre.add_child(h); var i := 0
	for o in p.choix:
		var pan := Ui.panneau(Color(Ui.ENCRE, .85), 26, 20); pan.custom_minimum_size = Vector2(250, 0); h.add_child(pan); var v := Ui.pile(true, 10); pan.add_child(v); var c: CarteUI; var t := ""
		match o.t:
			"joueur": c = CarteUI.joueur({"v": o.v}); t = "%s, un %d de plus dans l'équipe." % [Donnees.nom(o.v), o.v]
			"remp": c = CarteUI.remp(o.id); t = Donnees.REMP[o.id].txt
			"talent": c = CarteUI.fiche(o.id); t = Donnees.TALENTS[o.id].txt
			"don": c = CarteUI.fiche(o.id); t = Donnees.CADEAUX[o.id].txt
		c.size_flags_horizontal = SIZE_SHRINK_CENTER; c.dos = true; v.add_child(c); var l := Ui.label(t, 18, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.custom_minimum_size = Vector2(210, 74); v.add_child(l); var b := Ui.bouton("Prendre", Ui.OR, 22, Vector2(200, 56)); v.add_child(b); b.pressed.connect(func(): _prend(o)); c.cliquee.connect(func(_c): _prend(o))
		var tw := c.create_tween(); tw.tween_interval(.15+.14*i); tw.tween_callback(func(): Son.joue("retourne", .7); c.retourne()); i += 1
func _prend(o: Dictionary) -> void:
	if fait: return
	if o.t in ["don", "talent"]: _cible(o); return
	_valide(o, null)
func _valide(o: Dictionary, carte) -> void:
	fait = true; p.prend(o, carte); Son.joue("magie", .7); Son.joue("faute", .6)
	if o.t == "remp": Profil.colle("remp", o.id)
	if o.t == "joueur": Profil.colle("joueurs", o.v)
	_equipe(); await get_tree().create_timer(.5).timeout; pris.emit()
func _cible(o: Dictionary) -> void:
	_vide(); centre.add_child(Ui.label((Donnees.TALENTS[o.id] if o.t == "talent" else Donnees.CADEAUX[o.id]).nom, 48, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER)); centre.add_child(Ui.label((Donnees.TALENTS[o.id] if o.t == "talent" else Donnees.CADEAUX[o.id]).txt+"  Choisis la carte.", 24, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var g := GridContainer.new(); g.columns = 9; g.size_flags_horizontal = SIZE_SHRINK_CENTER; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); centre.add_child(g); var k := 1.0; g.columns = 6
	for q in _triee(): var b := Control.new(); b.custom_minimum_size = CarteUI.T*k; g.add_child(b); var c := CarteUI.joueur(q); c.scale = Vector2(k, k); c.pivot_offset = Vector2.ZERO; b.add_child(c); c.cliquee.connect(func(_c): if not fait: _valide(o, q))
	var r := Ui.bouton("Retour", Color("35406b"), 22, Vector2(200, 56)); r.size_flags_horizontal = SIZE_SHRINK_CENTER; centre.add_child(r); r.pressed.connect(_options)
func _triee() -> Array: var t := p.equipe.duplicate(); t.sort_custom(func(x, y): return x.v < y.v); return t
var bas: Control
func _equipe() -> void:
	if bas: bas.queue_free()
	bas = Ui.panneau(Color(Ui.ENCRE, .8), 0, 14); add_child(bas); bas.anchor_top = 1; bas.anchor_bottom = 1; bas.anchor_right = 1; bas.offset_top = -196; var h := Ui.pile(false, 8); h.alignment = BoxContainer.ALIGNMENT_CENTER; bas.add_child(h); var n := p.equipe.size()+p.banc.size(); var k := minf(.6, (get_viewport_rect().size.x-190.0-n*8)/(n*156.0)); h.add_child(Ui.label("Ton\néquipe  ", 20, Ui.CREME, "Black"))
	for q in _triee()+p.banc:
		var b := Control.new(); b.custom_minimum_size = CarteUI.T*k; b.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(b); var c := CarteUI.remp(q) if q is String else CarteUI.joueur(q); c.scale = Vector2(k, k); c.pivot_offset = Vector2.ZERO; b.add_child(c)
		if q is String: b.tooltip_text = Donnees.REMP[q].nom+" : "+Donnees.REMP[q].txt; c.mouse_filter = MOUSE_FILTER_PASS
