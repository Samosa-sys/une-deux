class_name Table3D extends Node3D
## La table : les 15 cases, le décor, cartes posées, adversaires, dé, ballon et gardien. Aucun calcul de points ici.
const L := 8.0; const P := 3.3; const E := .78
const X0 := -6.05; const LC := 2.5; const PC := 2.12      # centre de la première zone, largeur et profondeur d'une case
var cam: Camera3D
var env: Environment
var soleil: DirectionalLight3D
var sol_mats: Array[StandardMaterial3D] = []
var ligne_mat: StandardMaterial3D
var bord_mat: StandardMaterial3D
var fond_mat: StandardMaterial3D
var decor: Node3D
var ech := -1
var ballon: Node3D
var gardien: Node3D
var but: Node3D
var cases: Array[StandardMaterial3D] = []
var noeuds_cases: Array[MeshInstance3D] = []
var zones: Array[Label3D] = []
var menaces: Array[Label3D] = []     # « 7+ » : le chiffre qu'il faut pour passer
var advs := {}                 # case -> {base, fig}
var zoom := 0.0; var vise_zoom := Vector3.ZERO
var poses: Array = []          # {plaque, fig, pos}
var traces: Array = []
var secousse := 0.0
var cam_base: Transform3D
var or_mat: StandardMaterial3D
var creme_mat: StandardMaterial3D
var vit := 1.0
static var _gl := {}
func _ready() -> void:
	env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_energy = .62
	var ciel := Sky.new(); var pm := PanoramaSkyMaterial.new(); pm.panorama = load("res://assets/textures/studio.hdr"); ciel.sky_material = pm; env.sky = ciel; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR;
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	soleil = DirectionalLight3D.new(); soleil.rotation_degrees = Vector3(-52, -32, 0); soleil.light_energy = 1.15; soleil.light_color = Color("fff0d8"); soleil.shadow_enabled = true; soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; soleil.shadow_blur = 1.4; soleil.directional_shadow_max_distance = 42; soleil.shadow_opacity = .72; add_child(soleil)
	cam = Camera3D.new(); cam.fov = 33; cam.position = Vector3(0, 11.4, 16.2); add_child(cam); cam.look_at(Vector3(0, 0, .25)); cam.v_offset = -.55; cam_base = cam.transform
	fond_mat = _mat(Color.WHITE, 1); var fond := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(260, 160); fond.mesh = pl; fond.material_override = fond_mat; fond.position = Vector3(0, -.32, -20); add_child(fond)
	bord_mat = _mat(Color.WHITE, .55); bord_mat.albedo_texture = load("res://assets/textures/bois.jpg"); bord_mat.uv1_triplanar = true; bord_mat.uv1_scale = Vector3(.35, .35, .35)
	for r in [[Vector3(2*L+1.5, .5, .55), Vector3(0, -.06, -P-.27)], [Vector3(2*L+1.5, .5, .55), Vector3(0, -.06, P+.27)], [Vector3(.75, .5, 2*P), Vector3(-L-.375, -.06, 0)], [Vector3(.75, .5, 2*P), Vector3(L+.375, -.06, 0)]]: _boite(r[0], r[1], bord_mat)
	for i in 2: var m := _mat(Color.WHITE, .95); sol_mats.append(m)
	var g0 := X0-LC/2; var g1 := X0+LC*4.5; _boite(Vector3(g0+L, .3, 2*P), Vector3((g0-L)/2, -.15, 0), sol_mats[1]); _boite(Vector3(L-g1, .3, 2*P), Vector3((g1+L)/2, -.15, 0), sol_mats[1])
	for i in 5: _boite(Vector3(LC, .3, 2*P), Vector3(X0+i*LC, -.15, 0), sol_mats[i % 2])
	for k in Partie.N:
		var c := MeshInstance3D.new(); c.mesh = plaque_mesh(LC-.2, PC-.2, .012, .24); var mc := StandardMaterial3D.new(); mc.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mc.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mc.albedo_color = Color(1, 1, 1, .1); c.material_override = mc; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.position = centre(k)+Vector3(0, .012, 0); add_child(c); cases.append(mc); noeuds_cases.append(c)
		var t := Label3D.new(); t.font = Ui.police("Black"); t.font_size = 96; t.pixel_size = .0072; t.outline_size = 0; t.modulate = Color(1, .93, .9, .92); t.shaded = false; t.position = centre(k)+Vector3(0, .04, .1); t.rotation.x = -PI/2; t.visible = false; add_child(t); menaces.append(t)
	for i in 5:
		var z := Label3D.new(); z.text = "×%d" % (i+1); z.font = Ui.police("Black"); z.font_size = 128; z.pixel_size = .0042+.0004*i; z.outline_size = 26; z.outline_modulate = Ui.ENCRE; z.modulate = Color("fff8ea").lerp(Ui.OR, i/4.0); z.shaded = false; z.position = Vector3(X0+i*LC, .5, P+.5); z.rotation.x = -.6; z.no_depth_test = true; z.render_priority = 2; z.outline_render_priority = 1; add_child(z); zones.append(z)
	ligne_mat = _mat(Color.WHITE, .9); var w := .07; var a := L-.25; var b := P-.22
	for r in [[Vector3(2*a, .012, w), Vector3(0, 0, -b)], [Vector3(2*a, .012, w), Vector3(0, 0, b)], [Vector3(w, .012, 2*b), Vector3(-a, 0, 0)], [Vector3(w, .012, 2*b), Vector3(a, 0, 0)], [Vector3(w, .012, 4.2), Vector3(a-2.3, 0, 0)], [Vector3(2.3, .012, w), Vector3(a-1.15, 0, -2.1)], [Vector3(2.3, .012, w), Vector3(a-1.15, 0, 2.1)]]: _boite(r[0], r[1], ligne_mat, false)
	but = load("res://assets/modeles/but.glb").instantiate(); but.rotation.y = -PI/2; but.position = Vector3(a, 0, 0); add_child(but)
	ballon = load("res://assets/modeles/ballon.glb").instantiate(); ballon.scale = Vector3.ONE*.24; ballon.visible = false; add_child(ballon)
	creme_mat = _mat(Color("fff8ea"), .5); creme_mat.emission_enabled = true; creme_mat.emission = Color("fff8ea"); creme_mat.emission_energy_multiplier = .45; or_mat = _mat(Color("ffd65a"), .4); or_mat.emission_enabled = true; or_mat.emission = Color("ffc93a"); or_mat.emission_energy_multiplier = .85
