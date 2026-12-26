extends Node
## Ce qui reste d'une partie à l'autre : options, album, records, partie en cours.
const FICHIER := "user://une-deux-4.json"
const ANCIEN := "user://une-deux-3.json"    # version d'avant : on reprend tout, et chaque campagne jouée débloque des bonus
var opt := {"musique": .7, "sons": .8, "vitesse": 1.0, "plein": false, "doux": false}
var album := {"joueurs": [], "remp": [], "gardiens": [], "bonus": []}
var records := {"tir": 0, "echelon": 0, "sommet": 0, "parties": 0, "place": 128, "etape": 0, "courses": 0}
var defis := {}
var lecons: Array = []        # leçons réussies
var partie = null
var course = null              # la Course de défi en cours, à part
var deck := []                 # dernier deck composé
var deck_remp := ""
var debloques: Array = []      # bonus gagnés, en plus de ceux du début
var a_montrer: Array = []      # gagnés mais pas encore montrés
var ephemere := false         # les tests n'écrivent rien
func _ready() -> void:
	if "--test" in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless": ephemere = true; return      # essais et outils : on ne touche jamais aux sauvegardes
	for f in [FICHIER, FICHIER+".bak"]:
		if not FileAccess.file_exists(f): continue
		var d = JSON.parse_string(FileAccess.get_file_as_string(f))
		if d is Dictionary: lire(Partie._ent(d)); break
	if not FileAccess.file_exists(FICHIER) and FileAccess.file_exists(ANCIEN):
		var d = JSON.parse_string(FileAccess.get_file_as_string(ANCIEN))
		if d is Dictionary: lire(Partie._ent(d)); _reprise()
	if opt.plein: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
func lire(d: Dictionary) -> void:
	opt.merge(d.get("opt", {}), true); album.merge(d.get("album", {}), true); records.merge(d.get("records", {}), true)
	defis = d.get("defis", {}); lecons = d.get("lecons", []); partie = d.get("partie"); course = d.get("course"); deck = d.get("deck", []); deck_remp = d.get("deck_remp", ""); debloques = d.get("debloques", []); a_montrer = d.get("a_montrer", [])
## on arrive de la version 3 : les remplaçants déjà croisés restent, et les campagnes jouées comptent
func _reprise() -> void:
	for id in album.remp: if not id in Donnees.BASE and not id in debloques: debloques.append(id)
	if records.parties > 0: debloque(clampi(records.parties+4*records.sommet, 1, 10))
	sauver()
func ouverts() -> Array: return Donnees.BASE+debloques
## ouvre les n prochains bonus de la liste
func debloque(n: int) -> Array:
	var l := []
	for id in Donnees.ORDRE:
		if l.size() >= n: break
		if not id in debloques: l.append(id); debloques.append(id)
	a_montrer.append_array(l); return l
func sauver() -> void:
	if ephemere: return
	var f := FileAccess.open(FICHIER+".tmp", FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify({"opt": opt, "album": album, "records": records, "defis": defis, "lecons": lecons, "partie": partie, "course": course, "deck": deck, "deck_remp": deck_remp, "debloques": debloques, "a_montrer": a_montrer})); f.close()
	if FileAccess.file_exists(FICHIER): DirAccess.rename_absolute(FICHIER, FICHIER+".bak")
	DirAccess.rename_absolute(FICHIER+".tmp", FICHIER)
## colle une vignette ; renvoie vrai si elle est nouvelle
func colle(page: String, id) -> bool:
	if id in album[page]: return false
	album[page].append(id); return true
func total_album() -> int: return Donnees.PERSOS.size()+Donnees.REMP.size()+Donnees.GARDIENS.size()+Donnees.TALENTS.size()+Donnees.CADEAUX.size()+Donnees.OBJETS.size()
func nb_album() -> int: return album.joueurs.size()+album.remp.size()+album.gardiens.size()+album.bonus.size()
func aujourdhui(decal := 0) -> String: return Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system())+Time.get_time_zone_from_system().bias*60+decal*86400)
