class_name Table3D extends Node3D
## La table : terrain, décor, cartes posées, figurines, ballon et gardien. Aucun calcul de points ici.
const L := 8.0; const P := 3.3; const E := .78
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
var poses: Array = []          # {plaque, fig, pos}
var traces: Array = []
var secousse := 0.0
var cam_base: Transform3D
var or_mat: StandardMaterial3D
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
	for i in 10: _boite(Vector3(2*L/10, .3, 2*P), Vector3(-L+(i+.5)*2*L/10, -.15, 0), sol_mats[i % 2])
	ligne_mat = _mat(Color.WHITE, .9); var w := .07; var a := L-.25; var b := P-.22
	for r in [[Vector3(2*a, .012, w), Vector3(0, 0, -b)], [Vector3(2*a, .012, w), Vector3(0, 0, b)], [Vector3(w, .012, 2*b), Vector3(-a, 0, 0)], [Vector3(w, .012, 2*b), Vector3(a, 0, 0)], [Vector3(w, .012, 2*b), Vector3(0, 0, 0)], [Vector3(w, .012, 4.2), Vector3(a-2.3, 0, 0)], [Vector3(2.3, .012, w), Vector3(a-1.15, 0, -2.1)], [Vector3(2.3, .012, w), Vector3(a-1.15, 0, 2.1)], [Vector3(w, .012, 4.2), Vector3(-a+2.3, 0, 0)], [Vector3(2.3, .012, w), Vector3(-a+1.15, 0, -2.1)], [Vector3(2.3, .012, w), Vector3(-a+1.15, 0, 2.1)]]: _boite(r[0], r[1], ligne_mat, false)
	var to := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 1.5; tm.outer_radius = 1.57; tm.rings = 64; to.mesh = tm; to.scale.y = .1; to.material_override = ligne_mat; add_child(to)
	but = load("res://assets/modeles/but.glb").instantiate(); but.rotation.y = -PI/2; but.position = Vector3(a, 0, 0); add_child(but)
	ballon = load("res://assets/modeles/ballon.glb").instantiate(); ballon.scale = Vector3.ONE*.24; ballon.visible = false; add_child(ballon)
	or_mat = _mat(Color("ffd65a"), .4); or_mat.emission_enabled = true; or_mat.emission = Color("ffc93a"); or_mat.emission_energy_multiplier = .85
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
## la valeur fait avancer vers le but ; la file en profondeur évite les chevauchements
func emplacement(v: int) -> Vector3:
	var x := lerpf(-L+2.75, L-2.9, clampf((v-1)/10.0, 0, 1.06)); var mieux := Vector3(x, 0, 0); var note := -99.0
	for z in ([.35, -1.35, 1.75, -.4, .95] if poses.size() % 2 == 0 else [-1.35, 1.75, .35, .95, -.4]):
		for dx in [0.0, -.6, .6]:
			var p := Vector3(x+dx, 0, z); var d := 9.0
			for q in poses: var e2: Vector3 = q.pos-p; d = minf(d, maxf(absf(e2.x)/1.28, absf(e2.z)/1.68))
			var s := minf(d, 1.0)*4-absf(dx)*.8-(.5 if poses.size() and absf(poses[-1].pos.z-z) < .7 else 0.0)
			if s > note+.01: note = s; mieux = p
	return mieux
func ecran(p: Vector3) -> Vector2: return cam.unproject_position(p)
func pose(c: Dictionary, pos: Vector3) -> Dictionary:
	var pl := Node3D.new(); add_child(pl); pl.position = pos+Vector3(0, .004+.012*poses.size(), 0); var a := MeshInstance3D.new(); a.mesh = plaque_mesh(1.24, 1.62, .06, .15); a.material_override = _mat(Color("fbf6ea"), .5); pl.add_child(a)
	var b := MeshInstance3D.new(); b.mesh = plaque_mesh(1.08, 1.45, .012, .1); b.position.y = .06; b.material_override = _mat(Donnees.COULEURS[c.p].lightened(.05), .5); pl.add_child(b)
	var n := Label3D.new(); n.text = str(c.v); n.font = Ui.police("Black"); n.font_size = 96; n.pixel_size = .0052; n.outline_size = 0; n.modulate = Color("fff8ea"); n.shaded = false; n.position = Vector3(-.33, .08, .46); n.rotation.x = -PI/2; pl.add_child(n); pl.rotation.y = randf_range(-.07, .07)
	var f := figurine(c.n); f.position = Vector3(.04, .07, -.08); pl.add_child(f); pl.scale = Vector3(1.15, .2, 1.15)
	var t := create_tween().set_parallel(); t.tween_property(pl, "scale", Vector3.ONE, .18/vit).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); f.scale = Vector3(E*1.3, .05, E*1.3); t.tween_property(f, "scale", Vector3.ONE*E, .3/vit).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	var d := {"plaque": pl, "fig": f, "pos": pos}; poses.append(d); secousse = maxf(secousse, .05); return d
func figurine(n: int) -> Node3D: var f: Node3D = load("res://assets/modeles/j%02d.glb" % n).instantiate(); f.scale = Vector3.ONE*E; f.rotation.y = -PI/2-.55; return f
func pied(i: int) -> Vector3: return poses[i].pos+Vector3(.42, .3, .22)
func vise(i: int, cible: Vector3) -> void:
	var f: Node3D = poses[i].fig; var d: Vector3 = cible-poses[i].pos; var a: float = atan2(-d.x, -d.z)-poses[i].plaque.rotation.y; create_tween().tween_property(f, "rotation:y", lerp_angle(f.rotation.y, a, 1.0), .1/vit)
