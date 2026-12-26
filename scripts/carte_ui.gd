class_name CarteUI extends Control
## Une carte joueur (un chiffre, un visage), un remplaçant ou un cadeau, dessinés à la main.
signal cliquee(c)
signal survolee(c, oui)
signal lachee(c)
signal prise(c)
signal tenue(c)               # elle bouge avec le pointeur
const T := Vector2(156, 220)
var genre := "joueur"           # joueur, remp, fiche
var data = null                  # dictionnaire de carte, ou identifiant
var actif := true
var choisie := false:
	set(v): choisie = v; queue_redraw()
var dos := false:
	set(v): dos = v; queue_redraw()
var inconnue := false
var glisse := false
var glissable := false
var repos := Vector2.ZERO
var angle := 0.0
var _prise := Vector2.ZERO
var _depart := Vector2.ZERO
var _appui := false
var survol := false
var anim: Tween            # un seul mouvement à la fois
static func joueur(c: Dictionary) -> CarteUI: return _neuve("joueur", c)
static func remp(id: String) -> CarteUI: return _neuve("remp", id)
static func fiche(id: String) -> CarteUI: return _neuve("fiche", id)
## la bonne carte pour n'importe quel bonus
static func bonus(id: String) -> CarteUI: return remp(id) if Donnees.REMP.has(id) else fiche(id)
static func _neuve(g: String, d) -> CarteUI:
	var c := CarteUI.new(); c.genre = g; c.data = d; c.size = T; c.custom_minimum_size = T; c.pivot_offset = T/2; c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; return c
func _ready() -> void:
	if Ui.tactile and not glissable: mouse_filter = MOUSE_FILTER_PASS
	mouse_entered.connect(func(): if actif: survol = true; survolee.emit(self, true); queue_redraw())
	mouse_exited.connect(func(): if survol: survol = false; survolee.emit(self, false); queue_redraw())
func _gui_input(e: InputEvent) -> void:
	if not actif: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_appui = true; glisse = false; _depart = get_global_mouse_position(); _prise = global_position-_depart
			if Ui.tactile and not glissable: survolee.emit(self, true)      # au doigt, toucher suffit pour lire
		elif _appui:
			_appui = false
			if glisse: glisse = false; modulate.a = 1.0; lachee.emit(self)
			else: cliquee.emit(self)
		if glissable or not Ui.tactile: accept_event()
	elif e is InputEventMouseMotion and _appui and not glissable and Ui.tactile and get_global_mouse_position().distance_to(_depart) > 24: _appui = false      # on fait défiler la liste
	elif e is InputEventMouseMotion and _appui and glissable:
		if not glisse and get_global_mouse_position().distance_to(_depart) > 14: glisse = true; move_to_front(); _coupe(); scale = Vector2(.62, .62); modulate.a = .88; prise.emit(self)
		if glisse: rotation = 0; position = get_parent().get_global_transform().affine_inverse()*(get_global_mouse_position()-Ui.doigt())-pivot_offset; tenue.emit(self)
func _fiche() -> Dictionary: return Donnees.infos(data)
func couleur() -> Color:
	match genre:
		"joueur": return Donnees.couleur(data.v)
		"remp": return Ui.RARETE[Donnees.REMP[data].rar]
	return {"talent": Color("35607f"), "objet": Color("8a5a2f")}.get(Donnees.genre(data), Color("3f7f55"))
