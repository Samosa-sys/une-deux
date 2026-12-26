class_name EcranChoix extends Control
## Après un but : une seule récompense à prendre, le prochain adversaire à droite, l'équipe en bas.
signal pris
signal pause
var p: Partie
var centre: VBoxContainer
var suite: Dictionary
var fait := false
func ouvre(partie: Partie, premier: bool, lucarne: bool) -> void:
	p = partie; Ui.plein(self); Son.musique("mercato"); var f := ColorRect.new(); f.color = Color("1f4d56"); add_child(f); Ui.fond(f); f.draw.connect(func(): for i in 22: for j in 9: f.draw_circle(Vector2(i*150+(j % 2)*75, j*125), 5, Color(1, 1, 1, .06)))
	centre = Ui.pile(true, 16 if not Ui.tactile else 8); centre.alignment = BoxContainer.ALIGNMENT_CENTER; add_child(centre); Ui.plein(centre); centre.offset_bottom = -210; centre.set_meta("bonus", [premier, lucarne])
	var bp := Ui.bouton("", Color("35406b"), 26, Vector2(58, 58), "pause"); add_child(bp); Ui.ancre(bp, Vector2(1, 0), Vector2(-74, 16) if not Ui.tactile else Vector2(-100, 16), Vector2(58, 62) if not Ui.tactile else Vector2(84, 84)); bp.pressed.connect(func(): pause.emit())
	_options(); _equipe()
var rien: Button
func _pose_rien(b: Button) -> void:          # au doigt, la place manque en bas : en haut à gauche
	if not Ui.tactile: centre.add_child(b); return
	rien = b; add_child(b); b.position = Vector2(4, 16)
func _vide() -> void:
	if rien: rien.queue_free(); rien = null
	for c in centre.get_children(): centre.remove_child(c); c.queue_free()
