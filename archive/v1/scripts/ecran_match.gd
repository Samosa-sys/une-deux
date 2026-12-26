class_name EcranMatch extends Control
## Le match : main en bas, banc en haut, défense à gauche, bouton TIRER à droite.
signal fini(gagne)
signal pause
var p: Partie
var table: Table3D
var occupe := true
var mode_change := false
var main: Array[CarteUI] = []
var banc: Array[CarteUI] = []
var couche_cartes: Control
var haut: Control
var l_points: Label
var l_elan: Label
var l_bonus: Label
var b_tir: Button
var b_change: Button
var l_actions: HBoxContainer
var l_pv: Label
var barre: ProgressBar
var pv_vu := 0.0
var l_risque: Label
var defs := {}
var jauge: Control
var tete_defense: CarteUI
var info: PanelContainer
var info_t: Label
var bulle: PanelContainer
var bulle_t: Label
var points_vus := 0.0
var elan_vu := 0
var voyante: Array[CarteUI] = []
var vit := 1.0
var termine := false
var gele := false          # une fenêtre est ouverte par-dessus
var pan_def: Control

func ouvre(partie: Partie, t: Table3D) -> void:
	p = partie; table = t; vit = Profil.opt.vitesse; table.vit = vit; Ui.plein(self); mouse_filter = MOUSE_FILTER_PASS
	table.lieu(p.echelon); table.garde(p.boss, p.gardien); table.range_table(); p.coup_denvoi(); if Profil.tuto == 0: p.defense.sort_custom(func(a, _b): return a == "tacle")
	_construire(); Son.musique("match"); Son.chaleur(0)
	for c in p.equipe: Profil.colle("joueurs", c.n)
	await _intro(); await _donner(p.main.duplicate(), true); _maj(); occupe = false; _tuto()
