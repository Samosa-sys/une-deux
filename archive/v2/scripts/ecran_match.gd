class_name EcranMatch extends Control
## Le match : on glisse une carte sur une case, on bat les adversaires ou on lance le dé, on tire quand on veut.
signal fini(gagne)
signal pause
signal aide
var p: Partie
var table: Table3D
var vit := 1.0
var occupe := true
var termine := false
var gele := false              # une fenêtre est ouverte par-dessus
var main: Array[CarteUI] = []
var banc: Array[CarteUI] = []
var sel: CarteUI               # carte choisie (clic) ou tenue (glisser)
var survol: CarteUI
var cible := -1                # case sous le pointeur
var attente := []              # coup demandé pendant une animation
var verdicts := {}             # case -> aperçu, pour la carte regardée
var dessin: Control
var cartes: Control
var haut: Control
var l_points: Label
var l_mult: Label
var b_tir: Button
var l_actions: HBoxContainer
var barre: ProgressBar
var l_pv: Label
var pv_vu := 0.0
var points_vus := 0.0
var mult_vu := 0
var info: PanelContainer
var info_t: Label
var bulle: PanelContainer
var bulle_t: Label
var tremble := 0.0

func ouvre(partie: Partie, t: Table3D) -> void:
	p = partie; table = t; vit = Profil.opt.vitesse; table.vit = vit; Ui.plein(self); mouse_filter = MOUSE_FILTER_STOP
	table.lieu(p.echelon); table.garde(p.boss, p.gardien); table.range_table(); table.vide_adversaires(); p.coup_denvoi(); _construire(); Son.musique("match"); Son.chaleur(0); await _intro()
	table.adversaires(p.s.adv); Son.joue("bat", .5); await _donner(p.main.duplicate()); _maj(); occupe = false; _lecon()
