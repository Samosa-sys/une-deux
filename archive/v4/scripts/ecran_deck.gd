class_name EcranDeck extends Control
## Course de défi : on compose son deck de six cartes avec un budget. Tout a un prix.
signal pret(cartes, remp)
signal retour
const MAXI := 7
var budget := 20
var cartes: Array = []
var remp := ""
var choisie := 0
var cases: HBoxContainer
var bas: HBoxContainer
var l_budget: Label
var l_info: Label
var b_go: Button
func ouvre(b: int) -> void:
	budget = b; Ui.plein(self); Son.musique("mercato"); var f := ColorRect.new(); f.color = Color("2b2358"); add_child(f); Ui.plein(f); f.draw.connect(func(): for i in 16: for j in 9: f.draw_circle(Vector2(i*150+(j % 2)*75, j*125), 5, Color(1, 1, 1, .05)))
	var d: Array = Profil.deck; cartes = d.duplicate(true) if d.size() == 6 else [1, 2, 2, 3, 3, 4].map(func(v): return {"v": v, "t": ""}); remp = Profil.deck_remp
	var ouv := Profil.ouverts()
	if not remp in ouv: remp = ""
	for c in cartes: if c.t and not c.t in ouv: c.t = ""
	var v := Ui.pile(true, 12); add_child(v); Ui.plein(v); v.offset_left = 40; v.offset_right = -40; v.offset_top = 22; v.offset_bottom = -18
	var h := Ui.pile(false, 20); v.add_child(h); var tv := Ui.pile(true, 0); tv.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(tv); tv.add_child(Ui.label("Compose ton deck", 50, Ui.CREME, "Black")); tv.add_child(Ui.label("Six cartes, un talent ou deux, un remplaçant. À toi de répartir ton budget.", 21, Ui.OR, "Bold"))
	var pb := Ui.panneau(Color(Ui.ENCRE, .85), 20, 16); h.add_child(pb); l_budget = Ui.label("", 34, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER); l_budget.custom_minimum_size.x = 330; pb.add_child(l_budget)
	cases = Ui.pile(false, 22); cases.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(cases); l_info = Ui.label("", 20, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); l_info.custom_minimum_size.y = 28; v.add_child(l_info)
	bas = Ui.pile(false, 26); bas.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(bas)
	var w := Ui.pile(false, 18); w.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(w); var a := Ui.bouton("Retour", Color("4a548a"), 24, Vector2(200, 72)); w.add_child(a); a.pressed.connect(func(): retour.emit()); var z := Ui.bouton("Au hasard", Color("8a5bd0"), 24, Vector2(220, 72), "changer"); w.add_child(z); z.pressed.connect(hasard); b_go = Ui.bouton("En route !", Ui.OR, 32, Vector2(320, 72)); w.add_child(b_go); b_go.pressed.connect(valide)
	_maj()
func cout() -> int:
	var n: int = Donnees.PRIX_REMP[Donnees.REMP[remp].rar] if remp else 0
	for c in cartes: n += c.v+(Donnees.PRIX_TALENT if c.t else 0)
	return n
func valide() -> void:
	if cout() > budget: Ui.saute(l_budget, 1.12, .3); Son.joue("refus", .5); return
	Profil.deck = cartes.duplicate(true); Profil.deck_remp = remp; pret.emit(cartes.duplicate(true), [remp] if remp else [])
func hasard() -> void:
	var ouv := Profil.ouverts(); var rs: Array = Donnees.REMP.keys().filter(func(id): return id in ouv and Donnees.PRIX_REMP[Donnees.REMP[id].rar] <= 4); var ts: Array = Donnees.TALENTS.keys().filter(func(id): return id in ouv)
	cartes = []; remp = rs.pick_random() if rs.size() else ""
	for i in 6: cartes.append({"v": 1, "t": ""})
	if ts.size(): cartes.pick_random().t = ts.pick_random()
	while cout() < budget and cartes.any(func(c): return c.v < MAXI): var c: Dictionary = cartes.pick_random(); if c.v < MAXI: c.v += 1
	cartes.sort_custom(func(x, y): return x.v < y.v); _maj()