func _attends(s: float) -> void: await get_tree().create_timer(s/vit).timeout
func _construire() -> void:
	# --- gardien et objectif
	var g := Ui.panneau(); add_child(g); Ui.ancre(g, Vector2(1, 0), Vector2(-500, 16), Vector2(414, 126)); var h := Ui.pile(false, 14); g.add_child(h)
	if p.mode == "defi": h.add_child(Ui.image(Ui.ico("defi"), Vector2(84, 84), Ui.OR))
	else: h.add_child(Ui.image(Ui.tete("b_"+p.boss if p.boss else "g_%d" % (hash(p.gardien) % 4)), Vector2(84, 92)))
	var v := Ui.pile(true, 4); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v); v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(Ui.label("Défi du jour" if p.mode == "defi" else (Donnees.GARDIENS[p.boss].nom if p.boss else "Gardien : "+p.gardien), 24, Ui.OR if p.boss else Ui.CREME, "Black"))
	if p.mode == "defi": l_pv = Ui.label("0", 40, Ui.OR, "Black"); v.add_child(l_pv)
	else:
		barre = ProgressBar.new(); barre.show_percentage = false; barre.custom_minimum_size = Vector2(0, 30); barre.max_value = p.pv_max; barre.value = p.pv_max; barre.add_theme_stylebox_override("background", Ui.boite(Color("0c0e22"), 15)); barre.add_theme_stylebox_override("fill", Ui.boite(Ui.ROUGE, 15)); v.add_child(barre)
		l_pv = Ui.label("", 20, Color.WHITE, "Black", HORIZONTAL_ALIGNMENT_CENTER); barre.add_child(l_pv); Ui.plein(l_pv); pv_vu = p.pv_max
		if p.boss: var r := Ui.label(Donnees.GARDIENS[p.boss].txt, 15, Ui.CREME, "SemiBold"); r.autowrap_mode = TextServer.AUTOWRAP_WORD; r.custom_minimum_size.x = 270; v.add_child(r)
	var bp := Ui.bouton("", Color("35406b"), 26, Vector2(58, 58), "pause"); add_child(bp); Ui.ancre(bp, Vector2(1, 0), Vector2(-74, 16), Vector2(58, 62)); bp.pressed.connect(func(): pause.emit())
	# --- où on en est
	var e := Ui.panneau(); add_child(e); Ui.ancre(e, Vector2.ZERO, Vector2(16, 16), Vector2(286, 100)); var ev := Ui.pile(true, 6); e.add_child(ev)
	if p.mode == "defi": ev.add_child(Ui.label("Le plus de points", 21, Ui.CREME, "Black")); ev.add_child(Ui.label("en 5 actions", 19, Ui.GRIS.lightened(.3), "Bold"))
	else:
		ev.add_child(Ui.label("%d. %s" % [p.echelon+1, Donnees.ECHELONS[p.echelon].nom if p.echelon < 8 else "Au-delà"], 21, Ui.CREME, "Black")); var m := Ui.pile(false, 8); ev.add_child(m)
		for i in 3: m.add_child(Ui.image(Ui.ico("etoile" if i == 2 else "ballon"), Vector2(28, 28), Ui.OR if i == p.manche else (Ui.VERT if i < p.manche else Color(1, 1, 1, .25))))
		var sp := Control.new(); sp.size_flags_horizontal = SIZE_EXPAND_FILL; m.add_child(sp); m.add_child(Ui.image(Ui.ico("piece"), Vector2(26, 26), Ui.OR)); m.add_child(Ui.label(str(p.pieces), 24, Ui.OR, "Black"))
	# --- défense
	var d := Ui.panneau(); pan_def = d; add_child(d); Ui.ancre(d, Vector2(0, 0), Vector2(16, 178), Vector2(206, 240)); var dv := Ui.pile(true, 7); d.add_child(dv); dv.add_child(Ui.label("Prochaine passe", 17, Ui.CREME, "Bold")); l_risque = Ui.label("", 27, Color.WHITE, "Black"); dv.add_child(l_risque)
	var ji := Control.new(); ji.custom_minimum_size = Vector2(170, 12); dv.add_child(ji); jauge = ji; ji.draw.connect(_dessine_jauge)
	for k in ["tacle", "pressing", "faute", "vent"]:
		var r := Ui.pile(false, 10); dv.add_child(r); r.add_child(Ui.image(Ui.ico(k), Vector2(27, 27), {"tacle": Color("ff6a5c"), "pressing": Color("c39bff"), "faute": Color("5fe0a0"), "vent": Color("a8c0dd")}[k])); var l := Ui.label("", 20, Ui.CREME, "ExtraBold"); r.add_child(l); defs[k] = l
	# --- cartes
	couche_cartes = Control.new(); couche_cartes.mouse_filter = MOUSE_FILTER_IGNORE; add_child(couche_cartes); Ui.plein(couche_cartes)
	# --- score et tir
	var s := Ui.pile(false, 8); add_child(s); Ui.ancre(s, Vector2(1, 1), Vector2(-346, -236), Vector2(330, 86)); s.alignment = BoxContainer.ALIGNMENT_END
	for k in 2:
		var q := PanelContainer.new(); var sb := Ui.boite([Ui.BLEU, Ui.ROUGE][k], 18); sb.set_content_margin_all(8); q.add_theme_stylebox_override("panel", sb); q.custom_minimum_size = Vector2(142 if k == 0 else 118, 86); s.add_child(q); var qv := Ui.pile(true, -6); qv.alignment = BoxContainer.ALIGNMENT_CENTER; q.add_child(qv)
		var l := Ui.label("0", 42, Color.WHITE, "Black", HORIZONTAL_ALIGNMENT_CENTER); qv.add_child(l); qv.add_child(Ui.label(["points", "élan"][k], 16, Color(1, 1, 1, .85), "Bold", HORIZONTAL_ALIGNMENT_CENTER))
		if k == 0: l_points = l; s.add_child(Ui.contour(Ui.label("×", 40, Ui.CREME, "Black")))
		else: l_elan = l
	b_tir = Ui.bouton("TIRER", Ui.OR, 40, Vector2(330, 112)); add_child(b_tir); Ui.ancre(b_tir, Vector2(1, 1), Vector2(-346, -138), Vector2(330, 118)); b_tir.pressed.connect(tirer)
	l_bonus = Ui.contour(Ui.label("", 24, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_RIGHT), 9); add_child(l_bonus); Ui.ancre(l_bonus, Vector2(1, 1), Vector2(-446, -274), Vector2(430, 34))
	var a := Ui.pile(true, 10); add_child(a); Ui.ancre(a, Vector2(0, 1), Vector2(16, -186), Vector2(250, 170)); a.alignment = BoxContainer.ALIGNMENT_END
	var ap := Ui.panneau(Color(Ui.ENCRE, .86), 18, 10); a.add_child(ap); var av := Ui.pile(true, 4); ap.add_child(av); av.add_child(Ui.label("Actions restantes", 16, Ui.CREME, "Bold")); l_actions = Ui.pile(false, 6); av.add_child(l_actions)
	b_change = Ui.bouton("Changer", Color("4fb6a8"), 23, Vector2(250, 66), "changer"); a.add_child(b_change); b_change.pressed.connect(_bouton_changer)
	_faire_banc()
	info = Ui.panneau(Color(Ui.ENCRE, .95), 16, 14); info_t = Ui.label("", 20, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); info.add_child(info_t); info.visible = false; info.mouse_filter = MOUSE_FILTER_IGNORE; info.z_index = 60; add_child(info)
	haut = Control.new(); haut.mouse_filter = MOUSE_FILTER_IGNORE; haut.z_index = 40; add_child(haut); Ui.plein(haut)
	bulle = Ui.panneau(Ui.CREME, 20, 20); bulle.z_index = 70; bulle_t = Ui.label("", 23, Ui.ENCRE, "ExtraBold", HORIZONTAL_ALIGNMENT_CENTER); bulle_t.autowrap_mode = TextServer.AUTOWRAP_WORD; bulle_t.custom_minimum_size = Vector2(640, 0); bulle.add_child(bulle_t); bulle.visible = false; bulle.mouse_filter = MOUSE_FILTER_IGNORE; add_child(bulle)
	resized.connect(func(): _ranger(.0))
