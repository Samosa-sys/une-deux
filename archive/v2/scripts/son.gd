extends Node
## Musique (trois couches synchrones pendant un match) et bruitages.
var pistes: Array[AudioStreamPlayer] = []
var ma: AudioStreamPlayer
var mb: AudioStreamPlayer
var foule: AudioStreamPlayer
var actuel := ""
var sync: AudioStreamSynchronized
var cible := [0.0, -60.0, -60.0]
var vol := [0.0, -60.0, -60.0]
var _c := {}
var _i := 0
var _der := {}
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in ["Musique", "Sons"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1, n); AudioServer.set_bus_send(AudioServer.bus_count-1, "Master")
	var lim := AudioEffectHardLimiter.new(); lim.ceiling_db = -.6; AudioServer.add_bus_effect(0, lim)
	for i in 16: var p := AudioStreamPlayer.new(); p.bus = "Sons"; add_child(p); pistes.append(p)
	ma = AudioStreamPlayer.new(); mb = AudioStreamPlayer.new(); foule = AudioStreamPlayer.new()
	for m in [ma, mb]: m.bus = "Musique"; add_child(m)
	foule.bus = "Sons"; foule.volume_db = -60; add_child(foule); volumes()
func volumes() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musique"), linear_to_db(maxf(.0001, Profil.opt.musique)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Sons"), linear_to_db(maxf(.0001, Profil.opt.sons)))
func _st(c: String):
	if not _c.has(c): _c[c] = load("res://assets/"+c) if ResourceLoader.exists("res://assets/"+c) else null
	return _c[c]
func joue(n: String, v := 1.0, haut := 1.0, var_ := .03) -> void:
	var s = _st("sons/"+n+".wav"); if s == null: return
	var t := Time.get_ticks_msec(); if t-_der.get(n, -99) < 25: return
	_der[n] = t; _i = (_i+1) % pistes.size(); var p := pistes[_i]
	p.stream = s; p.volume_db = linear_to_db(maxf(.001, v)); p.pitch_scale = maxf(.05, haut*randf_range(1-var_, 1+var_)); p.play()
## la n-ième passe d'une action joue la n-ième note d'une gamme qui monte
const GAMME := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]
func note(i: int, unedeux := false) -> void: joue("unedeux" if unedeux else "passe", .8, pow(2.0, (GAMME[mini(i, 10)]-7)/12.0), 0.0)
func musique(n: String, fondu := 1.0) -> void:
	if n == actuel: return
	actuel = n; var vieux := ma; ma = mb; mb = vieux
	var t := create_tween(); t.tween_property(vieux, "volume_db", -60.0, fondu); t.tween_callback(func(): if vieux != ma: vieux.stop())
	sync = null
	if n == "match":
		sync = AudioStreamSynchronized.new(); sync.stream_count = 3
		for i in 3: var s = _st("musique/match_%d.ogg" % (i+1)); s.loop = true; sync.set_sync_stream(i, s); sync.set_sync_stream_volume(i, -60.0 if i else 0.0)
		vol = [0.0, -60.0, -60.0]; ma.stream = sync
	elif n != "": var s = _st("musique/"+n+".ogg"); s.loop = true; ma.stream = s
	else: ma.stop(); return
	ma.volume_db = -30; ma.play(); create_tween().tween_property(ma, "volume_db", 0.0, fondu*.7)
	if n == "match": foule.stream = _st("sons/ambiance_foule.wav"); (foule.stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD; (foule.stream as AudioStreamWAV).loop_end = int(foule.stream.get_length()*44100); foule.play()
	create_tween().tween_property(foule, "volume_db", -16.0 if n == "match" else -60.0, 1.0)
## élan → couches de musique et bruit de la foule
func chaleur(elan: int) -> void:
	cible = [0.0, 0.0 if elan >= 2 else -60.0, 0.0 if elan >= 5 else -60.0]
	if actuel == "match": create_tween().tween_property(foule, "volume_db", clampf(-17.0+elan*1.6, -17, -3), .4)
func _process(d: float) -> void:
	if sync == null: return
	for i in 3:
		if absf(vol[i]-cible[i]) > .1: vol[i] = move_toward(vol[i], cible[i], d*(140 if cible[i] > vol[i] else 45)); sync.set_sync_stream_volume(i, vol[i])