func _mat(c: Color, r := .6) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = r; return m
func _boite(t: Vector3, p: Vector3, m: Material, ombre := true) -> void:
	var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = t; i.mesh = b; i.position = p; i.material_override = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i)
func lieu(e: int) -> void:
	e = e % 8 if e > 7 else e
	if e == ech: return
	ech = e; var d: Dictionary = Donnees.ECHELONS[e]
	if decor: decor.queue_free()
	decor = load("res://assets/modeles/decor_%d.glb" % e).instantiate(); decor.scale = Vector3.ONE*1.02; decor.position = Vector3(0, -.3, .9); add_child(decor)
	sol_mats[0].albedo_color = Color(d.sol); sol_mats[1].albedo_color = Color(d.sol2).darkened(.05); ligne_mat.albedo_color = Color(d.ligne); bord_mat.albedo_color = Color(d.bord).lightened(.15); fond_mat.albedo_color = Color(d.ciel).lerp(Color(d.sol), .5).darkened(.12)
	var nuit: bool = e >= 5; env.background_color = Color(d.ciel); env.ambient_light_color = Color(d.ciel).lerp(Color.WHITE, .45 if nuit else .7); env.ambient_light_energy = .46 if nuit else .37; soleil.light_energy = .58 if nuit else .64; soleil.light_color = Color("cfdcff") if nuit else Color("fff0d8")
	env.fog_enabled = true; env.fog_light_color = Color(d.ciel); env.fog_density = .0; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 30; env.fog_depth_end = 95; env.fog_density = .8