func _faire_banc() -> void:
	for c in banc: c.queue_free()
	banc.clear()
	for i in p.banc.size():
		var c := CarteUI.remp(p.banc[i].id, p.banc[i].n); c.scale = Vector2(.56, .56); c.pivot_offset = Vector2.ZERO; add_child(c); c.position = Vector2(318+i*94, 14); banc.append(c)
		c.survolee.connect(func(q, oui): _info(Donnees.REMP[q.data].nom+"\n"+Donnees.texte_remp(q.data, q.n) if oui else "", q.global_position+Vector2(44, 138), false))
func _info(t: String, pos := Vector2.ZERO, dessus := true) -> void:
	info.visible = t != ""
	if t == "": return
	info_t.text = t; info.reset_size(); var s := info.get_combined_minimum_size(); info.position = Vector2(clampf(pos.x-s.x/2, 10, size.x-s.x-10), pos.y-(s.y if dessus else 0.0))
func _dessine_jauge() -> void:
	var r := p.risque() if p.chaine.size() else 0.0; jauge.draw_style_box(Ui.boite(Color("0c0e22"), 6), Rect2(0, 0, 170, 12))
	if r > 0: jauge.draw_style_box(Ui.boite(_couleur_risque(r), 6), Rect2(0, 0, maxf(12, 170*minf(1, r*2)), 12))
static func _couleur_risque(r: float) -> Color: return Color("5fe0a0") if r < .1 else (Ui.OR if r < .2 else (Color("ff9d4a") if r < .3 else Color("ff5f50")))
static func texte_risque(r: float) -> String: return "Sans risque" if r <= 0 else "Risque : %d %%" % maxi(1, roundi(r*100))

# ---------------------------------------------------------------- main
func _ranger(d := .25) -> void:
	var n := main.size(); var larg := minf(158.0*n, size.x-2*372); var pas := larg/maxf(1, n)
	for i in n:
		var c := main[i]; var k := i-(n-1)/2.0; c.move_to_front(); var y := size.y-CarteUI.T.y-14+absf(k)*absf(k)*3.0-(26 if c.choisie else 0)
		if d <= 0: c.position = Vector2(size.x/2+k*pas-78, y); c.repos = c.position
		else: c.va(Vector2(size.x/2+k*pas-78, y), k*.028, d/vit)
func _donner(cartes: Array, debut := false) -> void:
	for q in cartes:
		var c := CarteUI.joueur(q); c.glissable = true; couche_cartes.add_child(c); c.position = Vector2(-180, size.y-300); c.rotation = -.6; main.append(c)
		c.cliquee.connect(_clic); c.survolee.connect(_survol); c.lachee.connect(_lache); Son.joue("retourne", .45, 1.0+.05*main.size()); _trier(); _ranger(.28); await _attends(.07 if debut else .05)