func _attends(s: float) -> void: await get_tree().create_timer(s/vit).timeout
func _construire() -> void:
	var g := Ui.panneau(); add_child(g); Ui.ancre(g, Vector2(1, 0), Vector2(-566, 16), Vector2(414, 126)); var h := Ui.pile(false, 14); g.add_child(h)
	h.add_child(Ui.image(Ui.ico("defi") if p.mode == "defi" else Ui.tete(_tete()), Vector2(84, 92), Ui.OR if p.mode == "defi" else Color.WHITE))
	var v := Ui.pile(true, 4); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v); v.add_child(Ui.label("Défi du jour" if p.mode == "defi" else (Donnees.GARDIENS[p.boss].nom if p.boss else p.gardien), 24, Ui.OR if p.boss else Ui.CREME, "Black"))
	if p.mode == "defi": l_pv = Ui.label("0", 40, Ui.OR, "Black"); v.add_child(l_pv)
	else:
		barre = ProgressBar.new(); barre.show_percentage = false; barre.custom_minimum_size = Vector2(0, 32); barre.max_value = p.pv_max; barre.value = p.pv_max; barre.add_theme_stylebox_override("background", Ui.boite(Color("0c0e22"), 15)); barre.add_theme_stylebox_override("fill", Ui.boite(Ui.ROUGE, 15)); v.add_child(barre)
		l_pv = Ui.label("", 21, Color.WHITE, "Black", HORIZONTAL_ALIGNMENT_CENTER); barre.add_child(l_pv); Ui.plein(l_pv); pv_vu = p.pv_max
		if p.boss: v.add_child(Ui.label(Donnees.GARDIENS[p.boss].txt, 15, Ui.CREME, "SemiBold"))
	var ba := Ui.bouton("?", Color("35406b"), 28, Vector2(58, 58)); add_child(ba); Ui.ancre(ba, Vector2(1, 0), Vector2(-140, 16), Vector2(58, 62)); ba.pressed.connect(func(): aide.emit())
	var bp := Ui.bouton("", Color("35406b"), 26, Vector2(58, 58), "pause"); add_child(bp); Ui.ancre(bp, Vector2(1, 0), Vector2(-74, 16), Vector2(58, 62)); bp.pressed.connect(func(): pause.emit())
	var e := Ui.panneau(); add_child(e); Ui.ancre(e, Vector2.ZERO, Vector2(16, 16), Vector2(270, 100)); var ev := Ui.pile(true, 6); e.add_child(ev)
	ev.add_child(Ui.label("Le plus de points" if p.mode == "defi" else "%d. %s" % [p.echelon+1, Donnees.ECHELONS[p.echelon].nom if p.echelon < 8 else "Au-delà"], 21, Ui.CREME, "Black"))
	if p.mode == "defi": ev.add_child(Ui.label("en 3 tirs", 19, Ui.GRIS.lightened(.3), "Bold"))
	else:
		var m := Ui.pile(false, 8); ev.add_child(m)
		for i in 2: m.add_child(Ui.image(Ui.ico("etoile" if i == 1 else "ballon"), Vector2(28, 28), Ui.OR if i == p.manche else (Ui.VERT if i < p.manche else Color(1, 1, 1, .25))))
		m.add_child(Ui.label("Grand match" if p.manche else "Match", 18, Ui.CREME, "Bold"))
	for i in p.banc.size():
		var c := CarteUI.remp(p.banc[i]); c.scale = Vector2(.56, .56); c.pivot_offset = Vector2.ZERO; add_child(c); c.position = Vector2(302+i*94, 14); banc.append(c); Profil.colle("remp", p.banc[i])
		c.survolee.connect(func(q, oui): _info(Donnees.REMP[q.data].nom+"\n"+Donnees.REMP[q.data].txt if oui else "", q.global_position+Vector2(44, 138), false))
	dessin = Control.new(); dessin.mouse_filter = MOUSE_FILTER_IGNORE; add_child(dessin); Ui.plein(dessin); dessin.draw.connect(_dessine)
	cartes = Control.new(); cartes.mouse_filter = MOUSE_FILTER_IGNORE; add_child(cartes); Ui.plein(cartes)
	var s := Ui.pile(false, 8); add_child(s); Ui.ancre(s, Vector2(1, 1), Vector2(-346, -236), Vector2(330, 86)); s.alignment = BoxContainer.ALIGNMENT_END
	for k in 2:
		var q := PanelContainer.new(); var sb := Ui.boite([Ui.BLEU, Ui.ROUGE][k], 18); sb.set_content_margin_all(8); q.add_theme_stylebox_override("panel", sb); q.custom_minimum_size = Vector2(142 if k == 0 else 118, 86); s.add_child(q); var qv := Ui.pile(true, -6); qv.alignment = BoxContainer.ALIGNMENT_CENTER; q.add_child(qv)
		var l := Ui.label("0", 42, Color.WHITE, "Black", HORIZONTAL_ALIGNMENT_CENTER); qv.add_child(l); qv.add_child(Ui.label(["points", "multi"][k], 16, Color(1, 1, 1, .85), "Bold", HORIZONTAL_ALIGNMENT_CENTER))
		if k == 0: l_points = l; s.add_child(Ui.contour(Ui.label("×", 40, Ui.CREME, "Black")))
		else: l_mult = l
	b_tir = Ui.bouton("TIRER", Ui.OR, 40, Vector2(330, 112)); add_child(b_tir); Ui.ancre(b_tir, Vector2(1, 1), Vector2(-346, -138), Vector2(330, 118)); b_tir.pressed.connect(tirer)
	var ap := Ui.panneau(Color(Ui.ENCRE, .86), 18, 12); add_child(ap); Ui.ancre(ap, Vector2(0, 1), Vector2(16, -112), Vector2(210, 96)); var av := Ui.pile(true, 4); ap.add_child(av); av.add_child(Ui.label("Tirs restants", 17, Ui.CREME, "Bold")); l_actions = Ui.pile(false, 8); av.add_child(l_actions)
	info = Ui.panneau(Color(Ui.ENCRE, .95), 16, 14); info_t = Ui.label("", 20, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); info.add_child(info_t); info.visible = false; info.mouse_filter = MOUSE_FILTER_IGNORE; info.z_index = 60; add_child(info)
	haut = Control.new(); haut.mouse_filter = MOUSE_FILTER_IGNORE; haut.z_index = 40; add_child(haut); Ui.plein(haut)
	bulle = Ui.panneau(Ui.CREME, 20, 18); bulle.z_index = 30; bulle_t = Ui.label("", 23, Ui.ENCRE, "ExtraBold", HORIZONTAL_ALIGNMENT_CENTER); bulle.add_child(bulle_t); bulle.visible = false; bulle.mouse_filter = MOUSE_FILTER_IGNORE; add_child(bulle)
	resized.connect(func(): _ranger(0))