func garde(id: String, seed_nom := "") -> void:
	if gardien: gardien.queue_free()
	gardien = load("res://assets/modeles/%s.glb" % ("b_"+id if id else "g_%d" % (hash(seed_nom) % 4))).instantiate(); var k := .98 if id else .86; gardien.scale = Vector3.ONE*k; gardien.rotation.y = PI/2; gardien.position = Vector3(L-.55, 0, 0); add_child(gardien)

# ---------------------------------------------------------------- cartes posées
static func plaque_mesh(w: float, h: float, e: float, r: float) -> ArrayMesh:
	var k := "%s%s%s" % [w, h, e]
	if _gl.has(k): return _gl[k]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var pts := PackedVector2Array()
	for q in 4: for i in 7: var a := q*PI/2+i*PI/12; pts.append(Vector2((w/2-r)*(1 if q in [0, 3] else -1)+r*cos(a), (h/2-r)*(1 if q < 2 else -1)+r*sin(a)))
	for i in pts.size():
		var a := pts[i]; var b := pts[(i+1) % pts.size()]; var n := Vector3((a.y-b.y)*-1, 0, -(b.x-a.x)).normalized()
		st.set_normal(Vector3.UP); st.add_vertex(Vector3(0, e, 0)); st.add_vertex(Vector3(a.x, e, a.y)); st.add_vertex(Vector3(b.x, e, b.y)); st.set_normal(n)
		for v in [Vector3(a.x, e, a.y), Vector3(a.x, 0, a.y), Vector3(b.x, e, b.y), Vector3(b.x, e, b.y), Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y)]: st.add_vertex(v)
	_gl[k] = st.commit(); return _gl[k]
static func centre(k: int) -> Vector3: return Vector3(X0+int(k/3.0)*LC, 0, (k % 3-1)*PC)
## case sous le pointeur, ou -1
func case_sous(q: Vector2) -> int:
	var o := cam.project_ray_origin(q); var d := cam.project_ray_normal(q)
	if absf(d.y) < .001: return -1
	var p := o+d*(-o.y/d.y); var c := roundi((p.x-X0)/LC); var r := roundi(p.z/PC)+1
	return c*3+r if c >= 0 and c < 5 and r >= 0 and r < 3 and absf(p.x-X0-c*LC) < LC*.5 else -1
func menace(k: int, n: int) -> void:
	menaces[k].visible = n > 0
	if n > 0: menaces[k].text = "%d+" % n
func peint(k: int, c: Color, haut := 0.0) -> void:
	if cases[k].albedo_color != c: cases[k].albedo_color = c
	noeuds_cases[k].position.y = .012+haut
func ecran(p: Vector3) -> Vector2: return cam.unproject_position(p)
func pose(c: Dictionary, pos: Vector3) -> Dictionary:
	var pl := Node3D.new(); add_child(pl); pl.position = pos+Vector3(0, .004+.012*poses.size(), 0); var a := MeshInstance3D.new(); a.mesh = plaque_mesh(1.62, 1.62, .06, .17); a.material_override = _mat(Color("fbf6ea"), .5); pl.add_child(a)
	var b := MeshInstance3D.new(); b.mesh = plaque_mesh(1.44, 1.44, .012, .12); b.position.y = .06; b.material_override = _mat(Donnees.couleur(c.v).lightened(.05), .5); pl.add_child(b)
	var n := Label3D.new(); n.text = str(c.v); n.font = Ui.police("Black"); n.font_size = 96; n.pixel_size = .0074; n.outline_size = 0; n.modulate = Color("fff8ea"); n.shaded = false; n.position = Vector3(-.42, .08, .4); n.rotation.x = -PI/2; pl.add_child(n); pl.rotation.y = randf_range(-.07, .07)
	var f := figurine(Donnees.perso(c.v, c.get("n", 0))); f.position = Vector3(.24, .07, -.14); pl.add_child(f); pl.scale = Vector3(1.15, .2, 1.15)
	var t := create_tween().set_parallel(); t.tween_property(pl, "scale", Vector3.ONE, .18/vit).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); f.scale = Vector3(E*1.3, .05, E*1.3); t.tween_property(f, "scale", Vector3.ONE*E, .3/vit).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	var d := {"plaque": pl, "fig": f, "pos": pos}; poses.append(d); secousse = maxf(secousse, .05); return d