func _trier() -> void: main.sort_custom(func(a, b): return a.data.v < b.data.v or (a.data.v == b.data.v and a.data.p > b.data.p))
func _indice(c: CarteUI) -> int:
	for i in p.main.size(): if is_same(p.main[i], c.data): return i
	return -1
func _survol(c: CarteUI, oui: bool) -> void:
	if not oui or c.glisse: _info(""); if not oui and c in main and not c.glisse: c.va(c.repos, c.angle, .14)
	if not oui: return
	Son.joue("survol", .4); c.move_to_front(); var r := c.repos; c.leve(r.y-22)
	if mode_change: return
	var g := p.apercu(c.data); var t: String = {"envoi": "Coup d'envoi", "avant": "Passe vers l'avant", "unedeux": "UNE-DEUX !", "retrait": "Passe en retrait"}[g.g]; t += "\n+%d points" % g.p+("   +%d élan" % g.e if g.e > 0 else ("   %d élan" % g.e if g.e < 0 else "   élan inchangé"))+"\nTir à %s" % Ui.nombre(g.valeur)
	if c.data.e != "": t += "\n"+Donnees.EDITIONS[c.data.e]
	_info(t, Vector2(r.x+78, r.y-34))
func _clic(c: CarteUI) -> void:
	if mode_change: c.choisie = not c.choisie; Son.joue("clic", .6); _ranger(.12); _maj_changer(); return
	jouer(c)
func _lache(c: CarteUI) -> void:
	if not mode_change and c.position.y < size.y-CarteUI.T.y-110: jouer(c)
	else: _ranger(.2)
func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or gele or not is_visible_in_tree(): return
	var k: int = e.physical_keycode; if k in [KEY_SPACE, KEY_ENTER, KEY_C, KEY_ESCAPE]: get_viewport().set_input_as_handled()
	if k >= KEY_1 and k <= KEY_9 and k-KEY_1 < main.size(): _clic(main[k-KEY_1])
	elif k == KEY_SPACE or k == KEY_ENTER: (_bouton_changer if mode_change else tirer).call()
	elif k == KEY_C: _bouton_changer()
	elif k == KEY_ESCAPE:
		if mode_change: _annule_changer()
		else: pause.emit()

# ---------------------------------------------------------------- coups
func jouer(c: CarteUI) -> void:
	if occupe or not c in main: return
	var i := _indice(c)
	if i < 0: return
	occupe = true; _info(""); bulle.visible = false; main.erase(c); c.actif = false; c._coupe(); var ev := p.passe(i); await _derouler(ev, c)
	if termine: return
	occupe = false; _maj()
	if p.actions > 0 and p.main.is_empty() and p.chaine.size(): tirer()
	else: _tuto()
func tirer() -> void:
	if occupe or p.chaine.is_empty(): return
	occupe = true; bulle.visible = false; await _derouler(p.tirer(), null)
	if is_inside_tree() and not termine and p.actions > 0 and (p.mode == "defi" or p.pv > 0): occupe = false; _maj(); _tuto()
