extends Node
## Ce qui reste d'une partie à l'autre : options, album, records, partie en cours.
const FICHIER := "user://une-deux-5.json"
const ANCIENS := ["user://une-deux-4.json", "user://une-deux-3.json"]    # versions d'avant : on reprend tout à la première ouverture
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
	if not FileAccess.file_exists(FICHIER):
		for f in ANCIENS:
			if not FileAccess.file_exists(f): continue
			var d = JSON.parse_string(FileAccess.get_file_as_string(f))
			if d is Dictionary: importe(Partie._ent(d)); break
	if opt.plein: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
func lire(d: Dictionary) -> void:
	opt.merge(d.get("opt", {}), true); album.merge(d.get("album", {}), true); records.merge(d.get("records", {}), true)
	defis = d.get("defis", {}); lecons = d.get("lecons", []); partie = d.get("partie"); course = d.get("course"); deck = d.get("deck", []); deck_remp = d.get("deck_remp", ""); debloques = d.get("debloques", []); a_montrer = d.get("a_montrer", [])
func importe(d: Dictionary) -> void:
	lire(d); album.joueurs = album.joueurs.map(func(x): return x*100 if x <= 10 else x)      # avant, un seul visage par chiffre
	if d.has("debloques"): sauver()
	else: _reprise()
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
func tout() -> Dictionary: return {"opt": opt, "album": album, "records": records, "defis": defis, "lecons": lecons, "partie": partie, "course": course, "deck": deck, "deck_remp": deck_remp, "debloques": debloques, "a_montrer": a_montrer}
func sauver() -> void:
	if ephemere: return
	var f := FileAccess.open(FICHIER+".tmp", FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify(tout())); f.close()
	if FileAccess.file_exists(FICHIER): DirAccess.rename_absolute(FICHIER, FICHIER+".bak")
	DirAccess.rename_absolute(FICHIER+".tmp", FICHIER)
## colle une vignette ; renvoie vrai si elle est nouvelle
func colle(page: String, id) -> bool:
	if id in album[page]: return false
	album[page].append(id); return true
func total_album() -> int: return Donnees.PERSOS.size()*Donnees.VISAGES+Donnees.REMP.size()+Donnees.GARDIENS.size()+Donnees.TALENTS.size()+Donnees.CADEAUX.size()+Donnees.OBJETS.size()
func nb_album() -> int: return album.joueurs.size()+album.remp.size()+album.gardiens.size()+album.bonus.size()
func aujourdhui(decal := 0) -> String: return Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system())+Time.get_time_zone_from_system().bias*60+decal*86400)

# ---------------------------------------------------------------- passer d'un appareil à l'autre
## la progression devient un code à copier : JSON compressé, précédé d'une empreinte pour repérer un code abîmé
const MARQUE := "UNEDEUX-"
const GENRES := {"album": TYPE_DICTIONARY, "records": TYPE_DICTIONARY, "defis": TYPE_DICTIONARY, "lecons": TYPE_ARRAY, "deck": TYPE_ARRAY, "deck_remp": TYPE_STRING, "debloques": TYPE_ARRAY, "a_montrer": TYPE_ARRAY}
const AVANT := "user://une-deux-5-avant.json"
var avant = null               # la progression remplacée par le dernier transfert
func code() -> String:
	var d := tout(); d.erase("opt")                # le son et la vitesse restent propres à chaque appareil
	var c := Marshalls.raw_to_base64(JSON.stringify(d).to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP)); return MARQUE+c.sha256_text().left(8)+"-"+c+"-FIN"
## le contenu d'un code, ou un dictionnaire vide s'il est faux ou incomplet
func lit_code(t: String) -> Dictionary:
	var i := t.find(MARQUE)
	if i < 0 or t.length() > 200000: return {}
	t = t.substr(i+MARQUE.length())
	for z in [" ", "\n", "\r", "\t"]: t = t.replace(z, "")          # les messageries coupent parfois les lignes
	var fin := t.find("-FIN")
	if fin < 10: return {}
	var c := t.substr(9, fin-9)
	if RegEx.create_from_string("^[A-Za-z0-9+/]+=*$").search(c) == null or c.sha256_text().left(8) != t.left(8): return {}
	var o := Marshalls.base64_to_raw(c).decompress_dynamic(4000000, FileAccess.COMPRESSION_GZIP); var d = JSON.parse_string(o.get_string_from_utf8()) if o.size() else null
	if not d is Dictionary: return {}
	d = Partie._ent(d)
	for k in GENRES: if typeof(d.get(k)) != GENRES[k]: return {}
	for k in ["partie", "course"]: if d.get(k) != null and not d[k] is Dictionary: return {}
	for k in ["joueurs", "remp", "gardiens", "bonus"]: if not d.album.get(k) is Array: return {}
	d.erase("opt"); return d
func _remets(d: Dictionary) -> void:
	album = {"joueurs": [], "remp": [], "gardiens": [], "bonus": []}; records = {"tir": 0, "echelon": 0, "sommet": 0, "parties": 0, "place": 128, "etape": 0, "courses": 0}; lire(d.duplicate(true)); sauver()
## remplace la progression ; l'ancienne est gardée de côté
func remplace(d: Dictionary) -> void:
	avant = tout().duplicate(true)
	if not ephemere: var f := FileAccess.open(AVANT, FileAccess.WRITE); if f: f.store_string(JSON.stringify(avant)); f.close()
	_remets(d)
func peut_revenir() -> bool:
	if avant == null and not ephemere and FileAccess.file_exists(AVANT): var d = JSON.parse_string(FileAccess.get_file_as_string(AVANT)); avant = Partie._ent(d) if d is Dictionary else null
	return avant != null
func reviens() -> void: if peut_revenir(): remplace(avant)
