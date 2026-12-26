class_name CarteUI extends Control
## Une carte joueur, un remplaçant, un entraînement ou une carte de la défense, dessinés à la main.
signal cliquee(c)
signal survolee(c, oui)
signal lachee(c)
const T := Vector2(156, 220)
var genre := "joueur"           # joueur, remp, fiche, defense
var data = null                  # dictionnaire de carte, ou identifiant
var n := 0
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
static func remp(id: String, k := 0) -> CarteUI: var c := _neuve("remp", id); c.n = k; return c
static func fiche(id: String) -> CarteUI: return _neuve("fiche", id)
static func defense(id: String) -> CarteUI: return _neuve("defense", id)
static func _neuve(g: String, d) -> CarteUI:
	var c := CarteUI.new(); c.genre = g; c.data = d; c.size = T; c.custom_minimum_size = T; c.pivot_offset = T/2; c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; return c
func _ready() -> void:
	mouse_entered.connect(func(): if actif: survol = true; survolee.emit(self, true); queue_redraw())
	mouse_exited.connect(func(): if survol: survol = false; survolee.emit(self, false); queue_redraw())
func _gui_input(e: InputEvent) -> void:
	if not actif: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _appui = true; glisse = false; _depart = get_global_mouse_position(); _prise = global_position-_depart
		elif _appui:
			_appui = false
			if glisse: glisse = false; lachee.emit(self)
			else: cliquee.emit(self)
		accept_event()
	elif e is InputEventMouseMotion and _appui and glissable:
		if not glisse and get_global_mouse_position().distance_to(_depart) > 14: glisse = true; move_to_front(); _coupe()
		if glisse: global_position = get_global_mouse_position()+_prise; rotation = 0
func couleur() -> Color:
	match genre:
		"joueur": return Donnees.COULEURS[data.p]
		"remp": return Ui.RARETE[Donnees.REMP[data].rar]
		"defense": return {"tacle": Color("d8362f"), "pressing": Color("8a5bd0"), "faute": Color("2fae6c"), "vent": Color("5c7fa8")}[data]
	return Color("35607f")
func _draw() -> void:
	var r := Rect2(Vector2.ZERO, T); var c := couleur()
	draw_style_box(Ui.boite(Ui.OR if choisie else Ui.CREME, 18, 0, Color.WHITE, 12 if survol else 7), r)
	if dos:
		draw_style_box(Ui.boite(Color("2a2148"), 13), r.grow(-8)); draw_texture_rect(Ui.ico("ballon"), Rect2(T/2-Vector2(38, 38), Vector2(76, 76)), false, Color(1, 1, 1, .22)); return
	draw_style_box(Ui.boite(c.darkened(.12), 13), r.grow(-8))
	var h := Ui.boite(c.lightened(.12), 13); h.corner_radius_bottom_left = 60; h.corner_radius_bottom_right = 60; draw_style_box(h, Rect2(8, 8, T.x-16, 128))
	var noir := Ui.police("Black"); var gras := Ui.police("ExtraBold")
	match genre:
		"joueur":
			_portrait("j%02d" % data.n, Rect2(14, 38, 128, 146)); _bandeau(Donnees.JOUEURS[data.n][2], 20)
			var s := str(data.v); draw_string_outline(noir, Vector2(17, 60), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 54, 12, Color(Ui.ENCRE, .85)); draw_string(noir, Vector2(17, 60), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 54, Color.WHITE)
			draw_texture_rect(Ui.ico("poste_"+data.p), Rect2(T.x-46, 16, 30, 30), false, Color(1, 1, 1, .95))
			if data.e != "":
				draw_circle(Vector2(T.x-31, 70), 19, Ui.CREME); draw_circle(Vector2(T.x-31, 70), 16, Ui.ENCRE); draw_texture_rect(Ui.ico({"dore": "etoile", "tibia": "bouclier", "brillant": "maillot"}[data.e]), Rect2(T.x-42, 59, 22, 22), false, Ui.OR)
				draw_style_box(Ui.boite(Color(0, 0, 0, 0), 14, 4, Ui.OR), r.grow(-7))
		"remp":
			if inconnue: _portrait("r_"+data, Rect2(12, 14, 132, 161), Color(0, 0, 0, .55)); _bandeau("?", 22)
			else: _portrait("r_"+data, Rect2(12, 14, 132, 161)); _bandeau(Donnees.REMP[data].nom, 17)
			if n > 0 and Donnees.REMP[data].has("dep"): _pastille(Vector2(T.x-34, 34), "+%d" % n)
		"fiche":
			draw_texture_rect(Ui.ico(Donnees.ENTRAINEMENTS[data].ico), Rect2(T.x/2-44, 34, 88, 88), false); _bandeau(Donnees.ENTRAINEMENTS[data].nom, 17)
		"defense":
			draw_texture_rect(Ui.ico(data), Rect2(T.x/2-50, 40, 100, 100), false); _bandeau({"tacle": "TACLE", "pressing": "Pressing", "faute": "Faute", "vent": "Dans le vent"}[data], 19)
	if not actif and genre == "joueur": draw_style_box(Ui.boite(Color(Ui.ENCRE, .0), 18), r)
	gras = gras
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
func _pastille(p: Vector2, t: String) -> void:
	draw_circle(p, 22, Ui.CREME); draw_circle(p, 19, Ui.ROUGE); draw_string(Ui.police("Black"), p+Vector2(-22, 6), t, HORIZONTAL_ALIGNMENT_CENTER, 44, 16, Color.WHITE)
func va(pos: Vector2, a := 0.0, d := .25, k := 1.0) -> Tween:
	_coupe(); repos = pos; angle = a; var t := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(self, "position", pos, d); t.tween_property(self, "rotation", a, d); t.tween_property(self, "scale", Vector2(k, k), d); anim = t; return t
func _coupe() -> void:
	if anim and anim.is_valid(): anim.kill()
func leve(y: float) -> void: _coupe(); rotation = 0; scale = Vector2.ONE; position.x = repos.x; anim = create_tween(); anim.tween_property(self, "position:y", y, .1)
func retourne(d := .24) -> void:
	var t := create_tween(); t.tween_property(self, "scale:x", 0.02, d/2); t.tween_callback(func(): dos = not dos); t.tween_property(self, "scale:x", scale.y, d/2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); await t.finished