func _derouler(ev: Array, carte: CarteUI) -> void:
	for e in ev:
		match e.t:
			"pose":
				var pos := table.emplacement(e.c.v); var but := table.ecran(pos)-CarteUI.T/2; Son.joue("vent", .35); var t := carte.create_tween().set_parallel(); t.tween_property(carte, "position", but, .16/vit).set_ease(Tween.EASE_IN); t.tween_property(carte, "scale", Vector2(.42, .36), .16/vit); t.tween_property(carte, "rotation", 0.0, .16/vit); _ranger(.2); await t.finished
				carte.queue_free(); table.pose(e.c, pos); Son.joue("pose", .9)
				if p.chaine.size() == 1 or table.poses.size() == 1: await table.engage(); Son.joue("frappe", .3, 1.3)
				else: Son.joue("frappe", .35, 1.2); await table.passe_vers(table.poses.size()-1, e.elan)
				Son.note(e.elan-1, e.g == "unedeux"); var ec := table.ecran(pos+Vector3(0, 1.5, 0))
				if e.g == "unedeux": Ui.flotte(haut, ec+Vector2(0, -40), "UNE-DEUX !", Ui.OR, 46); table.poussiere(pos+Vector3(0, .5, 0), Ui.OR, 14)
				_compteurs(e.points, e.elan)
				for s in e.src:
					var b := banc[s.i]; Ui.saute(b, 1.2, .24); var tx := ("+%d" % s.p if s.p else "")+(" " if s.p and s.e else "")+("+%d élan" % s.e if s.e else ""); Ui.flotte(haut, b.position+Vector2(44, 146), tx, Color("9fc4ff") if s.p else Color("ff9d8f"), 28); Son.joue("magie", .22, 1.0+.1*s.i); await _attends(.13)
			"defense": await _defense(e)
			"perdu":
				if e.valeur >= 60: Son.joue("oh", .9)
				Ui.flotte(haut, Vector2(size.x/2, size.y*.42), "Ballon perdu !", Color("ff8a7d"), 54); Ui.flotte(haut, Vector2(size.x/2, size.y*.42+52), "%s points envolés" % Ui.nombre(e.valeur), Ui.CREME, 28); _compteurs(0, 0); await _attends(.75); table.range_table()
			"pioche": await _donner(e.c)
			"tir": await _tir(e, ev)
			"soin":
				Ui.flotte(haut, Vector2(size.x-290, 170), "Il récupère %s" % Ui.nombre(e.v), Color("ff9d8f"), 26); _pv(.4); await _attends(.4)
			"action": Son.chaleur(0); table.replace_gardien(); _voyante()
			"gagne": termine = true; await _attends(.2); fini.emit(true)
			"fini": termine = true; await _attends(.5); Son.joue("sifflet_fin", .8); await _attends(1.0); fini.emit(false)
func _defense(e: Dictionary) -> void:
	for v in voyante.duplicate(): if voyante.size(): voyante.pop_front().queue_free(); break
	var c := CarteUI.defense(e.d); c.dos = true; c.actif = false; c.mouse_filter = MOUSE_FILTER_IGNORE; haut.add_child(c); c.position = Vector2(40, 210); c.scale = Vector2(.5, .5); var ec := table.ecran(table.ballon.position)
	var but := Vector2(clampf(ec.x+70, 260, size.x-560), clampf(ec.y-300, 150, 300)); await c.va(but, 0, .17/vit, .92).finished; Son.joue("retourne", .7); await c.retourne(.17/vit); var t := ""; var co := Ui.CREME; var pause_ := .16
	match e.effet:
		"vent": Son.joue("vent", .5); t = "+%d" % e.p if e.p else ""; pause_ = .13
		"faute": Son.joue("sifflet", .45); Son.joue("faute", .6); t = "Coup franc ! +%d" % e.p; co = Color("8ff0bd"); pause_ = .45
		"pressing": Son.joue("pressing", .8); t = "-1 élan"; co = Color("cdb0ff"); pause_ = .35; table.secousse = .12
		"rate": Son.joue("arret", .4); t = "Raté !"; co = Ui.VERT.lightened(.4); pause_ = .35
		"kine", "glisse": Son.joue("magie", .6); t = "Sauvé !"; co = Ui.OR; pause_ = .55
		"tacle": Son.joue("tacle", 1.0); Son.chaleur(0); _flash(); Ui.saute(c, 1.25, .3); await table.tacle(); pause_ = .2
	if t: Ui.flotte(haut, but+Vector2(78, 236), t, co, 34)
	if e.effet != "tacle": _compteurs(e.points, e.elan)
	await _attends(pause_); var w := c.create_tween().set_parallel(); w.tween_property(c, "modulate:a", 0.0, .14); w.tween_property(c, "position:y", but.y-50, .14); w.chain().tween_callback(c.queue_free)
func _flash() -> void:
	var f := ColorRect.new(); f.color = Color(.85, .1, .08, .32); f.mouse_filter = MOUSE_FILTER_IGNORE; haut.add_child(f); Ui.plein(f); var t := f.create_tween(); t.tween_property(f, "modulate:a", 0.0, .35); t.tween_callback(f.queue_free)