func figurine(n: int) -> Node3D: var f: Node3D = load("res://assets/modeles/j%02d.glb" % n).instantiate(); f.scale = Vector3.ONE*E; f.rotation.y = -PI/2-.55; return f
func pied(i: int) -> Vector3: return poses[i].pos+Vector3(.62, .3, .22)
func vise(i: int, cible: Vector3) -> void:
	var f: Node3D = poses[i].fig; var d: Vector3 = cible-poses[i].pos; var a: float = atan2(-d.x, -d.z)-poses[i].plaque.rotation.y; create_tween().tween_property(f, "rotation:y", lerp_angle(f.rotation.y, a, 1.0), .1/vit)
func frappe(i: int) -> void:
	var j: Node3D = poses[i].fig.find_child("jambe", true, false)
	if j == null: return
	var t := create_tween(); t.tween_property(j, "rotation:x", -.8, .07/vit); t.tween_property(j, "rotation:x", 1.35, .07/vit); t.tween_property(j, "rotation:x", 0.0, .22/vit).set_ease(Tween.EASE_OUT)
var deco: Array = []
## les cases spéciales : étoile, flaque, tremplin, glace
func terrain(p: Partie) -> void:
	for d in deco: d.queue_free()
	deco.clear()
	for k in Partie.N: var sp: bool = p.sol[k] != 0; menaces[k].position.z = centre(k).z+(.52 if sp else .1); menaces[k].pixel_size = .0052 if sp else .0072; menaces[k].modulate = Color("8f1d14") if sp else Color(1, .93, .9, .92)
	for k in Partie.N:
		var t: int = p.sol[k]; var gel: bool = p.boss == "glacon" and k >= 9
		if t == Partie.VIDE and not gel: continue
		var n := Node3D.new(); add_child(n); deco.append(n); n.position = centre(k)+Vector3(0, .003, 0); var m := MeshInstance3D.new(); m.mesh = plaque_mesh(LC-.24, PC-.24, .006, .3 if t != Partie.FLAQUE else .8); var c: Color = Color("cfeeff") if gel else [Color.WHITE, Color("ffce3d"), Color("2f8fe0"), Color("ff8a2b"), Color("6a4fd0"), Color("8fce5a")][t]; m.material_override = _mat(c, .12 if t == Partie.FLAQUE or gel else .6); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m)
		if t == Partie.BASSE and not gel:
			var et := Label3D.new(); et.text = "1 à %d" % Partie.BAS_MAX; et.font = Ui.police("Black"); et.font_size = 96; et.pixel_size = .0062; et.outline_size = 0; et.modulate = Color("23501a"); et.shaded = false; et.rotation.x = -PI/2; et.position = Vector3(0, .022, -.2); n.add_child(et)
		elif t != Partie.FLAQUE or gel:
			var i := _icone("gel" if gel else ["", "etoile", "", "tremplin", "tunnel"][t], 1.0, Color("5aa9dd") if gel else Color("fffbe8")); i.position = Vector3(0, .022, -.2 if not gel else 0.0); i.rotation.y = -PI/2 if t == Partie.TREMPLIN else 0.0; n.add_child(i)
		else:
			for q in 3: var g := MeshInstance3D.new(); g.mesh = plaque_mesh(.5-.1*q, .1, .004, .05); g.material_override = _mat(Color("bfe6ff"), .3); g.position = Vector3(-.4+.45*q, .01, -.35+.33*q); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(g)
func _icone(n: String, taille: float, c: Color, plat := true) -> Sprite3D:
	var i := Sprite3D.new(); i.texture = Ui.ico(n); i.pixel_size = taille/maxf(1, i.texture.get_width()); i.modulate = c; i.shaded = false; i.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	if plat: i.axis = Vector3.AXIS_Y
	else: i.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return i
func adversaires(p: Partie) -> void:
	vide_adversaires()
	for k in Partie.N: if p.s.adv[k] > 0: _adversaire(k, p.s.adv[k], p.s.typ[k])
	maj_adversaires(p)