func _tete() -> String: return "b_"+p.boss if p.boss else "g_%d" % (hash(p.gardien) % 4)
func _info(t: String, pos := Vector2.ZERO, dessus := true) -> void:
	info.visible = t != ""
	if t == "": return
	info_t.text = t; info.reset_size(); var s := info.get_combined_minimum_size(); info.position = Vector2(clampf(pos.x-s.x/2, 10, size.x-s.x-10), pos.y-(s.y if dessus else 0.0))

# ---------------------------------------------------------------- main
func _ranger(d := .22) -> void:
	var n := main.size(); var pas := minf(166.0*n, size.x-2*372)/maxf(1, n)
	for i in n:
		var c := main[i]
		if c.glisse: continue
		var k := i-(n-1)/2.0; c.move_to_front(); var y := size.y-CarteUI.T.y-14+absf(k)*absf(k)*3.0-(34 if c == sel else 0); var q := Vector2(size.x/2+k*pas-78, y)
		if d <= 0: c.position = q; c.repos = q
		else: c.va(q, 0.0 if c == sel else k*.028, d/vit)
func _donner(l: Array) -> void:
	for q in l:
		var c := CarteUI.joueur(q); c.glissable = true; cartes.add_child(c); c.position = Vector2(-180, size.y-300); c.rotation = -.6; main.append(c); Profil.colle("joueurs", q.v)
		c.cliquee.connect(_clic); c.survolee.connect(_survol); c.lachee.connect(_lache); c.prise.connect(func(x): sel = x; attente = []; _ranger(.12); _regarde())
		Son.joue("retourne", .45, 1.0+.05*main.size()); main.sort_custom(func(a, b): return a.data.v < b.data.v); _ranger(); await _attends(.06)
func _indice(c: CarteUI) -> int:
	for i in p.main.size(): if is_same(p.main[i], c.data): return i
	return -1
func _survol(c: CarteUI, oui: bool) -> void:
	survol = c if oui else (null if survol == c else survol)
	if c in main and not c.glisse and c != sel:
		if oui: Son.joue("survol", .4); c.move_to_front(); c.leve(c.repos.y-18)
		else: c.va(c.repos, c.angle, .12)
	_regarde()
func _clic(c: CarteUI) -> void:
	if not c in main: return
	sel = null if sel == c else c; attente = []; Son.joue("clic", .6); _ranger(.12); _regarde()
func _lache(c: CarteUI) -> void:
	var k := table.case_sous(get_global_mouse_position()); c.scale = Vector2.ONE
	if k >= 0 and k in p.cases(): jouer(c, k)
	else:
		if k >= 0: Son.joue("refus", .4)
		sel = null; _ranger(.18); _regarde()
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion: _pointe()
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_RIGHT: sel = null; _ranger(.12); _regarde(); return
		if e.button_index != MOUSE_BUTTON_LEFT: return
		var k := table.case_sous(get_global_mouse_position())
		if sel and k >= 0 and (k in p.cases() or occupe): jouer(sel, k)
		elif sel: Son.joue("refus", .3); sel = null; _ranger(.12); _regarde()
		elif k >= 0 and not occupe: for c in main: Ui.saute(c, 1.07, .25)