func _tir(e: Dictionary, ev: Array) -> void:
	for s in e.bonus.src:
		var b := banc[s.i]; Ui.saute(b, 1.2, .24); var tx := "×%s" % str(s.m).replace(".0", "").replace(".", ",") if s.m > 1 else ("+%d" % s.p if s.p else "+%d élan" % s.e); Ui.flotte(haut, b.position+Vector2(44, 146), tx, Ui.OR, 32); Son.joue("magie", .3, 1.1); await _attends(.18)
	_compteurs(e.points+e.bonus.p, e.elan+e.bonus.e, false); var gagne: bool = ev.any(func(x): return x.t == "gagne") or p.mode == "defi"; var force_ := clampf(e.valeur/maxf(1.0, p.pv_max if p.mode != "defi" else 1500.0), 0, 1)
	var g := Ui.contour(Ui.label("0", 110, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER), 22); haut.add_child(g); g.size = Vector2(900, 140); g.position = Vector2(size.x/2-450, size.y*.3); g.pivot_offset = g.size/2; var duree := (.45+.35*force_)/vit
	var t := create_tween(); t.tween_method(func(k: float): g.text = Ui.nombre(int(e.valeur*k)); g.scale = Vector2.ONE*(.7+.5*k); Son.joue("compte", .35, .8+.9*k), 0.0, 1.0, duree).set_ease(Tween.EASE_IN_OUT); await t.finished
	Son.joue("frappe", 1.0, .95); await table.tir(gagne, force_); _pv(.35)
	if gagne: Son.joue("but", 1.0); _annonce("BUT !"); table.celebre(); confettis(); Son.chaleur(10); _barre_tremble(); await _attends(1.5 if p.mode != "defi" else .9)
	else: Son.joue("arret", .9); Son.joue("oh", .55, 1.1); _barre_tremble(); await _attends(.5)
	var f := g.create_tween(); f.tween_property(g, "modulate:a", 0.0, .2); f.tween_callback(g.queue_free); _compteurs(0, 0); _actions()
	if not gagne or p.mode == "defi": table.range_table(); await _attends(.15)
