class_name EcranRoute extends Control
## Course de défi : le classement à gauche, deux routes au choix à droite, l'équipe en bas.
signal pris(i)
signal pause
var p: Partie
var fait := false
var larg_txt := 370.0
func ouvre(partie: Partie, gain := 0) -> void:
	p = partie; Ui.plein(self); Son.musique("menu"); var f := ColorRect.new(); f.color = Color("1b1f3b"); add_child(f); Ui.fond(f); var bp := Ui.bouton("", Color("35406b"), 26, Vector2(58, 58), "pause"); add_child(bp); Ui.ancre(bp, Vector2(1, 0), Vector2(-74, 16) if not Ui.tactile else Vector2(-100, 16), Vector2(58, 62) if not Ui.tactile else Vector2(84, 84)); bp.pressed.connect(func(): pause.emit())
	var g := Ui.panneau(Color("252b52"), 26, 24); add_child(g); g.position = Vector2(30, 26); g.size = Vector2(400, 650); var v := Ui.pile(true, 10); g.add_child(v); v.add_child(Ui.label("Classement mondial", 22, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var r := Ui.label(EcranMatch.rang(p.place), 92, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER); v.add_child(r)
	if gain: v.add_child(Ui.label("%+d places" % gain if absi(gain) > 1 else "%+d place" % gain, 24, Color("8ff0bd") if gain > 0 else Color("ff8a7d"), "Black", HORIZONTAL_ALIGNMENT_CENTER)); r.text = EcranMatch.rang(p.place+gain); var t := r.create_tween(); t.tween_interval(.3); t.tween_method(func(x: float): r.text = EcranMatch.rang(int(round(x))), float(p.place+gain), float(p.place), .6)
	var h := Ui.pile(false, 8); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
	for i in Partie.VIES: h.add_child(Ui.image(Ui.ico("coeur"), Vector2(40, 40), Ui.ROUGE if i < p.vies else Color(1, 1, 1, .15)))
	var e := Control.new(); e.custom_minimum_size.y = 6; v.add_child(e)
	for i in range(Donnees.DIVISIONS.size()-1, -1, -1):
		var ici: bool = i == p.division() and p.etape < 30; var fini: bool = p.etape >= (i+1)*Donnees.PAR_DIVISION; var l := Ui.pile(false, 8); v.add_child(l); var n := Ui.label(Donnees.DIVISIONS[i].nom, 21, Ui.OR if ici else (Color("8ff0bd") if fini else Color(1, 1, 1, .4)), "Black"); n.custom_minimum_size = Vector2(130, 46); l.add_child(n)
		for k in Donnees.PAR_DIVISION: var gagne: bool = p.etape > i*Donnees.PAR_DIVISION+k; var la: bool = p.etape == i*Donnees.PAR_DIVISION+k; var im := Ui.image(Ui.ico("coupe" if k == Donnees.PAR_DIVISION-1 else "ballon"), Vector2(34, 34), Color("8ff0bd") if gagne else (Ui.OR if la else Color(1, 1, 1, .18))); im.size_flags_vertical = SIZE_SHRINK_CENTER; l.add_child(im)
	var c := Ui.pile(true, 14); add_child(c); var large := clampf((get_viewport_rect().size.x-2*Ui.marge-470-(110 if Ui.tactile else 90)-26)/2, 490, 640); c.position = Vector2(470, 26); c.size = Vector2(2*large+26, 650); var fin := p.finale(); c.add_child(Ui.label("Finale de division" if fin else "Choisis ta route", 46, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER)); c.add_child(Ui.label("Choisis ton gardien. La victoire rend une vie." if fin else "La récompense est annoncée. La route chaude est plus dure, mais donne un choix de plus.", 20, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER)); var rs := Ui.pile(false, 26); rs.alignment = BoxContainer.ALIGNMENT_CENTER; c.add_child(rs)
	for i in p.routes.size(): _route(rs, i, large)
	add_child(EcranChoix.bandeau(p))
func _route(par: Control, i: int, large: float) -> void:
	var o: Dictionary = p.routes[i]; var chaud: bool = o.chaud; var q := Ui.panneau(Color("6b2a34") if chaud or o.boss else Color("24506a"), 26, 20); q.custom_minimum_size = Vector2(large, 510); par.add_child(q); var v := Ui.pile(true, 12 if o.mods.size() < 3 else 6); larg_txt = large-120; q.add_child(v)
	if o.boss: var hb := Ui.pile(false, 16); v.add_child(hb); hb.add_child(Ui.image(Ui.tete("b_"+o.boss), Vector2(96, 110))); var vb := Ui.pile(true, 0); vb.alignment = BoxContainer.ALIGNMENT_CENTER; hb.add_child(vb); vb.add_child(Ui.label(Donnees.GARDIENS[o.boss].nom, 30, Ui.CREME, "Black")); vb.add_child(_texte(Donnees.GARDIENS[o.boss].txt, 18, 320))
	else: v.add_child(Ui.label("Route chaude" if chaud else "Route calme", 32, Color("ffb066") if chaud else Color("9fd8f0"), "Black", HORIZONTAL_ALIGNMENT_CENTER))
	for m in o.mods: _ligne(v, Donnees.PIMENTS[m].ico, Donnees.PIMENTS[m].nom, Donnees.PIMENTS[m].txt, Ui.CREME if not Donnees.PIMENTS[m].has("lim") else Color("ffd0c4"))
	if o.consigne: _ligne(v, "liste", "Consigne", Donnees.CONSIGNES[o.consigne], Color("ffb066"))
	if o.mods.is_empty() and o.consigne == "" and o.boss == "": _ligne(v, "ballon", "Terrain simple", "Aucune surprise.", Ui.CREME)
	var e := Control.new(); e.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(e); var bas := Ui.pile(false, 12); v.add_child(bas); var pr := Ui.panneau(Color(Ui.ENCRE, .6), 16, 10); pr.size_flags_horizontal = SIZE_EXPAND_FILL; bas.add_child(pr); var h := Ui.pile(false, 12); h.alignment = BoxContainer.ALIGNMENT_CENTER; pr.add_child(h); h.add_child(Ui.image(Ui.ico(Donnees.PRIX[o.prix][1]), Vector2(38, 38), Ui.OR)); h.add_child(Ui.label(Donnees.PRIX[o.prix][0]+("\n+1 choix" if chaud else ""), 20, Ui.OR, "Black"))
	var b := Ui.bouton("Jouer", Ui.OR, 30, Vector2(200, 72)); bas.add_child(b); b.pressed.connect(func(): if not fait: fait = true; pris.emit(i))
func _ligne(v: Control, ico: String, nom: String, txt: String, c: Color) -> void:
	var h := Ui.pile(false, 14); v.add_child(h); h.add_child(Ui.image(Ui.ico(ico), Vector2(46, 46), c)); var w := Ui.pile(true, 0); h.add_child(w); w.add_child(Ui.label(nom, 22, c, "Black")); w.add_child(_texte(txt, 17, larg_txt))
func _texte(t: String, n: int, larg: float) -> Label:
	var l := Ui.label(t, n, Ui.CREME, "Bold"); if Ui.tactile: l.add_theme_font_size_override("font_size", 19)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.custom_minimum_size.x = larg; return l