func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or gele or not is_visible_in_tree(): return
	var k: int = e.physical_keycode
	if k in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE]: get_viewport().set_input_as_handled()
	if k >= KEY_1 and k <= KEY_9 and k-KEY_1 < main.size(): _clic(main[k-KEY_1])
	elif k == KEY_SPACE or k == KEY_ENTER: tirer()
	elif k == KEY_ESCAPE:
		if sel: sel = null; _ranger(.12); _regarde()
		else: pause.emit()

# ---------------------------------------------------------------- aperçu sur le terrain
## prépare ce qui se passerait sur chaque case pour la carte tenue, choisie ou survolée
func _regarde() -> void:
	verdicts = {}; var c := sel if sel else survol
	if c and c in main and not termine and p.actions > 0: for k in p.cases(): verdicts[k] = p.apercu(c.data, k)
	_pointe()
func _pointe() -> void:
	var k := table.case_sous(get_global_mouse_position()) if sel else -1; cible = k if verdicts.has(k) else -1
	if cible >= 0:
		var x: Dictionary = verdicts[cible]; var t := "UNE-DEUX ! Ça passe toujours." if x.ud else ("" if x.bat.is_empty() else ("Tu bats %s !" % ("les %d" % x.bat.size() if x.bat.size() > 1 else "le %d" % x.fort) if x.rouge == 0 else "%d contre %d : %d face%s rouge%s" % [sel.data.v, x.fort, x.rouge, "s" if x.rouge > 1 else "", "s" if x.rouge > 1 else ""]))
		_info((t+"\n" if t else "")+"Tir à %s" % Ui.nombre(x.valeur), table.ecran(Table3D.centre(cible)+Vector3(0, 0, -1.0))-Vector2(0, 34))
	elif not survol or survol in main: _info("")
	_couleurs(); dessin.queue_redraw()
func _couleurs() -> void:
	for k in Partie.N:
		var c := Color(1, 1, 1, .1); var h := 0.0; var fort := 0
		if p.s.adv[k] > 0 or (p.s.pris >> k) & 1: c = Color(1, 1, 1, .04)
		elif verdicts.has(k):
			var x: Dictionary = verdicts[k]; c = Color(Ui.OR, .62) if x.ud else (Color(Color("46e08c"), .55) if x.rouge == 0 else Color(Color("ff7a3d").lerp(Color("e0241f"), (x.rouge-1)/4.0), .62)); h = .05 if k == cible else 0.0
			if k == cible: c.a = .95
		else:
			for q in Partie.touche(k): fort = maxi(fort, p.s.adv[q])
			if fort > 0: c = Color(.93, .2, .16, .5+.03*fort)
		table.peint(k, c, h); table.menace(k, fort)
	var z := Partie.zone(cible) if cible >= 0 else (Partie.zone(p.s.k) if p.s.k >= 0 else 0)
	for i in 5: table.zones[i].scale = Vector3.ONE*(1.35 if i+1 == z else 1.0)
