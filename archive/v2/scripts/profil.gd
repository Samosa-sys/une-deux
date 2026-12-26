extends Node
## Ce qui reste d'une partie à l'autre : options, album, records, partie en cours.
const FICHIER := "user://une-deux-2.json"
const ANCIEN := "user://une-deux.json"      # première version du jeu : on n'en reprend que les réglages
var opt := {"musique": .7, "sons": .8, "vitesse": 1.0, "plein": false, "doux": false}
var album := {"joueurs": [], "remp": [], "gardiens": []}
var records := {"tir": 0, "echelon": 0, "sommet": 0, "parties": 0}
var defis := {}
var tuto := 0                 # étape des leçons ; 99 = fini
var partie = null
var ephemere := false         # les tests n'écrivent rien
func _ready() -> void:
	if "--test" in OS.get_cmdline_user_args(): ephemere = true; return
	for f in [FICHIER, FICHIER+".bak"]:
		if not FileAccess.file_exists(f): continue
		var d = JSON.parse_string(FileAccess.get_file_as_string(f))
		if d is Dictionary: lire(Partie._ent(d)); break
	if not FileAccess.file_exists(FICHIER) and FileAccess.file_exists(ANCIEN):
		var d = JSON.parse_string(FileAccess.get_file_as_string(ANCIEN))
		if d is Dictionary: opt.merge(d.get("opt", {}), true)
	if opt.plein: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
func lire(d: Dictionary) -> void:
	opt.merge(d.get("opt", {}), true); album.merge(d.get("album", {}), true); records.merge(d.get("records", {}), true)
	defis = d.get("defis", {}); tuto = d.get("tuto", 0); partie = d.get("partie")
func sauver() -> void:
	if ephemere: return
	var f := FileAccess.open(FICHIER+".tmp", FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify({"opt": opt, "album": album, "records": records, "defis": defis, "tuto": tuto, "partie": partie})); f.close()
	if FileAccess.file_exists(FICHIER): DirAccess.rename_absolute(FICHIER, FICHIER+".bak")
	DirAccess.rename_absolute(FICHIER+".tmp", FICHIER)
## colle une vignette ; renvoie vrai si elle est nouvelle
func colle(page: String, id) -> bool:
	if id in album[page]: return false
	album[page].append(id); return true
func total_album() -> int: return Donnees.PERSOS.size()+Donnees.REMP.size()+Donnees.GARDIENS.size()
func nb_album() -> int: return album.joueurs.size()+album.remp.size()+album.gardiens.size()
func aujourdhui(decal := 0) -> String: return Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system())+Time.get_time_zone_from_system().bias*60+decal*86400)