## chiffres (le chef renforce les autres), flèches des patrouilles et couronne
func maj_adversaires(p: Partie) -> void:
	for k in advs:
		var d: Dictionary = advs[k]; var v := p.chiffre(k); d.num.text = str(v); d.num.pixel_size = .0074 if v < 10 else .006; d.num.modulate = Color("ffcf4a") if v > p.s.adv[k] else Color("ffd9d2")
		if p.s.chef == k and not d.has("couronne"): var c := _icone("couronne", .62, Ui.OR, false); c.position = Vector3(.24, 1.95, -.14); d.base.add_child(c); d["couronne"] = c
		var va := p.ira(k) if p.s.pat[k] != 0 else -1
		if va >= 0:
			if not d.has("fleche"): var f := Node3D.new(); var rond := MeshInstance3D.new(); rond.mesh = plaque_mesh(.74, .74, .05, .36); rond.material_override = _mat(Color("2b1f47"), .5); f.add_child(rond); var i := _icone("fleche", .56, Ui.OR); i.position.y = .06; f.add_child(i); d.base.add_child(f); d["fleche"] = f
			d.fleche.visible = true; d.fleche.position = Vector3(-.62, .07, 1.06*signf(va-k)); d.fleche.rotation.y = 0.0 if va < k else PI
		elif d.has("fleche"): d.fleche.visible = false
## les patrouilles changent de case
func bouge(l: Array) -> void:
	if l.is_empty(): return
	var nouveaux := {}; var t := create_tween().set_parallel()
	for m in l:
		if not advs.has(m[0]): continue
		var d: Dictionary = advs[m[0]]; advs.erase(m[0]); nouveaux[m[1]] = d
		if d.has("fleche"): d.fleche.visible = false
		t.tween_property(d.base, "position", centre(m[1])+Vector3(0, .02, 0), .2/vit).set_trans(Tween.TRANS_SINE); t.tween_property(d.fig, "position:y", .35, .1/vit); t.tween_property(d.fig, "position:y", .07, .1/vit).set_delay(.1/vit)
	advs.merge(nouveaux, true)
	if nouveaux.size(): await t.finished
	else: t.kill()
func _adversaire(k: int, v: int, typ := 0) -> void:
	var b := Node3D.new(); add_child(b); b.position = centre(k)+Vector3(0, .02, 0); var a := MeshInstance3D.new(); a.mesh = plaque_mesh(1.62, 1.62, .06, .17); a.material_override = _mat(Color("2b1f47"), .5); b.add_child(a); var c := MeshInstance3D.new(); c.mesh = plaque_mesh(1.44, 1.44, .012, .12); c.position.y = .06; c.material_override = _mat(Color(Donnees.TYPES[typ].col) if typ else Color("5a3f92"), .5); b.add_child(c)
	if typ: var ic := _icone("p_"+["", "vigile", "jaloux", "copieur", "saboteur"][typ], .74, Color.WHITE, false); ic.position = Vector3(.24, 2.02, -.14); b.add_child(ic)
	var n := Label3D.new(); n.text = str(v); n.font = Ui.police("Black"); n.font_size = 96; n.pixel_size = .0074 if v < 10 else .006; n.outline_size = 0; n.modulate = Color("ffd9d2"); n.shaded = false; n.position = Vector3(-.4, .08, .4); n.rotation.x = -PI/2; b.add_child(n)
	var f: Node3D = load("res://assets/modeles/adv_%d.glb" % (0 if v <= 4 else (1 if v <= 7 else 2))).instantiate(); var e := .7+.022*v; f.scale = Vector3.ONE*e; f.rotation.y = PI/2+.55; f.position = Vector3(.24, .07, -.14); b.add_child(f)
	b.scale = Vector3.ONE*.01; var t := create_tween(); t.tween_interval(.04*k/vit); t.tween_property(b, "scale", Vector3.ONE, .28/vit).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); advs[k] = {"base": b, "fig": f, "num": n}