func _dessine() -> void:
	var noir := Ui.police("Black")
	for k in verdicts:
		var x: Dictionary = verdicts[k]; var c := table.ecran(Table3D.centre(k)); var g := 1.18 if k == cible else 1.0; var t := "+%d" % x.gain; var larg := 118.0*g; var haut_ := (62.0 if x.rouge or x.ud else 46.0)*g; var r := Rect2(c-Vector2(larg, haut_)/2, Vector2(larg, haut_))
		dessin.draw_style_box(Ui.boite(Ui.OR if x.ud else (Color("1f9d5b") if x.rouge == 0 else Ui.ENCRE), 16, 3, Ui.CREME if k == cible else Color(1, 1, 1, .5)), r)
		var ty := c.y+10*g if not (x.rouge or x.ud) else c.y-1*g; dessin.draw_string(noir, Vector2(r.position.x, ty), t, HORIZONTAL_ALIGNMENT_CENTER, larg, int(28*g), Ui.ENCRE if x.ud else Color.WHITE)
		if x.ud: dessin.draw_string(noir, Vector2(r.position.x, c.y+20*g), "UNE-DEUX", HORIZONTAL_ALIGNMENT_CENTER, larg, int(15*g), Ui.ENCRE)
		elif x.rouge:
			for i in 6: dessin.draw_style_box(Ui.boite(Color("ff4a3a") if i < x.rouge else Color("46e08c"), 4), Rect2(c.x+(i-3)*17*g+1.5*g, c.y+8*g, 14*g, 14*g))

# ---------------------------------------------------------------- coups
func jouer(c: CarteUI, k: int) -> void:
	if occupe: attente = [c, k]; return                       # le coup suivant est retenu, rien n'est perdu
	var i := _indice(c)
	if i < 0 or not c in main or not k in p.cases(): sel = null; _ranger(); _regarde(); return
	occupe = true; bulle.visible = false; sel = null; survol = null; main.erase(c); c.actif = false; c._coupe(); c.modulate.a = 1.0; var x := p.examine(c.data.v, k); verdicts = {}; cible = -1; _info(""); dessin.queue_redraw(); _ranger()
	await _derouler(p.pose(i, k), c, x); _suite()
func tirer() -> void:
	if occupe or p.chaine.is_empty(): return
	occupe = true; bulle.visible = false; sel = null; _info(""); _ranger(); verdicts = {}; dessin.queue_redraw(); await _derouler(p.tirer(), null, {}); _suite()
func _suite() -> void:
	if termine or not is_inside_tree(): return
	occupe = false; _maj(); _regarde(); var a := attente; attente = []
	if a.size() and a[0] in main and a[1] in p.cases(): jouer(a[0], a[1])
	else: _lecon()
func _derouler(ev: Array, carte: CarteUI, x: Dictionary) -> void:
	for e in ev:
		match e.t:
			"pose":
				var pos := Table3D.centre(e.k); var but := table.ecran(pos)-CarteUI.T/2; carte.scale = carte.scale.min(Vector2(.7, .7)); var t := carte.create_tween().set_parallel(); t.tween_property(carte, "position", but, .11/vit); t.tween_property(carte, "scale", Vector2(.46, .4), .11/vit); t.tween_property(carte, "rotation", 0.0, .11/vit); await t.finished
				carte.queue_free(); table.pose(e.c, pos); Son.joue("pose", .9); _couleurs()
				if table.poses.size() == 1: table.engage(); await _attends(.14)
				elif x.rouge == 0: Son.joue("frappe", .35, 1.2); await table.passe_vers(table.poses.size()-1, mini(9, table.poses.size()*2), x.ud)
			"de":
				table.tremble(x.bat); Son.joue("tension", .8); Son.joue("de", .9); await table.lance_de(ev[0].k, e.rouge, e.face)
				if e.ok: Son.joue("de_ok", .9); Ui.flotte(haut, Vector2(size.x/2, size.y*.36), "ÇA PASSE !", Color("6cf0a8"), 64); await table.passe_vers(table.poses.size()-1, 6)
			"kine":
				var q := p.banc.find("kine")
				if q >= 0: Ui.saute(banc[q], 1.3, .5)
				Son.joue("magie", .7); Ui.flotte(haut, Vector2(size.x/2, size.y*.36), "Le Kiné te sauve !", Ui.OR, 54); await _attends(.4); await table.passe_vers(table.poses.size()-1, 6)
			"passe": await _reussie(e)
			"perdu":
				Son.joue("tacle", 1.0); Son.chaleur(0); _flash(); tremble = 1.0; await table.tacle(e.adv); Son.joue("oh", .9); Ui.flotte(haut, Vector2(size.x/2, size.y*.36), "BALLON PERDU !", Color("ff8a7d"), 64)
				if e.valeur > 0: Ui.flotte(haut, Vector2(size.x/2, size.y*.36+62), "-%s" % Ui.nombre(e.valeur), Ui.CREME, 40)
				_compteurs(0, 0); _actions(); await _attends(.7); table.range_table()
			"tir": await _tir(e, ev)
			"soin": Ui.flotte(haut, Vector2(size.x-360, 170), "+%s" % Ui.nombre(e.v), Color("ff9d8f"), 34); _pv(.4); await _attends(.4)
			"action": table.replace_gardien(); table.adversaires(p.s.adv); Son.joue("bat", .4); await _donner(e.c)
			"gagne": termine = true; await _attends(.1); fini.emit(true)
			"fini": termine = true; await _attends(.4); Son.joue("sifflet_fin", .8); await _attends(.9); fini.emit(false)