func _options() -> void:
	_vide(); centre.add_child(Ui.label("Choisis ta récompense", 52 if not Ui.tactile else 40, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER)); var bo: Array = centre.get_meta("bonus"); var t0 := []
	if bo[0]: t0.append("Du premier coup : +1 choix")
	if bo[1]: t0.append("Lucarne : +1 choix")
	centre.add_child(Ui.label("   ".join(t0) if t0.size() else "Réussis du premier coup, ou en lucarne, pour avoir plus de choix", 23, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var h := Ui.pile(false, 26); h.alignment = BoxContainer.ALIGNMENT_CENTER; centre.add_child(h); var i := 0
	for o in p.choix:
		var pan := Ui.panneau(Color(Ui.ENCRE, .85), 26, 18); pan.custom_minimum_size = Vector2(250 if not Ui.tactile else 274, 0); h.add_child(pan); var v := Ui.pile(true, 9); pan.add_child(v); var c: CarteUI; var t := ""
		v.add_child(Ui.label({"joueur": "RECRUE", "remp": "REMPLAÇANT", "talent": "TALENT", "don": "ENTRAÎNEMENT", "objet": "OBJET"}[o.t], 16, {"joueur": Color("8fb4ff"), "remp": Color("7fe0cf"), "talent": Ui.OR, "don": Color("8ff0bd"), "objet": Color("ffb066")}[o.t], "Black", HORIZONTAL_ALIGNMENT_CENTER))
		if o.t == "joueur": c = CarteUI.joueur({"v": o.v, "t": o.get("tal", ""), "n": o.get("n", 0)}); t = "%s, un %d" % [Donnees.nom(o.v, o.get("n", 0)), o.v]+(". "+Donnees.TALENTS[o.tal].nom+" : "+Donnees.TALENTS[o.tal].txt if o.get("tal", "") else " de plus dans l'équipe.")
		else: c = CarteUI.bonus(o.id); t = Donnees.infos(o.id).txt
		c.size_flags_horizontal = SIZE_SHRINK_CENTER; c.dos = true; v.add_child(c); var l := Ui.label(t, 17, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.custom_minimum_size = Vector2(214 if not Ui.tactile else 240, 90); v.add_child(l); var b := Ui.bouton("Prendre", Ui.OR, 22, Vector2(200, 56)); v.add_child(b); b.pressed.connect(func(): _prend(o)); c.cliquee.connect(func(_c): _prend(o))
		var tw := c.create_tween(); tw.tween_interval(.15+.14*i); tw.tween_callback(func(): Son.joue("retourne", .7); c.retourne()); i += 1
	if p.equipe.size() >= Donnees.EQUIPE_MAX or p.banc.size() >= Partie.BANC_MAX: var pa := Ui.bouton("Ne rien prendre", Color("35406b"), 20, Vector2(230, 52)); pa.size_flags_horizontal = SIZE_SHRINK_CENTER; _pose_rien(pa); pa.pressed.connect(func(): if not fait: fait = true; p.choix = []; pris.emit())
func _prend(o: Dictionary) -> void:
	if fait: return
	if o.t == "talent" or (o.t == "don" and not Donnees.CADEAUX[o.id].has("auto")): _cible(o, Donnees.infos(o.id).nom, Donnees.infos(o.id).txt+"  Choisis la carte.", _triee())
	elif o.t == "joueur" and p.equipe.size() >= Donnees.EQUIPE_MAX: _cible(o, "Équipe pleine", "%s arrive. Qui laisse sa place ?" % Donnees.nom(o.v, o.get("n", 0)), _triee())
	elif o.t == "remp" and p.banc.size() >= Partie.BANC_MAX: _cible(o, "Banc plein", "%s arrive. Qui laisse sa place ?" % Donnees.REMP[o.id].nom, p.banc)
	else: _valide(o, null)
func _valide(o: Dictionary, carte) -> void:
	fait = true; p.prend(o, carte); Son.joue("magie", .7); Son.joue("faute", .6)
	if o.t == "remp": Profil.colle("remp", o.id)
	elif o.t == "joueur": Profil.colle("joueurs", Donnees.vignette(o.v, o.get("n", 0)))
	else: Profil.colle("bonus", o.id)
	_equipe(); await get_tree().create_timer(.5).timeout; pris.emit()
func _cible(o: Dictionary, titre: String, txt: String, l: Array) -> void:
	_vide(); centre.add_child(Ui.label(titre, 48, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER)); centre.add_child(Ui.label(txt, 24, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var g := Ui.pile(false, 14); g.alignment = BoxContainer.ALIGNMENT_CENTER; centre.add_child(g); var aide := Ui.label(" ", 21, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); centre.add_child(aide)
	for q in l:
		var c := CarteUI.remp(q) if q is String else CarteUI.joueur(q); g.add_child(c); c.cliquee.connect(func(_c): if not fait: _valide(o, q))
		c.survolee.connect(func(_c, oui): aide.text = (Donnees.REMP[q].txt if q is String else (Donnees.TALENTS[q.t].nom+" : "+Donnees.TALENTS[q.t].txt if q.t else " ")) if oui else " ")
	var r := Ui.bouton("Retour", Color("35406b"), 22, Vector2(200, 56)); r.size_flags_horizontal = SIZE_SHRINK_CENTER; centre.add_child(r); r.pressed.connect(_options)
func _triee() -> Array: var t := p.equipe.duplicate(); t.sort_custom(func(x, y): return x.v < y.v); return t
var bas: Control
func _equipe() -> void:
	if bas: bas.queue_free()
	bas = bandeau(p); add_child(bas)
## l'équipe, le banc et les objets, en bas de l'écran ; sert aussi à la Course de défi
static func bandeau(p: Partie) -> Control:
	var b0 := Ui.panneau(Color(Ui.ENCRE, .8), 0, 14); b0.anchor_top = 1; b0.anchor_bottom = 1; b0.anchor_right = 1; b0.offset_top = -196; b0.offset_left = -400; b0.offset_right = 400; var h := Ui.pile(false, 8); h.alignment = BoxContainer.ALIGNMENT_CENTER; b0.add_child(h); var t := p.equipe.duplicate(); t.sort_custom(func(x, y): return x.v < y.v); var n := t.size()+p.banc.size()+p.objets.size(); var k := minf(.6, (1600-330.0-n*8)/(n*156.0)); var txt := Ui.label("Ton\néquipe  ", 20, Ui.CREME, "Black"); txt.custom_minimum_size.x = 280; txt.autowrap_mode = TextServer.AUTOWRAP_WORD; txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; h.add_child(txt)
	for q in t+p.banc+p.objets:
		var b := Control.new(); b.custom_minimum_size = CarteUI.T*k; b.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(b); var c := CarteUI.bonus(q) if q is String else CarteUI.joueur(q); c.scale = Vector2(k, k); c.pivot_offset = Vector2.ZERO; b.add_child(c); var d := ""
		if q is String: d = Donnees.infos(q).nom+"\n"+Donnees.infos(q).txt
		elif q.t: d = Donnees.TALENTS[q.t].nom+"\n"+Donnees.TALENTS[q.t].txt
		if d: c.survolee.connect(func(_c, oui): txt.text = d if oui else "Ton\néquipe"; txt.add_theme_font_size_override("font_size", 16 if oui else 20))
	return b0