func vide_adversaires() -> void:
	for k in advs: var b: Node3D = advs[k].base; var t := create_tween(); t.tween_property(b, "scale", Vector3.ONE*.01, .15/vit); t.tween_callback(b.queue_free)
	advs.clear()
## l'adversaire battu s'envole
func bat(k: int) -> void:
	if not advs.has(k): return
	var b: Node3D = advs[k].base; advs.erase(k); poussiere(b.position+Vector3(0, .5, 0), Color("8a5bd0"), 16); secousse = maxf(secousse, .14); var t := create_tween().set_parallel(); t.tween_property(b, "position", b.position+Vector3(randf_range(-.6, .6), 3.2, -1.5), .4/vit).set_ease(Tween.EASE_OUT); t.tween_property(b, "rotation", Vector3(randf_range(-5, 5), 6, randf_range(-3, 3)), .4/vit); t.tween_property(b, "scale", Vector3.ONE*.01, .4/vit).set_ease(Tween.EASE_IN); t.chain().tween_callback(b.queue_free)
func tremble(ks: Array) -> void:
	for k in ks: if advs.has(k): var f: Node3D = advs[k].fig; var t := create_tween().set_loops(4); t.tween_property(f, "position:y", .3, .07); t.tween_property(f, "position:y", .07, .07)

# ---------------------------------------------------------------- le dé
const FACES := [Vector3.UP, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN]
static func _vers(n: Vector3) -> Basis: return Basis(Vector3.RIGHT, PI) if n == Vector3.DOWN else (Basis() if n == Vector3.UP else Basis(Vector3.UP.cross(n).normalized(), PI/2))
func lance_de(k: int, rouge: int, face: int) -> void:
	var d := Node3D.new(); add_child(d); d.add_child(load("res://assets/modeles/de.glb").instantiate())
	for i in 6:
		var m := MeshInstance3D.new(); m.mesh = plaque_mesh(.76, .76, .03, .16); m.material_override = _mat(Color("e0412f") if i < rouge else Color("2fae6c"), .4); m.transform = Transform3D(_vers(FACES[i]), FACES[i]*.485); d.add_child(m)
		var s := Sprite3D.new(); s.texture = Ui.ico("tacle" if i < rouge else "ballon"); s.pixel_size = .58/maxf(1, s.texture.get_width()); s.axis = Vector3.AXIS_Y; s.transform = Transform3D(_vers(FACES[i]), FACES[i]*.525); s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD; d.add_child(s)
	var c := centre(k); var bas := Vector3(clampf(c.x+1.9, -4, 5), .72, 1.35 if c.z < 1 else -.6); var haut := bas+Vector3(-3.2, 4.2, 2.0); var fin := Basis(Vector3.UP, randf_range(-.5, .5))*_vers(FACES[face-1]).inverse(); var axe := Vector3(randf_range(.4, 1), randf_range(-.4, .4), -1).normalized(); d.scale = Vector3.ONE*1.45; vise_zoom = bas
	create_tween().tween_property(self, "zoom", 1.0, .35/vit).set_trans(Tween.TRANS_SINE)
	var t := create_tween(); t.tween_method(func(u: float):
		var p := haut.lerp(bas, 1-pow(1-u, 1.7)); p.y = bas.y+absf(cos(u*PI*2.5))*pow(1-u, 1.3)*3.4; d.position = p; d.basis = (Basis(axe, pow(1-u, 1.6)*17.0)*fin).scaled(Vector3.ONE*1.45), 0.0, 1.0, 1.0/vit)
	await t.finished; secousse = .16; var ok := face > rouge; poussiere(bas, Color("2fae6c") if ok else Color("e0412f"), 22); await get_tree().create_timer(.34/vit).timeout
	create_tween().tween_property(self, "zoom", 0.0, .25/vit).set_trans(Tween.TRANS_SINE); var z := create_tween(); z.tween_property(d, "scale", Vector3.ONE*.01, .16/vit); z.tween_callback(d.queue_free)