func _reussie(e: Dictionary) -> void:
	var x: Dictionary = e.x; var pos: Vector3 = table.poses[-1].pos; var ec := table.ecran(pos+Vector3(0, 1.4, 0)); Son.note(p.chaine.size()*2+x.mult-2, x.ud)
	if x.ud: Ui.flotte(haut, ec+Vector2(0, -52), "UNE-DEUX !", Ui.OR, 52); table.poussiere(pos+Vector3(0, .5, 0), Ui.OR, 20)
	Ui.flotte(haut, ec, "+%d" % x.gain, Color("9fc4ff"), 32+mini(20, x.gain)); var n := 0
	for q in x.bat: table.bat(q); Son.joue("bat", .9, 1.0+.12*n); n += 1
	for q in x.src: var b := banc[p.banc.find(q[0])]; Ui.saute(b, 1.22, .28); Ui.flotte(haut, b.position+Vector2(44, 146), "+%d" % q[1] if q[1] else "+%d multi" % q[2], Color("9fc4ff") if q[1] else Color("ff9d8f"), 28)
	if x.bat.size() > 1: Ui.flotte(haut, ec+Vector2(0, -96), "DOUBLÉ !" if x.bat.size() == 2 else "TRIPLÉ !", Color("d9b8ff"), 44)
	_compteurs(e.points, e.mult); await _attends(.12)
func _flash() -> void:
	var f := ColorRect.new(); f.color = Color(.85, .1, .08, .32); f.mouse_filter = MOUSE_FILTER_IGNORE; haut.add_child(f); Ui.plein(f); var t := f.create_tween(); t.tween_property(f, "modulate:a", 0.0, .35); t.tween_callback(f.queue_free)
func _tir(e: Dictionary, ev: Array) -> void:
	for id in ["boulanger", "legende"]: var i := p.banc.find(id); if i >= 0: Ui.saute(banc[i], 1.22, .3)
	var gagne: bool = p.mode == "defi" or ev.any(func(q): return q.t == "gagne"); var f := clampf(e.valeur/maxf(1.0, p.pv_max if p.mode != "defi" else 300.0), 0, 1)
	var g := Ui.contour(Ui.label("0", 110, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER), 22); haut.add_child(g); g.size = Vector2(900, 140); g.position = Vector2(size.x/2-450, size.y*.3); g.pivot_offset = g.size/2; var t := create_tween()
	t.tween_method(func(k: float): g.text = Ui.nombre(int(e.valeur*k)); g.scale = Vector2.ONE*(.7+.5*k); Son.joue("compte", .35, .8+.9*k), 0.0, 1.0, (.32+.35*f)/vit).set_ease(Tween.EASE_IN_OUT); await t.finished
	Son.joue("frappe", 1.0, .95); await table.tir(gagne, f); _pv(.35)
	if barre: Ui.saute(barre, 1.06, .3)
	if gagne: Son.joue("but", 1.0); _annonce("BUT !"); table.celebre(); confettis(); Son.chaleur(10); await _attends(1.4 if p.mode != "defi" else .8)
	else: Son.joue("arret", .9); Son.joue("oh", .5, 1.1); await _attends(.4)
	var w := g.create_tween(); w.tween_property(g, "modulate:a", 0.0, .2); w.tween_callback(g.queue_free); _compteurs(0, 0); _actions()
	if not gagne or p.mode == "defi": table.range_table(); await _attends(.12)