func frappe(i: int) -> void:
	var j: Node3D = poses[i].fig.find_child("jambe", true, false)
	if j == null: return
	var t := create_tween(); t.tween_property(j, "rotation:x", -.8, .07/vit); t.tween_property(j, "rotation:x", 1.35, .07/vit); t.tween_property(j, "rotation:x", 0.0, .22/vit).set_ease(Tween.EASE_OUT)
func engage() -> void: ballon.visible = true; ballon.scale = Vector3.ONE*.24; ballon.position = pied(0)+Vector3(0, 3, 0); var t := create_tween(); t.tween_property(ballon, "position", pied(0), .28/vit).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); await t.finished
func _arc(a: Vector3, b: Vector3, h: float, t: float) -> Vector3: return a.lerp(b, t)+Vector3(0, h*4*t*(1-t), 0)
func passe_vers(i: int, elan: int) -> void:
	var a := ballon.position; var b := pied(i); var h := clampf(a.distance_to(b)*.22, .5, 1.5); vise(i-1, b); frappe(i-1); vise(i, Vector3(L, 0, 0) if true else a)
	var tr := MeshInstance3D.new(); tr.material_override = or_mat; tr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(tr); traces.append(tr); var r := clampf(.045+.012*elan, .045, .16); await get_tree().create_timer(.07/vit).timeout
	var t := create_tween(); t.tween_method(func(k: float): ballon.position = _arc(a, b, h, k); ballon.rotate_z(-.35); tr.mesh = tuyau(a, b, h, k, r), 0.0, 1.0, .24/vit); await t.finished
func tuyau(a: Vector3, b: Vector3, h: float, k: float, r: float) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var N := 16; var c := []
	for i in N+1:
		var u := k*i/N; var p := _arc(a, b, h, u); var d := (_arc(a, b, h, u+.02)-p).normalized(); var x := d.cross(Vector3.UP).normalized(); var y := x.cross(d); var ra := r*(.35+.65*u); var l := []
		for j in 7: var q := j*TAU/6; l.append([p+(x*cos(q)+y*sin(q))*ra, x*cos(q)+y*sin(q)])
		c.append(l)
	for i in N:
		for j in 7: for m in [i, i+1]: st.set_normal(c[m][j][1]); st.add_vertex(c[m][j][0])
	return st.commit()
func tacle() -> void:
	var f: Node3D = load("res://assets/modeles/tacleur.glb").instantiate(); f.scale = Vector3.ONE*.78; add_child(f); var c: Vector3 = ballon.position; var dep := c+Vector3(3.4, -.2, 1.2); f.position = dep; f.look_at(Vector3(c.x, dep.y, c.z)); secousse = .1
	var t := create_tween(); t.tween_property(f, "position", Vector3(c.x+.25, .1, c.z+.1), .17/vit).set_ease(Tween.EASE_IN); await t.finished
	secousse = .42; var b := create_tween().set_parallel(); b.tween_property(ballon, "position", c+Vector3(-3, 2.5, 4.5), .45/vit); b.tween_property(ballon, "rotation:x", 14.0, .45/vit); b.tween_property(f, "position", Vector3(c.x-2.4, .1, c.z-.7), .45/vit).set_ease(Tween.EASE_OUT); poussiere(c, Color("d8362f"), 16)
	if poses.size(): var g: Node3D = poses[-1].fig; b.tween_property(g, "rotation:x", 1.4, .2/vit)
	await b.finished; ballon.visible = false; var z := create_tween(); z.tween_property(f, "scale", Vector3.ONE*.01, .15/vit); z.tween_callback(f.queue_free)
func tir(marque: bool, puissance: float) -> void:
	var a := ballon.position; vise(poses.size()-1, Vector3(L, 0, 0)); await get_tree().create_timer(.08/vit).timeout; frappe(poses.size()-1); await get_tree().create_timer(.08/vit).timeout; secousse = .1+.25*puissance
	var cote: float = [-1, 1].pick_random(); var b := Vector3(L+.55, randf_range(.9, 1.55), cote*randf_range(.9, 1.6)) if marque else Vector3(L-1.0, 1.05, cote*.7); var h := .35; var tr := MeshInstance3D.new(); tr.material_override = or_mat; add_child(tr); traces.append(tr)
	var t := create_tween().set_parallel(); t.tween_method(func(k: float): ballon.position = _arc(a, b, h, k); ballon.rotate_z(-.6); tr.mesh = tuyau(a, b, h, k, .06+.09*puissance), 0.0, 1.0, .3/vit); t.tween_property(gardien, "position", Vector3(L-.6, .35, -b.z*.7 if marque else b.z*.75), .28/vit).set_ease(Tween.EASE_OUT); t.tween_property(gardien, "rotation:x", cote*(.8 if marque else -.7), .28/vit); await t.finished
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
	secousse = move_toward(secousse, 0, d*1.3); var v := get_viewport().get_visible_rect().size; cam.keep_aspect = Camera3D.KEEP_WIDTH if v.x/v.y < 1.777 else Camera3D.KEEP_HEIGHT; cam.fov = 55.55 if cam.keep_aspect == Camera3D.KEEP_WIDTH else 33.0; cam.transform = cam_base
	if secousse > 0: cam.position += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0)*secousse*.32
	if gardien and absf(gardien.rotation.x) < .05: gardien.scale.y = gardien.scale.x*(1+.025*sin(Time.get_ticks_msec()*.005))
	if ballon.visible and poses.size() and traces.size() == 0: ballon.rotate_y(d*1.2)