func engage() -> void: ballon.visible = true; ballon.scale = Vector3.ONE*.24; ballon.position = pied(0)+Vector3(0, 3, 0); var t := create_tween(); t.tween_property(ballon, "position", pied(0), .28/vit).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); await t.finished
func _arc(a: Vector3, b: Vector3, h: float, t: float) -> Vector3: return a.lerp(b, t)+Vector3(0, h*4*t*(1-t), 0)
func passe_vers(i: int, elan: int, or_ := false) -> void:
	var a := ballon.position; var b := pied(i); var h := clampf(a.distance_to(b)*.22, .5, 1.5); vise(i-1, b); frappe(i-1); vise(i, Vector3(L, 0, 0) if true else a)
	var tr := MeshInstance3D.new(); tr.material_override = or_mat if or_ else creme_mat; tr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(tr); traces.append(tr); var r := clampf(.045+.012*elan, .045, .16); await get_tree().create_timer(.07/vit).timeout
	var w: WeakRef = weakref(tr)
	var t := create_tween(); t.tween_method(func(k: float): ballon.position = _arc(a, b, h, k); ballon.rotate_z(-.35); _trace(w, a, b, h, k, r), 0.0, 1.0, .24/vit); await t.finished
## redessine le tracé du ballon, sauf si la table a été rangée entre-temps
func _trace(w: WeakRef, a: Vector3, b: Vector3, h: float, k: float, r: float) -> void:
	var tr = w.get_ref()
	if tr: tr.mesh = tuyau(a, b, h, k, r)
func tuyau(a: Vector3, b: Vector3, h: float, k: float, r: float) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var N := 16; var c := []
	for i in N+1:
		var u := k*i/N; var p := _arc(a, b, h, u); var d := (_arc(a, b, h, u+.02)-p).normalized(); var x := d.cross(Vector3.UP).normalized(); var y := x.cross(d); var ra := r*(.35+.65*u); var l := []
		for j in 7: var q := j*TAU/6; l.append([p+(x*cos(q)+y*sin(q))*ra, x*cos(q)+y*sin(q)])
		c.append(l)
	for i in N:
		for j in 7: for m in [i, i+1]: st.set_normal(c[m][j][1]); st.add_vertex(c[m][j][0])
	return st.commit()
func tacle(k := -1) -> void:
	var f: Node3D = load("res://assets/modeles/tacleur.glb").instantiate(); f.scale = Vector3.ONE*.78; add_child(f); var c: Vector3 = ballon.position; var dep := c+Vector3(3.4, -.2, 1.2)
	if advs.has(k): dep = centre(k)+Vector3(0, .1, 0); advs[k].base.queue_free(); advs.erase(k)
	if dep.distance_to(c) < .3: dep.x += .5
	f.position = dep; f.look_at(Vector3(c.x, dep.y, c.z)); secousse = .1
	var t := create_tween(); t.tween_property(f, "position", Vector3(c.x+.25, .1, c.z+.1), .17/vit).set_ease(Tween.EASE_IN); await t.finished
	secousse = .42; var b := create_tween().set_parallel(); b.tween_property(ballon, "position", c+Vector3(-3, 2.5, 4.5), .45/vit); b.tween_property(ballon, "rotation:x", 14.0, .45/vit); b.tween_property(f, "position", Vector3(c.x-2.4, .1, c.z-.7), .45/vit).set_ease(Tween.EASE_OUT); poussiere(c, Color("d8362f"), 16)
	if poses.size(): var g: Node3D = poses[-1].fig; b.tween_property(g, "rotation:x", 1.4, .2/vit)
	await b.finished; ballon.visible = false; var z := create_tween(); z.tween_property(f, "scale", Vector3.ONE*.01, .15/vit); z.tween_callback(f.queue_free)