func _annonce(t: String) -> void:
	var l := Ui.contour(Ui.label(t, 170, Color.WHITE, "Black", HORIZONTAL_ALIGNMENT_CENTER), 30, Ui.ROUGE); haut.add_child(l); l.size = Vector2(1200, 220); l.position = Vector2(size.x/2-600, size.y*.46); l.pivot_offset = l.size/2; l.scale = Vector2(.2, .2); l.rotation = -.05
	var w := l.create_tween(); w.tween_property(l, "scale", Vector2.ONE, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.tween_interval(.9); w.tween_property(l, "modulate:a", 0.0, .25); w.tween_callback(l.queue_free)
func confettis() -> void:
	for k in 2:
		var c := CPUParticles2D.new(); c.amount = 90; c.one_shot = true; c.explosiveness = .9; c.lifetime = 2.4; c.position = Vector2(size.x*(.08 if k == 0 else .92), size.y*.75); c.direction = Vector2(.5 if k == 0 else -.5, -1); c.spread = 28; c.initial_velocity_min = 700; c.initial_velocity_max = 1350; c.gravity = Vector2(0, 1100); c.angular_velocity_min = -500; c.angular_velocity_max = 500; c.scale_amount_min = 8; c.scale_amount_max = 17; c.damping_min = 60; c.damping_max = 120
		var g := Gradient.new(); g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT; g.offsets = [0, .2, .4, .6, .8]; g.colors = [Ui.ROUGE, Ui.OR, Ui.BLEU, Ui.CREME, Ui.VERT]; c.color_initial_ramp = g; haut.add_child(c); c.emitting = true; c.finished.connect(c.queue_free)
func _intro() -> void:
	var b := Ui.panneau(Color(Ui.ROUGE if p.boss else Ui.ENCRE, .95), 26, 26); haut.add_child(b); var h := Ui.pile(false, 26); b.add_child(h)
	if p.mode != "defi": h.add_child(Ui.image(Ui.tete(_tete()), Vector2(170, 200)))
	var v := Ui.pile(true, 6); v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v); v.add_child(Ui.label("DÉFI DU JOUR" if p.mode == "defi" else ("GRAND MATCH" if p.manche else "MATCH"), 26, Ui.OR, "Black")); v.add_child(Ui.label("3 tirs" if p.mode == "defi" else (Donnees.GARDIENS[p.boss].nom if p.boss else p.gardien), 58, Ui.CREME, "Black"))
	v.add_child(Ui.label("Marque le plus de points possible" if p.mode == "defi" else "%s points en %d tirs" % [Ui.nombre(p.pv_max), p.actions], 27, Ui.CREME, "Bold"))
	if p.boss: v.add_child(Ui.label(Donnees.GARDIENS[p.boss].txt, 24, Ui.OR, "ExtraBold"))
	b.reset_size(); var s := b.get_combined_minimum_size(); b.position = Vector2(size.x/2-s.x/2, size.y*.36-s.y/2); b.pivot_offset = s/2; b.scale = Vector2(.3, .3); Son.joue("sifflet", .5); Son.joue("oh", .3, 1.25)
	var t := b.create_tween(); t.tween_property(b, "scale", Vector2.ONE, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_interval((1.8 if p.boss else .9)/vit); t.tween_property(b, "scale", Vector2(1.1, 0), .16); await t.finished; b.queue_free()

# ---------------------------------------------------------------- affichage
func _compteurs(pts: int, m: int) -> void:
	if pts != int(points_vus): Ui.saute(l_points.get_parent().get_parent(), 1.1, .2)
	if m != mult_vu: Ui.saute(l_mult.get_parent().get_parent(), 1.18, .24)
	create_tween().tween_method(func(v: float): points_vus = v; l_points.text = Ui.nombre(int(round(v))), points_vus, float(pts), .16/vit); mult_vu = m; l_mult.text = str(m); Son.chaleur(int(m*1.4)); _bouton_tir()
func _bouton_tir() -> void:
	var v := p.valeur(); var vide := p.chaine.is_empty(); b_tir.disabled = vide; var but: bool = not vide and p.mode != "defi" and v >= p.pv; b_tir.text = "TIRER" if vide else ("BUT !  %s" if but else "TIRER  %s") % Ui.nombre(v); b_tir.add_theme_font_size_override("font_size", 40 if v < 1000 else 33); var bat := but or p.bloque()
	if bat and not b_tir.has_meta("bat"):
		b_tir.pivot_offset = b_tir.size/2; var w := b_tir.create_tween().set_loops(); w.tween_property(b_tir, "scale", Vector2(1.05, 1.05), .28); w.tween_property(b_tir, "scale", Vector2.ONE, .28); b_tir.set_meta("bat", w)
	elif not bat and b_tir.has_meta("bat"): b_tir.get_meta("bat").kill(); b_tir.remove_meta("bat"); b_tir.scale = Vector2.ONE
func _pv(d: float) -> void:
	create_tween().tween_method(func(v: float):
		pv_vu = v; l_pv.text = Ui.nombre(int(v)) if p.mode == "defi" else "Reste %s" % Ui.nombre(int(ceil(v)))
		if barre: barre.value = v, pv_vu, float(p.pv), d)
func _actions() -> void:
	for c in l_actions.get_children(): c.queue_free()
	for i in p.nb_actions(): l_actions.add_child(Ui.image(Ui.ico("ballon"), Vector2(44, 44), Color.WHITE if i < p.actions else Color(1, 1, 1, .16)))
func _maj() -> void:
	_bouton_tir(); _actions(); _couleurs()
	if barre: l_pv.text = "Reste %s" % Ui.nombre(p.pv)

# ---------------------------------------------------------------- premières leçons, une par coup
const LECONS := ["Glisse une carte dans la zone ×1 pour lancer l'action.", "Passe à côté du ballon. Plus tu approches du but,\nplus le tir multiplie.", "Case rouge : un adversaire la défend. 7+ veut dire :\nil faut un 7 ou plus. Le battre te donne ses points.", "Ton chiffre est trop petit ? Le dé décide.\nFace rouge : tu perds tout.", "Tire quand tu veux… ou risque une passe de plus.", "Même chiffre que la carte d'avant : UNE-DEUX !\nÇa passe toujours, et le multiplicateur gagne 1."]
func _lecon() -> void:
	if Profil.tuto >= LECONS.size() or p.mode == "defi" or occupe: return
	var e: int = Profil.tuto; var n := p.chaine.size()
	if e == 0 and n > 0: e = 1
	elif e > 0 and n > 0 and bulle.has_meta("vue") and bulle.get_meta("vue") == e: e += 1
	Profil.tuto = e
	if e >= LECONS.size(): Profil.tuto = 99; bulle.visible = false; Profil.sauver(); return
	if e > 0 and n == 0: bulle.visible = false; return
	bulle.set_meta("vue", e); bulle_t.text = LECONS[e]; bulle.reset_size(); bulle.visible = true; await get_tree().process_frame; var s := bulle.size; bulle.position = Vector2(660-s.x/2, 26 if banc.is_empty() else 152); Ui.saute(bulle, 1.06, .3)
