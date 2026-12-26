class_name Ui
## Petite boîte à outils d'interface : polices, couleurs, panneaux, boutons.
const ENCRE := Color("1b1f3b")
const CREME := Color("fff8ea")
const OR := Color("ffd65a")
const ROUGE := Color("e8503a")
const BLEU := Color("2f6fe0")
const VERT := Color("35b06f")
const GRIS := Color("8d92b3")
const RARETE := [Color.WHITE, Color("4fb6a8"), Color("8a6fe0"), Color("f2ab2e")]
const NOMS_RARETE := ["", "Commun", "Rare", "Légende"]
## téléphone : textes et boutons plus grands, carte tenue au-dessus du doigt. « --tactile » pour l'essayer sur ordinateur
static var tactile: bool = OS.has_feature("mobile") or "--tactile" in OS.get_cmdline_user_args()
static var marge := 0.0         # ce que l'encoche prend de chaque côté
static func gr(n: int) -> int: return n if not tactile or n >= 28 else maxi(20, roundi(n*1.12))
static func doigt() -> Vector2: return Vector2(0, 84) if tactile else Vector2.ZERO
static var _f := {}
static func police(n := "ExtraBold") -> Font:
	if not _f.has(n): _f[n] = load("res://assets/polices/Montserrat-%s.otf" % n)
	return _f[n]
static var _t := {}      # les textures dessinées à la main doivent rester en mémoire
static func ico(n: String) -> Texture2D: return _tex("res://assets/icones/%s.svg" % n)
static func _tex(c: String) -> Texture2D:
	if not _t.has(c): _t[c] = load(c) if ResourceLoader.exists(c) else null
	return _t[c]
static func tete(n: String) -> Texture2D: return _tex("res://assets/persos/%s.png" % n)
static func boite(c: Color, r := 18, bord := 0, cb := Color.WHITE, ombre := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_border_width_all(bord); s.border_color = cb; s.corner_detail = 10
	if ombre: s.shadow_size = ombre; s.shadow_color = Color(0, 0, 0, .28); s.shadow_offset = Vector2(0, ombre*.5)
	return s
static func label(t: String, taille := 24, c := CREME, p := "ExtraBold", al := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", police(p)); l.add_theme_font_size_override("font_size", gr(taille)); l.add_theme_color_override("font_color", c)
	l.horizontal_alignment = al; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
static func contour(l: Label, n := 10, c := ENCRE) -> Label: l.add_theme_constant_override("outline_size", n); l.add_theme_color_override("font_outline_color", c); return l
static func panneau(c := Color(ENCRE, .86), r := 22, marge := 18) -> PanelContainer:
	var p := PanelContainer.new(); var s := boite(c, r); s.set_content_margin_all(marge); p.add_theme_stylebox_override("panel", s); return p
static func bouton(t: String, c := OR, taille := 28, mini := Vector2(0, 0), icone := "") -> Button:
	taille = gr(taille); if tactile and mini.y > 0: mini.y = maxf(mini.y, 70)
	var b := Button.new(); b.text = t; b.custom_minimum_size = mini; b.focus_mode = Control.FOCUS_NONE
	var fonce := c.get_luminance() < .5; var ct := CREME if fonce else ENCRE
	b.add_theme_font_override("font", police("ExtraBold")); b.add_theme_font_size_override("font_size", taille)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "icon_normal_color", "icon_hover_color", "icon_pressed_color"]: b.add_theme_color_override(k, ct)
	b.add_theme_color_override("font_disabled_color", Color(CREME, .45)); b.add_theme_color_override("icon_disabled_color", Color(CREME, .4))
	for e in [["normal", c, 7], ["hover", c.lightened(.14), 7], ["pressed", c.darkened(.08), 2], ["disabled", Color("555a7d"), 7]]:
		var s := boite(e[1], 18); s.border_width_bottom = e[2]; s.border_color = Color(e[1]).darkened(.28); s.content_margin_left = 22; s.content_margin_right = 22; s.content_margin_top = 8+(5 if e[0] == "pressed" else 0); s.content_margin_bottom = 8+(0 if e[0] == "pressed" else 5)
		b.add_theme_stylebox_override(e[0], s)
	if icone: b.icon = ico(icone); b.expand_icon = false; b.add_theme_constant_override("icon_max_width", int(taille*1.25)); b.add_theme_constant_override("h_separation", 12)
	b.mouse_entered.connect(func(): if not b.disabled: Son.joue("survol", .5))
	b.pressed.connect(func(): Son.joue("clic", .8)); return b
static func image(t: Texture2D, taille: Vector2, c := Color.WHITE) -> TextureRect:
	var i := TextureRect.new(); i.texture = t; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = taille; i.size = taille; i.modulate = c; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; return i
static func pile(vertical := true, ecart := 12) -> BoxContainer:
	var b: BoxContainer = VBoxContainer.new() if vertical else HBoxContainer.new(); b.add_theme_constant_override("separation", ecart); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; return b
static func ancre(c: Control, a: Vector2, pos: Vector2, taille: Vector2) -> Control:
	c.anchor_left = a.x; c.anchor_right = a.x; c.anchor_top = a.y; c.anchor_bottom = a.y; c.offset_left = pos.x; c.offset_top = pos.y; c.offset_right = pos.x+taille.x; c.offset_bottom = pos.y+taille.y; return c
static func plein(c: Control) -> Control: c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); return c
## un fond qui déborde des marges de l'écran (encoche, coins arrondis)
static func fond(c: Control) -> Control: plein(c); c.offset_left = -400; c.offset_right = 400; return c
static func nombre(n: int) -> String:
	var s := str(absi(n)); var r := ""
	while s.length() > 3: r = " "+s.right(3)+r; s = s.left(-3)
	return ("-" if n < 0 else "")+s+r
static func saute(c: Control, k := 1.18, d := .22) -> void:
	if not c.has_meta("base"): c.set_meta("base", c.scale); c.pivot_offset = c.size/2 if c.scale == Vector2.ONE else c.pivot_offset
	var b: Vector2 = c.get_meta("base"); var t := c.create_tween(); t.tween_property(c, "scale", b*k, d*.35).set_ease(Tween.EASE_OUT); t.tween_property(c, "scale", b, d*.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
static func flotte(parent: Node, pos: Vector2, t: String, c := OR, taille := 34) -> void:
	var l := contour(label(t, taille, c, "Black", HORIZONTAL_ALIGNMENT_CENTER)); parent.add_child(l); l.z_index = 50; l.size = Vector2(300, 50); l.position = pos-Vector2(150, 25); l.pivot_offset = Vector2(150, 25); l.scale = Vector2(.4, .4)
	var w := l.create_tween(); w.tween_property(l, "scale", Vector2.ONE, .16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.parallel().tween_property(l, "position:y", l.position.y-46, .8).set_ease(Tween.EASE_OUT); w.parallel().tween_property(l, "modulate:a", 0.0, .3).set_delay(.55); w.tween_callback(l.queue_free)