func _barre_tremble() -> void: if barre: Ui.saute(barre, 1.06, .3)
func _annonce(t: String) -> void:
	var l := Ui.contour(Ui.label(t, 170, Color.WHITE, "Black", HORIZONTAL_ALIGNMENT_CENTER), 30, Ui.ROUGE); haut.add_child(l); l.size = Vector2(1200, 220); l.position = Vector2(size.x/2-600, size.y*.46); l.pivot_offset = l.size/2; l.scale = Vector2(.2, .2); l.rotation = -.05
	var w := l.create_tween(); w.tween_property(l, "scale", Vector2.ONE, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.tween_interval(.9); w.tween_property(l, "modulate:a", 0.0, .25); w.tween_callback(l.queue_free)
func confettis() -> void:
	for k in 2:
		var c := CPUParticles2D.new(); c.amount = 90; c.one_shot = true; c.explosiveness = .9; c.lifetime = 2.4; c.position = Vector2(size.x*(.08 if k == 0 else .92), size.y*.75); c.direction = Vector2(.5 if k == 0 else -.5, -1); c.spread = 28; c.initial_velocity_min = 700; c.initial_velocity_max = 1350; c.gravity = Vector2(0, 1100); c.angular_velocity_min = -500; c.angular_velocity_max = 500; c.scale_amount_min = 8; c.scale_amount_max = 17; c.damping_min = 60; c.damping_max = 120
		var g := Gradient.new(); g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT; g.offsets = [0, .2, .4, .6, .8]; g.colors = [Ui.ROUGE, Ui.OR, Ui.BLEU, Ui.CREME, Ui.VERT]; c.color_initial_ramp = g; haut.add_child(c); c.emitting = true; c.finished.connect(c.queue_free)
func _intro() -> void:
	var b := Ui.panneau(Color(Ui.ROUGE if p.boss else Ui.ENCRE, .95), 26, 26); haut.add_child(b); var h := Ui.pile(false, 26); b.add_child(h)
	if p.mode != "defi": h.add_child(Ui.image(Ui.tete("b_"+p.boss if p.boss else "g_%d" % (hash(p.gardien) % 4)), Vector2(170, 200)))
	var v := Ui.pile(true, 6); v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v); v.add_child(Ui.label("DÉFI DU JOUR" if p.mode == "defi" else ("GRAND MATCH" if p.boss else "Match %d" % (p.manche+1)), 26, Ui.OR, "Black")); v.add_child(Ui.label("5 actions" if p.mode == "defi" else (Donnees.GARDIENS[p.boss].nom if p.boss else p.gardien), 58, Ui.CREME, "Black"))
	v.add_child(Ui.label("Marque le plus de points possible" if p.mode == "defi" else "Fais %s points pour marquer" % Ui.nombre(p.pv_max), 27, Ui.CREME, "Bold"))
	if p.boss: v.add_child(Ui.label(Donnees.GARDIENS[p.boss].txt, 24, Ui.OR, "ExtraBold"))
	b.reset_size(); var s := b.get_combined_minimum_size(); b.position = Vector2(size.x/2-s.x/2, size.y*.36-s.y/2); b.pivot_offset = s/2; b.scale = Vector2(.3, .3); Son.joue("sifflet", .5); Son.joue("oh", .3, 1.25)
	var t := b.create_tween(); t.tween_property(b, "scale", Vector2.ONE, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_interval((1.9 if p.boss else 1.0)/vit); t.tween_property(b, "scale", Vector2(1.1, 0), .16); await t.finished; b.queue_free()

# ---------------------------------------------------------------- changements
func _bouton_changer() -> void:
	if occupe: return
	if not mode_change:
		if p.changements <= 0: Son.joue("refus", .5); return
		mode_change = true; bulle.visible = false; _maj_changer(); _info("Touche les cartes à remplacer", Vector2(size.x/2, size.y-280)); return
	var l := []
	for c in main: if c.choisie: l.append(c)
	if l.is_empty(): _annule_changer(); return
	mode_change = false; _info(""); occupe = true; var idx := l.map(func(c): return _indice(c)); var ev := p.changer(idx)
	for c in l: main.erase(c); c.actif = false; c._coupe(); var t: Tween = c.create_tween(); t.tween_property(c, "position", c.position+Vector2(0, 320), .18); t.tween_callback(c.queue_free)
	Son.joue("vent", .6); await _attends(.12); await _derouler(ev, null); occupe = false; _maj(); _tuto()
func _annule_changer() -> void:
	mode_change = false; _info("")
	for c in main: c.choisie = false
	_ranger(.15); _maj()
func _maj_changer() -> void:
	var n := main.filter(func(c): return c.choisie).size(); b_change.text = ("Valider (%d)" % n if n else "Annuler") if mode_change else "Changer  ×%d" % p.changements; b_change.disabled = not mode_change and p.changements <= 0

# ---------------------------------------------------------------- affichage
func _compteurs(pts: int, el: int, tir := true) -> void:
	if pts != int(points_vus): Ui.saute(l_points.get_parent().get_parent(), 1.1, .2)
	if el != elan_vu: Ui.saute(l_elan.get_parent().get_parent(), 1.16, .24)
	create_tween().tween_method(func(v: float): points_vus = v; l_points.text = Ui.nombre(int(round(v))), points_vus, float(pts), .16/vit); elan_vu = el; l_elan.text = str(el); Son.chaleur(el)
	if tir: _bouton_tir()
func _bouton_tir() -> void:
	var v := p.valeur(); var vide := p.chaine.is_empty(); b_tir.disabled = vide; b_tir.text = "TIRER" if vide else "TIRER  %s" % Ui.nombre(v); b_tir.add_theme_font_size_override("font_size", 40 if v < 1000 else 33)
	var b := p.bonus_tir(p.chaine); var t := []
	if not vide and p.chaine[-1].p == "A": t.append("Attaquant ×%d" % (3 if p.nb("buteuse") else 2))
	for s in b.src: t.append("%s %s" % [Donnees.REMP[p.banc[s.i].id].nom, "×"+str(s.m).replace(".0", "").replace(".", ",") if s.m > 1 else ("+%d" % s.p if s.p else "+%d élan" % s.e)])
	l_bonus.text = "" if t.is_empty() else (t[0] if t.size() == 1 else "%s  +%d bonus" % [t[0], t.size()-1])
	if not vide and p.mode != "defi" and v >= p.pv: b_tir.text = "BUT !  %s" % Ui.nombre(v); if not b_tir.has_meta("bat"): b_tir.set_meta("bat", true); b_tir.pivot_offset = b_tir.size/2; var w := b_tir.create_tween().set_loops(); w.tween_property(b_tir, "scale", Vector2(1.05, 1.05), .28); w.tween_property(b_tir, "scale", Vector2.ONE, .28); b_tir.set_meta("tw", w)
	elif b_tir.has_meta("bat"): b_tir.get_meta("tw").kill(); b_tir.remove_meta("bat"); b_tir.scale = Vector2.ONE
func _pv(d: float) -> void:
	if p.mode == "defi": create_tween().tween_method(func(v: float): pv_vu = v; l_pv.text = Ui.nombre(int(v)), pv_vu, float(p.pv), d); return
	create_tween().tween_method(func(v: float): pv_vu = v; barre.value = v; l_pv.text = "Reste %s" % Ui.nombre(int(ceil(v))), pv_vu, float(p.pv), d)
func _actions() -> void:
	for c in l_actions.get_children(): c.queue_free()
	for i in maxi(4 if p.mode != "defi" else 5, p.actions): l_actions.add_child(Ui.image(Ui.ico("ballon"), Vector2(38, 38), Color.WHITE if i < p.actions else Color(1, 1, 1, .16)))
func _maj() -> void:
	_bouton_tir(); _actions(); _maj_changer(); if barre: l_pv.text = "Reste %s" % Ui.nombre(p.pv)
	var cache := p.boss == "brume"; var r := p.risque() if p.chaine.size() else 0.0
	if cache: l_risque.text = "???"; l_risque.modulate = Color("c39bff")
	else: l_risque.text = texte_risque(r); l_risque.modulate = _couleur_risque(r)
	l_risque.add_theme_font_size_override("font_size", 25)
	for k in defs: defs[k].text = ("?  " if cache else "%d  " % p.defense.count(k))+{"tacle": "tacle", "pressing": "pressing", "faute": "faute", "vent": "dans le vent"}[k]+("s" if not cache and p.defense.count(k) > 1 and k in ["tacle", "faute"] else "")
	jauge.queue_redraw()
	if voyante.is_empty() and p.chaine.is_empty(): _voyante()
func _voyante() -> void:
	for v in voyante: v.queue_free()
	voyante.clear()
	if p.nb("voyante") == 0: return
	for i in mini(2, p.defense.size()): var c := CarteUI.defense(p.defense[-1-i]); c.actif = false; c.scale = Vector2(.4, .4); c.pivot_offset = Vector2.ZERO; add_child(c); c.position = Vector2(232+i*68, 190); voyante.append(c)

# ---------------------------------------------------------------- premiers pas
const LECONS := ["Pose une carte pour lancer l'action.\nCommence petit : il faut monter !", "Pose un chiffre plus haut :\nton élan grimpe, et l'élan multiplie tout.", "Après chaque passe, la défense retourne une carte.\nUn tacle, et tout s'envole !", "Deux fois le même chiffre : UNE-DEUX, +2 élan.\nFinir par un attaquant rouge double le tir.", "Le bouton jaune encaisse tes points.\nTire quand tu veux… ou tente une passe de plus !"]
func _tuto() -> void:
	if Profil.tuto > 4 or p.mode == "defi" or occupe: return
	var n := p.chaine.size(); var e: int = Profil.tuto
	if e == 0 and n >= 1: e = 1
	if e == 1 and n >= 2: e = 2
	elif e == 2 and n >= 3: e = 3
	elif e == 3 and n >= 4: e = 4
	elif e == 4 and n == 0: e = 99
	Profil.tuto = e
	if e > 4: bulle.visible = false; Profil.sauver(); return
	if n == 0 and e > 0: bulle.visible = false; return
	bulle_t.text = LECONS[e]; bulle.reset_size(); bulle.visible = true; await get_tree().process_frame; var s := bulle.size; bulle.position = Vector2(size.x/2-s.x/2, size.y-278-s.y); Ui.saute(bulle, 1.06, .3)
	if e == 2: Ui.saute(pan_def, 1.12, .5)
	if e == 4: Ui.saute(b_tir, 1.12, .5)