func tir(marque: bool, puissance: float) -> void:
	var a := ballon.position; vise(poses.size()-1, Vector3(L, 0, 0)); await get_tree().create_timer(.08/vit).timeout; frappe(poses.size()-1); await get_tree().create_timer(.08/vit).timeout; secousse = .1+.25*puissance
	var cote: float = [-1, 1].pick_random(); var b := Vector3(L+.55, randf_range(.9, 1.55), cote*randf_range(.9, 1.6)) if marque else Vector3(L-1.0, 1.05, cote*.7); var h := .35; var tr := MeshInstance3D.new(); tr.material_override = or_mat; add_child(tr); traces.append(tr)
	var w: WeakRef = weakref(tr)
	var t := create_tween().set_parallel(); t.tween_method(func(k: float): ballon.position = _arc(a, b, h, k); ballon.rotate_z(-.6); _trace(w, a, b, h, k, .06+.09*puissance), 0.0, 1.0, .3/vit); t.tween_property(gardien, "position", Vector3(L-.6, .35, -b.z*.7 if marque else b.z*.75), .28/vit).set_ease(Tween.EASE_OUT); t.tween_property(gardien, "rotation:x", cote*(.8 if marque else -.7), .28/vit); await t.finished
	if marque:
		secousse = .5; poussiere(b, Color("ffd65a"), 40); poussiere(b, Color("fff8ea"), 30); var n := create_tween(); n.tween_property(but, "scale", Vector3(1, 1, 1.35), .08); n.tween_property(but, "scale", Vector3.ONE, .5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); var ch := create_tween(); ch.tween_property(ballon, "position:y", .24, .4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	else:
		secousse = maxf(secousse, .22); poussiere(b, Color("fff8ea"), 12); var r := create_tween().set_parallel(); r.tween_property(ballon, "position", b+Vector3(-4.5, .6, cote*3.4), .4/vit).set_ease(Tween.EASE_OUT); r.tween_property(gardien, "position:x", L-.3, .08/vit); await r.finished; ballon.visible = false
func replace_gardien() -> void:
	if gardien: var t := create_tween().set_parallel(); t.tween_property(gardien, "position", Vector3(L-.55, 0, 0), .3); t.tween_property(gardien, "rotation:x", 0.0, .3)
func celebre() -> void:
	for q in poses: var f: Node3D = q.fig; var t := create_tween().set_loops(5); t.tween_property(f, "position:y", .55, .16).set_ease(Tween.EASE_OUT).set_delay(randf()*.12); t.tween_property(f, "position:y", .07, .16).set_ease(Tween.EASE_IN)
func range_table(d := .18) -> void:
	for tr in traces: tr.queue_free()
	traces.clear(); var l := poses.duplicate(); poses.clear(); ballon.visible = false
	for q in l: var p: Node3D = q.plaque; var t := create_tween(); t.tween_property(p, "scale", Vector3.ONE*.01, d/vit).set_ease(Tween.EASE_IN); t.tween_callback(p.queue_free)
func poussiere(p: Vector3, c: Color, n := 14) -> void:
	var e := CPUParticles3D.new(); var m := BoxMesh.new(); m.size = Vector3(.12, .12, .03); var mt := _mat(c, .7); m.material = mt; e.mesh = m; e.amount = n; e.one_shot = true; e.explosiveness = .95; e.lifetime = .9; e.direction = Vector3.UP; e.spread = 80; e.initial_velocity_min = 2; e.initial_velocity_max = 5.5; e.gravity = Vector3(0, -10, 0); e.angular_velocity_min = -400; e.angular_velocity_max = 400; e.scale_amount_min = .6; e.scale_amount_max = 1.4; e.position = p; add_child(e); e.emitting = true; e.finished.connect(e.queue_free)
func _process(d: float) -> void:
	secousse = move_toward(secousse, 0, d*1.3); var v := get_viewport().get_visible_rect().size; cam.keep_aspect = Camera3D.KEEP_WIDTH if v.x/v.y < 1.777 else Camera3D.KEEP_HEIGHT; cam.fov = (55.55 if cam.keep_aspect == Camera3D.KEEP_WIDTH else 33.0)*(1-.2*zoom); cam.transform = cam_base.translated(Vector3(vise_zoom.x*.35, 0, vise_zoom.z*.2)*zoom)
	if secousse > 0: cam.position += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0)*secousse*.32
	if gardien and absf(gardien.rotation.x) < .05: gardien.scale.y = gardien.scale.x*(1+.025*sin(Time.get_ticks_msec()*.005))
	if ballon.visible and poses.size() and traces.size() == 0: ballon.rotate_y(d*1.2)