func _draw() -> void:
	var r := Rect2(Vector2.ZERO, T); var c := couleur()
	draw_style_box(Ui.boite(Ui.OR if choisie else Ui.CREME, 18, 0, Color.WHITE, 12 if survol else 7), r)
	if dos:
		draw_style_box(Ui.boite(Color("2a2148"), 13), r.grow(-8)); draw_texture_rect(Ui.ico("ballon"), Rect2(T/2-Vector2(38, 38), Vector2(76, 76)), false, Color(1, 1, 1, .22)); return
	draw_style_box(Ui.boite(c.darkened(.12), 13), r.grow(-8))
	var h := Ui.boite(c.lightened(.12), 13); h.corner_radius_bottom_left = 60; h.corner_radius_bottom_right = 60; draw_style_box(h, Rect2(8, 8, T.x-16, 128))
	var noir := Ui.police("Black")
	match genre:
		"joueur":
			_portrait("j%02d" % Donnees.perso(data.v, data.get("n", 0)), Rect2(14, 38, 128, 146)); _bandeau(Donnees.nom(data.v, data.get("n", 0)), 20)
			var t := str(data.v); draw_string_outline(noir, Vector2(17, 66), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 62, 14, Color(Ui.ENCRE, .9)); draw_string(noir, Vector2(17, 66), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 62, Color.WHITE)
			if data.get("t", "") != "":
				draw_circle(Vector2(T.x-34, 36), 25, Ui.CREME); draw_circle(Vector2(T.x-34, 36), 21, Ui.ENCRE); draw_texture_rect(Ui.ico(Donnees.TALENTS[data.t].ico), Rect2(T.x-49, 21, 30, 30), false, Ui.OR); draw_style_box(Ui.boite(Color(0, 0, 0, 0), 14, 4, Ui.OR), r.grow(-7))
		"remp":
			if inconnue: _portrait("r_"+data, Rect2(12, 14, 132, 161), Color(0, 0, 0, .55)); _bandeau("?", 22)
			else: _portrait("r_"+data, Rect2(12, 14, 132, 161)); _bandeau(Donnees.REMP[data].nom, 17)
		"fiche":
			draw_texture_rect(Ui.ico("cadenas" if inconnue else _fiche().ico), Rect2(T.x/2-44, 34, 88, 88), false, Color(1, 1, 1, .35) if inconnue else Color.WHITE); _bandeau("?" if inconnue else _fiche().nom, 17)
func _portrait(id: String, r: Rect2, c := Color.WHITE) -> void:
	var t := Ui.tete(id)
	if t == null: return
	var k := maxf(r.size.x/360.0, r.size.y/440.0)*(1.0 if genre == "remp" else 1.12); var s := Vector2(360, 440)*k; var haut := r.position.y+r.size.y-s.y
	# découpe horizontale pour rester dans le cadre
	var vis := minf(s.x, T.x-16); var src_w := 360.0*vis/s.x; draw_texture_rect_region(t, Rect2(T.x/2-vis/2, haut, vis, s.y), Rect2(180-src_w/2, 0, src_w, 440), c)
func _bandeau(t: String, taille: int) -> void:
	var b := Ui.boite(Ui.CREME, 0); b.corner_radius_bottom_left = 12; b.corner_radius_bottom_right = 12; draw_style_box(b, Rect2(8, T.y-46, T.x-16, 38)); var p := Ui.police("ExtraBold")
	while p.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x > T.x-24 and taille > 10: taille -= 1
	draw_string(p, Vector2(10, T.y-27+taille*.36), t, HORIZONTAL_ALIGNMENT_CENTER, T.x-20, taille, Ui.ENCRE)
func va(pos: Vector2, a := 0.0, d := .25, k := 1.0) -> Tween:
	_coupe(); repos = pos; angle = a; var t := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(self, "position", pos, d); t.tween_property(self, "rotation", a, d); t.tween_property(self, "scale", Vector2(k, k), d); anim = t; return t
func _coupe() -> void:
	if anim and anim.is_valid(): anim.kill()
func leve(y: float) -> void: _coupe(); rotation = 0; scale = Vector2.ONE; position.x = repos.x; anim = create_tween(); anim.tween_property(self, "position:y", y, .1)
func retourne(d := .24) -> void:
	var t := create_tween(); t.tween_property(self, "scale:x", 0.02, d/2); t.tween_callback(func(): dos = not dos); t.tween_property(self, "scale:x", scale.y, d/2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); await t.finished