func _dit(t: String) -> void: l_info.text = t
func _maj() -> void:
	var r := budget-cout(); l_budget.text = "Reste %d sur %d" % [r, budget] if r >= 0 else "%d de trop !" % -r; l_budget.add_theme_color_override("font_color", Ui.OR if r >= 0 else Color("ff8a7d")); b_go.disabled = r < 0
	for c in cases.get_children(): c.queue_free()
	for c in bas.get_children(): c.queue_free()
	for i in cartes.size():
		var q: Dictionary = cartes[i]; var v := Ui.pile(true, 8); cases.add_child(v); var c := CarteUI.joueur(q); c.choisie = i == choisie; v.add_child(c); c.cliquee.connect(func(_c): choisie = i; Son.joue("clic", .5); _maj()); c.survolee.connect(func(_c, oui): _dit(Donnees.TALENTS[q.t].nom+" : "+Donnees.TALENTS[q.t].txt if oui and q.t else ""))
		var h := Ui.pile(false, 8); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
		for d in [-1, 1]: var b := Ui.bouton("−" if d < 0 else "+", Color("4a548a"), 30, Vector2(74, 54)); b.disabled = q.v+d < 1 or q.v+d > MAXI; h.add_child(b); b.pressed.connect(func(): q.v += d; choisie = i; _maj())
	var ouv := Profil.ouverts(); var pt := Ui.panneau(Color(Ui.ENCRE, .7), 22, 16); pt.custom_minimum_size.x = 430; bas.add_child(pt); var vt := Ui.pile(true, 10); pt.add_child(vt); vt.add_child(Ui.label("Talent de la carte choisie  (%d points)" % Donnees.PRIX_TALENT, 19, Ui.OR, "Black")); var gt := GridContainer.new(); gt.columns = 5; gt.add_theme_constant_override("h_separation", 10); gt.add_theme_constant_override("v_separation", 10); vt.add_child(gt)
	for id in Donnees.TALENTS:
		var o: bool = id in ouv; var t: Dictionary = Donnees.TALENTS[id]; var b := Ui.bouton("", Ui.OR if cartes[choisie].t == id else (Color("35607f") if o else Color("23284a")), 26, Vector2(70, 66), t.ico if o else "cadenas"); b.add_theme_constant_override("icon_max_width", 34); gt.add_child(b)
		b.mouse_entered.connect(func(): _dit(t.nom+" : "+t.txt if o else "Talent à débloquer en terminant des campagnes")); b.mouse_exited.connect(func(): _dit(""))
		if o: b.pressed.connect(func(): cartes[choisie].t = "" if cartes[choisie].t == id else id; _maj())
	var pr := Ui.panneau(Color(Ui.ENCRE, .7), 22, 16); pr.size_flags_horizontal = SIZE_EXPAND_FILL; bas.add_child(pr); var vr := Ui.pile(true, 10); pr.add_child(vr); vr.add_child(Ui.label("Ton remplaçant", 19, Ui.OR, "Black")); var sc := ScrollContainer.new(); sc.size_flags_vertical = SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; vr.add_child(sc); var gr := GridContainer.new(); gr.columns = 11; gr.add_theme_constant_override("h_separation", 12); gr.add_theme_constant_override("v_separation", 10); sc.add_child(gr)
	for id in Donnees.REMP:
		if not id in ouv: continue
		var m := Control.new(); m.custom_minimum_size = Vector2(78, 130); gr.add_child(m); var c := CarteUI.remp(id); c.scale = Vector2(.48, .48); c.pivot_offset = Vector2.ZERO; c.choisie = remp == id; m.add_child(c); var px: int = Donnees.PRIX_REMP[Donnees.REMP[id].rar]; var l := Ui.label("%d points" % px, 14, Ui.OR if remp == id else Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER); l.position = Vector2(0, 107); l.size = Vector2(76, 20); m.add_child(l)
		c.cliquee.connect(func(_c): remp = "" if remp == id else id; Son.joue("clic", .5); _maj()); c.survolee.connect(func(_c, oui): _dit(Donnees.REMP[id].nom+" : "+Donnees.REMP[id].txt if oui else ""))
