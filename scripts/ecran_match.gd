class_name EcranMatch extends Control
## Le match : une énigme à résoudre en un tir. On glisse une carte sur une case, on bat les adversaires ou on lance le dé.
signal fini(gagne)
signal essai_perdu
signal vu                      # la solution a été montrée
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
var jauge: Control
var fantome := 0               # valeur du tir si on joue la case regardée
var b_rate: Button
var b_encore: Button
var lecon := {}                # la leçon en cours, sinon vide
var montre := -1               # case montrée par le coach
var premier := false
var est_lucarne := false
var saute_intro := false
var points_vus := 0.0
var mult_vu := 0
var info: PanelContainer
var info_t: Label
var bulle: PanelContainer
var bulle_t: Label
var tremble := 0.0
var l_cible: Label
var bac: VBoxContainer         # les objets
var arme := ""                 # objet choisi, en attente d'une case
var coeurs: HBoxContainer
var l_pose: HBoxContainer      # cartes encore à poser, quand l'effectif est réduit
var l_banc: Label
var confirme := ""             # au doigt : premier appui = explication, deuxième = on s'en sert

func ouvre(partie: Partie, t: Table3D) -> void:
	p = partie; table = t; vit = Profil.opt.vitesse; table.vit = vit; Ui.plein(self); mouse_filter = MOUSE_FILTER_STOP
	table.lieu(p.echelon); table.garde(p.boss, p.gardien); table.range_table(); table.vide_adversaires(); p.coup_denvoi(); table.terrain(p); _construire(); Son.musique("match"); Son.chaleur(0)
	if lecon.is_empty(): await _intro()
	table.adversaires(p); Son.joue("bat", .5); await _donner(p.main.duplicate()); occupe = false; _maj()
func _ec(q: Vector3) -> Vector2: return table.ecran(q)-global_position
func _attends(s: float) -> void: await get_tree().create_timer(s/vit).timeout
func _construire() -> void:
	var g := Ui.panneau(); add_child(g); Ui.ancre(g, Vector2(1, 0), Vector2(-586 if not Ui.tactile else -638, 16), Vector2(434, 126)); var h := Ui.pile(false, 14); g.add_child(h)
	h.add_child(Ui.image(Ui.tete("r_coach") if lecon.size() else (Ui.ico("defi") if p.mode == "defi" else Ui.tete(_tete())), Vector2(84, 92), Ui.OR if p.mode == "defi" else Color.WHITE))
	var v := Ui.pile(true, 5); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v); v.add_child(Ui.label("Ton meilleur tir compte" if p.mode == "defi" else "", 23, Ui.OR, "Black")); l_cible = v.get_child(0)
	jauge = Control.new(); jauge.custom_minimum_size = Vector2(290, 40); jauge.mouse_filter = MOUSE_FILTER_IGNORE; jauge.draw.connect(_dessine_jauge); v.add_child(jauge)
	if p.boss: v.add_child(Ui.label(Donnees.GARDIENS[p.boss].txt, 15, Ui.CREME, "SemiBold"))
	var ba := Ui.bouton("?", Color("35406b"), 28, Vector2(58, 58)); add_child(ba); Ui.ancre(ba, Vector2(1, 0), Vector2(-140, 16) if not Ui.tactile else Vector2(-192, 16), Vector2(58, 62) if not Ui.tactile else Vector2(84, 84)); ba.pressed.connect(func(): aide.emit())
	var bp := Ui.bouton("", Color("35406b"), 26, Vector2(58, 58), "pause"); add_child(bp); Ui.ancre(bp, Vector2(1, 0), Vector2(-74, 16) if not Ui.tactile else Vector2(-100, 16), Vector2(58, 62) if not Ui.tactile else Vector2(84, 84)); bp.pressed.connect(func(): pause.emit())
	var e := Ui.panneau(); add_child(e); Ui.ancre(e, Vector2.ZERO, Vector2(16, 16), Vector2(270, 100)); var ev := Ui.pile(true, 6); e.add_child(ev)
	ev.add_child(Ui.label("Didacticiel" if lecon.size() else "Défi du jour" if p.mode == "defi" else ("%s  %d/%d" % [_division(), p.etape % Donnees.PAR_DIVISION+1, Donnees.PAR_DIVISION]) if p.mode == "course" else "%d. %s" % [p.echelon+1, Donnees.ECHELONS[p.echelon].nom if p.echelon < 8 else "Au-delà"], 21, Ui.CREME, "Black"))
	if lecon.size(): ev.add_child(Ui.label(lecon.nom, 19, Ui.OR, "Black"))
	elif p.mode == "defi": ev.add_child(Ui.label("3 essais", 19, Ui.GRIS.lightened(.3), "Bold"))
	elif p.mode == "course":
		coeurs = Ui.pile(false, 6); ev.add_child(coeurs); coeurs.add_child(Ui.label("%s   " % rang(p.place), 20, Ui.OR, "Black"))
		for i in Partie.VIES: coeurs.add_child(Ui.image(Ui.ico("coeur"), Vector2(24, 24), Ui.ROUGE if i < p.vies else Color(1, 1, 1, .2)))
	else:
		var m := Ui.pile(false, 8); ev.add_child(m)
		for i in 2: m.add_child(Ui.image(Ui.ico("etoile" if i == 1 else "ballon"), Vector2(28, 28), Ui.OR if i == p.manche else (Ui.VERT if i < p.manche else Color(1, 1, 1, .25))))
		m.add_child(Ui.label("Grand match" if p.manche else "Match", 18, Ui.CREME, "Bold"))
	for i in p.banc.size():
		var c := CarteUI.remp(p.banc[i]); c.scale = Vector2(.56, .56); c.pivot_offset = Vector2.ZERO; add_child(c); c.position = Vector2(302+i*94, 14); banc.append(c); Profil.colle("remp", p.banc[i])
		c.survolee.connect(func(q, oui): if oui: _info_remp(q) else: _info(""))
		if p.lim_b: c.cliquee.connect(_change_banc)
	if p.lim_b: l_banc = Ui.contour(Ui.label("", 18, Ui.OR, "Black"), 8); add_child(l_banc); l_banc.position = Vector2(306, 140); _banc()
	if p.consigne:
		var co := Ui.panneau(Color("ff9a3c"), 18, 12); add_child(co); co.position = Vector2(690, 16); co.size = Vector2(304 if not Ui.tactile else 268, 96); var ch := Ui.pile(false, 10); co.add_child(ch); ch.add_child(Ui.image(Ui.ico("liste"), Vector2(40, 40), Ui.ENCRE)); var ct := Ui.label(Donnees.CONSIGNES[p.consigne], 19, Ui.ENCRE, "Black"); ct.autowrap_mode = TextServer.AUTOWRAP_WORD; ct.custom_minimum_size = Vector2(220 if not Ui.tactile else 184, 72); ch.add_child(ct); if lecon.size(): co.position = Vector2(1014, 152)
	bac = Ui.pile(true, 8); add_child(bac); Ui.ancre(bac, Vector2(0, 1), Vector2(298, -200) if not Ui.tactile else Vector2(250, -282), Vector2(64, 184) if not Ui.tactile else Vector2(84, 266)); bac.alignment = BoxContainer.ALIGNMENT_END; _objets()
	dessin = Control.new(); dessin.mouse_filter = MOUSE_FILTER_IGNORE; add_child(dessin); Ui.plein(dessin); dessin.draw.connect(_dessine)
	cartes = Control.new(); cartes.mouse_filter = MOUSE_FILTER_IGNORE; add_child(cartes); Ui.plein(cartes)
	var s := Ui.pile(false, 8); add_child(s); Ui.ancre(s, Vector2(1, 1), Vector2(-346, -236), Vector2(330, 86)); s.alignment = BoxContainer.ALIGNMENT_END
	for k in 2:
		var q := PanelContainer.new(); var sb := Ui.boite([Ui.BLEU, Ui.ROUGE][k], 18); sb.set_content_margin_all(8); q.add_theme_stylebox_override("panel", sb); q.custom_minimum_size = Vector2(142 if k == 0 else 118, 86); s.add_child(q); var qv := Ui.pile(true, -6); qv.alignment = BoxContainer.ALIGNMENT_CENTER; q.add_child(qv)
		var l := Ui.label("0", 42, Color.WHITE, "Black", HORIZONTAL_ALIGNMENT_CENTER); qv.add_child(l); qv.add_child(Ui.label(["points", "multi"][k], 16, Color(1, 1, 1, .85), "Bold", HORIZONTAL_ALIGNMENT_CENTER))
		if k == 0: l_points = l; s.add_child(Ui.contour(Ui.label("×", 40, Ui.CREME, "Black")))
		else: l_mult = l
	b_tir = Ui.bouton("TIRER", Ui.OR, 40, Vector2(330, 112)); add_child(b_tir); Ui.ancre(b_tir, Vector2(1, 1), Vector2(-346, -138), Vector2(330, 118)); b_tir.pressed.connect(tirer)
	b_rate = Ui.bouton("Raté, recommencer", Ui.ROUGE, 26, Vector2(330, 112)); add_child(b_rate); Ui.ancre(b_rate, Vector2(1, 1), Vector2(-346, -138), Vector2(330, 118)); b_rate.pressed.connect(recommencer); b_rate.visible = false
	b_encore = Ui.bouton("Recommencer", Color("35406b"), 20 if not Ui.tactile else 17, Vector2(214, 58), "changer" if not Ui.tactile else ""); add_child(b_encore); var ht := 16 if Ui.tactile else 0; Ui.ancre(b_encore, Vector2(0, 1), Vector2(16, -78-ht), Vector2(214, 62+ht)); b_encore.pressed.connect(recommencer)
	l_actions = Ui.pile(false, 8)
	if lecon.size(): var bm := Ui.bouton("Montre-moi", Color("8a5bd0"), 20, Vector2(214, 58)); add_child(bm); Ui.ancre(bm, Vector2(0, 1), Vector2(16, -150-2*ht), Vector2(214, 62+ht)); bm.pressed.connect(montre_moi); add_child(l_actions); l_actions.visible = false
	else: var ap := Ui.panneau(Color(Ui.ENCRE, .86), 18, 12); add_child(ap); Ui.ancre(ap, Vector2(0, 1), Vector2(16, -184-ht), Vector2(214, 96)); var av := Ui.pile(true, 4); ap.add_child(av); av.add_child(Ui.label("Essais", 17, Ui.CREME, "Bold")); av.add_child(l_actions)
	if p.lim_c:
		var cp := Ui.panneau(Color("6b2a34", .95), 18, 12); add_child(cp); Ui.ancre(cp, Vector2(0, 1), Vector2(16, -290-ht if lecon.is_empty() else -262-3*ht), Vector2(214, 98)); var cv := Ui.pile(true, 4); cp.add_child(cv); cv.add_child(Ui.label("Cartes à poser", 17, Ui.CREME, "Bold")); l_pose = Ui.pile(false, 6); cv.add_child(l_pose)
	info = Ui.panneau(Color(Ui.ENCRE, .95), 16, 14); info_t = Ui.label("", 20, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); info.add_child(info_t); info.visible = false; info.mouse_filter = MOUSE_FILTER_IGNORE; info.z_index = 60; add_child(info)
	haut = Control.new(); haut.mouse_filter = MOUSE_FILTER_IGNORE; haut.z_index = 40; add_child(haut); Ui.plein(haut)
	bulle = Ui.panneau(Ui.CREME, 20, 18); bulle.z_index = 30; bulle_t = Ui.label("", 23, Ui.ENCRE, "ExtraBold", HORIZONTAL_ALIGNMENT_CENTER); bulle.add_child(bulle_t); bulle.visible = false; bulle.mouse_filter = MOUSE_FILTER_IGNORE; add_child(bulle)
	if lecon.size(): bulle_t.text = lecon.txt; bulle.visible = true; bulle_t.add_theme_font_size_override("font_size", 20); bulle_t.autowrap_mode = TextServer.AUTOWRAP_WORD; var gau := 296+94*p.banc.size(); var dro := 586 if not Ui.tactile else 638; bulle_t.custom_minimum_size.x = minf(640, size.x-dro-gau-56); bulle.reset_size(); await get_tree().process_frame; bulle.position = Vector2(gau+(size.x-dro-gau-bulle.size.x)/2, 16); Ui.saute(bulle, 1.05, .3)
	resized.connect(func(): _ranger(0)); _bouton_tir(); _actions()
## banc réduit : on touche un remplaçant pour le faire entrer ou sortir, avant la première passe
func _change_banc(c: CarteUI) -> void:
	if occupe or termine: return
	if c.data in Partie.AVANT: Son.joue("refus", .4); _info("%s agit avant le match et ne prend pas de place." % Donnees.REMP[c.data].nom, c.position+Vector2(44, 176), false); return
	if not p.change(c.data): Son.joue("refus", .4); _info("Trop tard pour changer. Recommence l'essai !", c.position+Vector2(44, 176), false); return
	Son.joue("retourne", .7); Ui.saute(c, 1.12, .25); montre = -1; confirme = ""; _banc(); _maj(); _regarde(); _info_remp(c); essai_perdu.emit()
func _info_remp(c: CarteUI) -> void: _info(Donnees.REMP[c.data].nom+"\n"+Donnees.REMP[c.data].txt+("" if p.lim_b == 0 or c.data in Partie.AVANT else ("\nJoue ce match" if c.data in p.actifs else "\nReste sur le banc")), c.position+Vector2(44, 138 if p.lim_b == 0 else 176), false)
func _banc() -> void:
	if p.lim_b == 0: return
	for i in banc.size():
		var id: String = p.banc[i]; var o: bool = p.a(id); banc[i].choisie = o and not id in Partie.AVANT; banc[i].modulate = Color.WHITE if o else Color(.5, .5, .6, .8); banc[i].position.y = 14 if o else 26
	l_banc.text = "%d sur %d jouent. %s pour changer" % [p.actifs.size(), p.au_choix().size(), "Touche" if Ui.tactile else "Clique"] if p.chaine.is_empty() else "%d remplaçants jouent" % p.actifs.size()
func _pose_reste() -> void:
	if p.lim_c == 0: return
	for c in l_pose.get_children(): c.queue_free()
	for i in p.lim_c: var q := Panel.new(); q.custom_minimum_size = Vector2(27, 38); q.mouse_filter = MOUSE_FILTER_IGNORE; q.add_theme_stylebox_override("panel", Ui.boite(Ui.OR if i >= p.s.nb else Color(1, 1, 1, .16), 6)); l_pose.add_child(q)
func _division() -> String: return Donnees.DIVISIONS[p.division()].nom if p.etape < 30 else "Légende"
static func rang(n: int) -> String: return "1er" if n == 1 else "%de" % n
# ---------------------------------------------------------------- objets
func _objets() -> void:
	for c in bac.get_children(): c.queue_free()
	for id in p.objets:
		var o: Dictionary = Donnees.OBJETS[id]; var b := Ui.bouton("", Ui.OR if arme == id else Color("a86f38"), 24, Vector2(60, 56) if not Ui.tactile else Vector2(84, 82), o.ico); b.add_theme_constant_override("icon_max_width", 28 if not Ui.tactile else 40); bac.add_child(b); b.pressed.connect(func(): _objet(id))
		b.mouse_entered.connect(func(): _info(o.nom+"\n"+o.txt+("" if id == "oeil" or p.chaine.is_empty() else "\nAvant la première passe seulement"), b.global_position-global_position+Vector2(190, 60))); b.mouse_exited.connect(func(): if arme == "": _info(""))
func _objet(id: String) -> void:
	if occupe or termine: return
	if arme == id: _lache_objet(); return
	if p.chaine.size() and id != "oeil": Son.joue("refus", .4); return
	if Donnees.OBJETS[id].vise: arme = id; sel = null; verdicts = {}; _objets(); _ranger(.12); _regarde(); return
	if Ui.tactile and confirme != id: confirme = id; Son.joue("clic", .5); _info("%s\n%s\nTouche encore pour t'en servir" % [Donnees.OBJETS[id].nom, Donnees.OBJETS[id].txt], Vector2(size.x/2, size.y-260)); return
	confirme = ""
	if id == "oeil":
		_bon_banc()
		if not _souffle(p.cherche(200, 1.0, p.s, p.main)): Son.joue("refus", .4); return
	p.utilise(id); Son.joue("magie", .8); Ui.flotte(haut, Vector2(size.x/2, size.y*.36), {"sifflet": "+1 ESSAI", "gants": "OBJECTIF : %s" % Ui.nombre(p.cible)}.get(id, "Coup d'œil !"), Ui.OR, 54); _objets(); _maj(); _regarde(); essai_perdu.emit()
func _lache_objet() -> void: arme = ""; _info(""); _objets(); _regarde()
func _vise(k: int) -> void:
	var id := arme
	if not k in p.vise(id): Son.joue("refus", .3); _lache_objet(); return
	arme = ""; _info("")
	if id == "croche": table.bat(k); Son.joue("tacle", .8)
	else: Son.joue("magie", .8); table.poussiere(Table3D.centre(k)+Vector3(0, .3, 0), Ui.OR, 24)
	p.utilise(id, k); table.terrain(p); if id == "croche": table.maj_adversaires(p)
	_objets(); _maj(); _regarde(); essai_perdu.emit()
## avec un banc réduit, l'aide commence par faire entrer les bons remplaçants
func _bon_banc() -> void: if p.lim_b and p.chaine.is_empty() and p.actifs_sol.size(): p.actifs = p.actifs_sol.duplicate(); p.remise(); _banc()
## montre la prochaine passe d'une solution trouvée ; faux si c'est perdu d'avance
func _souffle(f: Dictionary) -> bool:
	if f.v < p.cible or f.s.is_empty(): _info("D'ici, ce n'est plus possible. Recommence !", Vector2(size.x/2, size.y-260)); Ui.saute(b_encore, 1.15, .4); return false
	montre = f.s[0][1]
	for c in main: if is_same(c.data, f.s[0][0]): sel = c
	_ranger(.12); return true
func _tete() -> String: return "b_"+p.boss if p.boss else "g_%d" % (hash(p.gardien) % 4)
func _info(t: String, pos := Vector2.ZERO, dessus := true) -> void:
	info.visible = t != ""
	if t == "": return
	info_t.text = t; info.reset_size(); var s := info.get_combined_minimum_size(); info.position = Vector2(clampf(pos.x-s.x/2, 10, size.x-s.x-10), pos.y-(s.y if dessus else 0.0))

# ---------------------------------------------------------------- main
func _ranger(d := .22) -> void:
	var n := main.size(); var pas := minf(166.0*n, size.x-2*400)/maxf(1, n)
	for i in n:
		var c := main[i]
		if c.glisse: continue
		var k := i-(n-1)/2.0; c.move_to_front(); var y := size.y-CarteUI.T.y-14+absf(k)*absf(k)*3.0-(34 if c == sel else 0); var q := Vector2(size.x/2+k*pas-78, y)
		if d <= 0: c.position = q; c.repos = q
		else: c.va(q, 0.0 if c == sel else k*.028, d/vit)
func _donner(l: Array) -> void:
	for q in l:
		var c := CarteUI.joueur(q); c.glissable = true; cartes.add_child(c); c.position = Vector2(-180, size.y-300); c.rotation = -.6; main.append(c); Profil.colle("joueurs", Donnees.vignette(q.v, q.get("n", 0)))
		c.cliquee.connect(func(x): montre = -1; _clic(x)); c.survolee.connect(_survol); c.lachee.connect(_lache); c.tenue.connect(func(_c): _pointe()); c.prise.connect(func(x): montre = -1; sel = x; attente = []; _ranger(.12); _regarde())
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
	if arme: _lache_objet()
	sel = null if sel == c else c; attente = []; Son.joue("clic", .6); _ranger(.12); _regarde()
func _lache(c: CarteUI) -> void:
	var k := table.case_sous(get_global_mouse_position()-Ui.doigt()); c.scale = Vector2.ONE
	if k >= 0 and k in p.cases(c.data): jouer(c, k)
	else:
		if k >= 0: Son.joue("refus", .4)
		sel = null; _ranger(.18); _regarde()
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion: _pointe()
	elif e is InputEventMouseButton and e.pressed:
		saute_intro = true
		if Ui.tactile and sel == null: confirme = ""; survol = null; _pointe()
		if e.button_index == MOUSE_BUTTON_RIGHT:
			if arme: _lache_objet()
			sel = null; _ranger(.12); _regarde(); return
		if e.button_index != MOUSE_BUTTON_LEFT: return
		var k := table.case_sous(get_global_mouse_position())
		if arme: _vise(k); return
		if sel and k >= 0 and (occupe or k in p.cases(sel.data)): jouer(sel, k)
		elif sel: Son.joue("refus", .3); sel = null; _ranger(.12); _regarde()
		elif k >= 0 and not occupe: for c in main: Ui.saute(c, 1.07, .25)
func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or gele or not is_visible_in_tree(): return
	var k: int = e.physical_keycode
	if k in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE]: get_viewport().set_input_as_handled()
	if k >= KEY_1 and k <= KEY_9 and k-KEY_1 < main.size(): _clic(main[k-KEY_1])
	elif k == KEY_SPACE or k == KEY_ENTER: (tirer if p.peut_tirer() else (recommencer if p.bloque() else _rien)).call()
	elif k == KEY_R: recommencer()
	elif k == KEY_ESCAPE:
		if arme: _lache_objet()
		elif sel: sel = null; _ranger(.12); _regarde()
		else: pause.emit()

func _rien() -> void: pass

# ---------------------------------------------------------------- aperçu sur le terrain
## prépare ce qui se passerait sur chaque case pour la carte tenue, choisie ou survolée
func _regarde() -> void:
	verdicts = {}; var c := sel if sel else (survol if arme == "" else null)
	if c and c in main and not termine and p.actions > 0: for k in p.cases(c.data): if montre < 0 or k == montre: verdicts[k] = p.apercu(c.data, k)
	_pointe()
func _pointe() -> void:
	var k := table.case_sous(get_global_mouse_position()-(Ui.doigt() if sel.glisse else Vector2.ZERO)) if sel else -1; cible = k if verdicts.has(k) else -1
	fantome = 0
	if cible >= 0:
		var x: Partie.Coup = verdicts[cible]; var t := "UNE-DEUX ! +1 multi" if x.ud else ("SUITE !  "+("Le saboteur annule le multi" if p.s.sab else "+1 multi") if x.suite else ("Le une-deux de %d est déjà fait" % x.v if x.use else ""))
		if x.bat.size() and (not x.ud or x.fort > 0): t += ("\n" if t else "")+("Tu bats %s !" % ("les %d" % x.bat.size() if x.bat.size() > 1 else "le %d" % x.fort) if x.rouge == 0 else "%d contre %d : %d face%s rouge%s sur 6" % [x.v+(3 if sel.data.t == "costaud" else 0), x.fort, x.rouge, "s" if x.rouge > 1 else "", "s" if x.rouge > 1 else ""])
		fantome = x.valeur if x.cadre else 0; _info((t+"\n" if t else "")+("Tir à %s" % Ui.nombre(x.valeur) if x.cadre else ("Trop loin pour tirer" if p.consigne == "" else Donnees.CONSIGNES[p.consigne])), _ec(Table3D.centre(cible)+Vector3(0, 0, -1.0))-Vector2(0, 34))
	elif not survol or survol in main: _details()
	_couleurs(); dessin.queue_redraw(); jauge.queue_redraw()
## sans carte en main, la case survolée s'explique : adversaire spécial, étoile, tunnel…
func _details() -> void:
	var k := table.case_sous(get_global_mouse_position()); var t := ""
	if arme: t = Donnees.OBJETS[arme].nom+" : "+("choisis un adversaire" if Donnees.OBJETS[arme].vise == "adv" else "choisis une case libre")
	elif k >= 0 and not occupe:
		if p.s.adv[k] > 0:
			if p.s.typ[k]: t = Donnees.TYPES[p.s.typ[k]].nom+"\n"+Donnees.TYPES[p.s.typ[k]].txt
			elif p.s.chef == k: t = "Le chef\nTant qu'il est là, les autres ont +2."
			elif p.s.pat[k] != 0: t = "La patrouille\nElle bouge d'une case après chaque passe."
		elif p.sol[k]: t = Donnees.CASES[p.sol[k]]
	if t == "": _info("")
	else: _info(t, _ec(Table3D.centre(k if k >= 0 else 7)+Vector3(0, 0, -1.0))-Vector2(0, 60))
func _couleurs() -> void:
	var ok := p.vise(arme) if arme else []
	for k in Partie.N:
		var c := Color(1, 1, 1, .1 if p.sol[k] == 0 else 0.0); var h := 0.0; var fort := 0
		if k in ok: c = Color(Ui.OR, .6)
		elif p.s.adv[k] > 0 or (p.s.pris >> k) & 1 or p.gele(k): c = Color(1, 1, 1, .0)
		elif verdicts.has(k):
			var x: Partie.Coup = verdicts[k]; c = Color(Ui.OR, .62) if x.ud else (Color(Color("46e08c"), .55) if x.rouge == 0 else Color(Color("ff7a3d").lerp(Color("e0241f"), (x.rouge-1)/4.0), .62)); h = .05 if k == cible else 0.0
			if k == cible: c.a = .95
		else:
			for q in Partie.touche(k): fort = maxi(fort, p.chiffre(q))
			if fort > 0: c = Color(.93, .2, .16, .68 if p.sol[k] == 0 else .45)
		table.peint(k, c, h); table.menace(k, fort)
	var z := Partie.zone(cible) if cible >= 0 else (Partie.zone(p.s.k) if p.s.k >= 0 else 0)
	for i in 5: table.zones[i].scale = Vector3.ONE*(1.35 if i+1 == z else 1.0)
func _dessine() -> void:
	var noir := Ui.police("Black")
	for k in verdicts:
		var x: Partie.Coup = verdicts[k]; var c := _ec(Table3D.centre(k)); var g := 1.18 if k == cible else 1.0; var t := "+%d" % x.gain; var bas: bool = x.rouge > 0 or x.ud or x.suite or x.use; var larg := 118.0*g; var haut_ := (62.0 if bas else 46.0)*g; var r := Rect2(c-Vector2(larg, haut_)/2, Vector2(larg, haut_)); var clair: bool = x.ud
		if k == montre: var o := 6+5*sin(Time.get_ticks_msec()*.008); dessin.draw_style_box(Ui.boite(Color(0, 0, 0, 0), 22, 6, Ui.OR), r.grow(o))
		dessin.draw_style_box(Ui.boite(Ui.OR if x.ud else (Color("1f9d5b") if x.rouge == 0 else Ui.ENCRE), 16, 3, Ui.CREME if k == cible else Color(1, 1, 1, .5)), r)
		var ty := c.y+10*g if not bas else c.y-1*g; dessin.draw_string(noir, Vector2(r.position.x, ty), t, HORIZONTAL_ALIGNMENT_CENTER, larg, int(28*g), Ui.ENCRE if clair else Color.WHITE)
		if x.rouge:
			for i in 6: dessin.draw_style_box(Ui.boite(Color("ff4a3a") if i < x.rouge else Color("46e08c"), 4), Rect2(c.x+(i-3)*17*g+1.5*g, c.y+8*g, 14*g, 14*g))
			if x.suite: dessin.draw_string(noir, Vector2(r.position.x, r.position.y-4), "SUITE", HORIZONTAL_ALIGNMENT_CENTER, larg, int(15*g), Ui.OR)
		elif bas: dessin.draw_string(noir, Vector2(r.position.x, c.y+20*g), "UNE-DEUX" if x.ud else ("SUITE" if x.suite else "DÉJÀ FAIT"), HORIZONTAL_ALIGNMENT_CENTER, larg, int(15*g), Ui.ENCRE if clair else (Ui.OR if x.suite else Color(1, 1, 1, .75)))
	if p.a("voyante") and p.chaine.is_empty() and p.solution.size() and not termine and not occupe: var c := _ec(Table3D.centre(p.solution[0][1])); dessin.draw_texture_rect(Ui.ico("oeil"), Rect2(c-Vector2(30, 74), Vector2(60, 60)), false, Color("d9b8ff"))
func _process(_d: float) -> void: if montre >= 0: dessin.queue_redraw()
## la jauge du tir : l'objectif, la lucarne, et où on en est
func _dessine_jauge() -> void:
	var r := Rect2(Vector2(0, 6), Vector2(jauge.size.x, 28)); jauge.draw_style_box(Ui.boite(Color("0c0e22"), 14), r); var v: int = p.valeur() if p.cadre() else 0; var top := maxf(1, (p.lucarne if p.mode != "lecon" else p.cible)*1.12); var noir := Ui.police("Black")
	for q in [[fantome, Color(1, 1, 1, .35)], [v, Ui.VERT if p.mode == "defi" or v >= p.cible else Ui.ROUGE]]: if q[0] > 0: jauge.draw_style_box(Ui.boite(q[1], 14), Rect2(r.position, Vector2(clampf(r.size.x*q[0]/top, 28, r.size.x), 28)))
	if p.mode != "defi": var x := r.size.x*p.cible/top; jauge.draw_rect(Rect2(x-2, 1, 5, 38), Ui.CREME)
	if p.mode != "lecon": var x := r.size.x*p.lucarne/top; jauge.draw_texture_rect(Ui.ico("etoile"), Rect2(x-17, 3, 34, 34), false, Ui.OR if v >= p.lucarne or fantome >= p.lucarne else Color("8d92b3"))
	jauge.draw_string_outline(noir, Vector2(12, 28), Ui.nombre(v), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, 6, Ui.ENCRE); jauge.draw_string(noir, Vector2(12, 28), Ui.nombre(v), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color.WHITE)

# ---------------------------------------------------------------- coups
func jouer(c: CarteUI, k: int) -> void:
	if occupe: attente = [c, k]; return                       # le coup suivant est retenu, rien n'est perdu
	var i := _indice(c)
	if i < 0 or not c in main or not k in p.cases(c.data): sel = null; _ranger(); _regarde(); return
	occupe = true; sel = null; survol = null; main.erase(c); c.actif = false; c._coupe(); c.modulate.a = 1.0; var x := p.examine(c.data, k); montre = -1; fantome = 0; verdicts = {}; cible = -1; _info(""); dessin.queue_redraw(); _ranger()
	await _derouler(p.pose(i, k), c, x); _suite()
func tirer() -> void:
	if occupe or not p.peut_tirer(): return
	occupe = true; sel = null; _info(""); _ranger(); verdicts = {}; dessin.queue_redraw(); await _derouler(p.tirer(), null, null); _suite()
func recommencer() -> void:
	if occupe or p.chaine.is_empty(): return
	occupe = true; montre = -1; sel = null; _info(""); verdicts = {}; dessin.queue_redraw(); Son.joue("vent", .6); await _derouler(p.recommence(), null, null); _suite()
## le coach montre le prochain bon coup, ou dit qu'il faut repartir
func montre_moi() -> void:
	if occupe: return
	_bon_banc(); var f := p.cherche(200, lecon.get("p", 1.0), p.s, p.main)
	if p.assez(): Ui.saute(b_tir, 1.15, .4); return
	if _souffle(f): _regarde()
## après une défaite : le terrain se rejoue avec la bonne réponse
func montre_solution() -> void:
	occupe = true; p.actions = 1; p.remise(); _bon_banc(); table.range_table(); table.adversaires(p); await _redonne(); await _attends(.4)
	for q in p.solution:
		for c in main.duplicate():
			if not is_same(c.data, q[0]): continue
			main.erase(c); c.actif = false; var x := p.examine(q[0], q[1]); await _derouler(p.pose(p.main.find(q[0]), q[1]), c, x); await _attends(.35); break
	var v := p.valeur(); Ui.flotte(haut, Vector2(size.x/2, size.y*.3), "%s points !" % Ui.nombre(v), Ui.OR, 64); Son.joue("frappe", 1.0); await table.tir(true, .6); Son.joue("but", .6); await _attends(1.4); vu.emit()
func _redonne() -> void:
	for c in main.duplicate():      # le double d'une carte « Double jeu » ne survit pas à l'essai
		if p.main.any(func(q): return is_same(c.data, q)): continue
		main.erase(c); c.queue_free()
		if sel == c: sel = null
		if survol == c: survol = null
	var manque := p.main.filter(func(q): return not main.any(func(c): return is_same(c.data, q))); await _donner(manque)
func _suite() -> void:
	if termine or not is_inside_tree(): return
	occupe = false; _maj(); _regarde(); var a := attente; attente = []
	if a.size() and a[0] in main and a[1] in p.cases(a[0].data): jouer(a[0], a[1])
func _derouler(ev: Array, carte: CarteUI, x: Partie.Coup) -> void:
	for e in ev:
		match e.t:
			"pose":
				var pos := Table3D.centre(e.k); var but := _ec(pos)-CarteUI.T/2; carte.scale = carte.scale.min(Vector2(.7, .7)); var t := carte.create_tween().set_parallel(); t.tween_property(carte, "position", but, .11/vit); t.tween_property(carte, "scale", Vector2(.46, .4), .11/vit); t.tween_property(carte, "rotation", 0.0, .11/vit); await t.finished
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
			"passe":
				await _reussie(e)
				if e.mvt.size(): Son.joue("vent", .3)
				await table.bouge(e.mvt); table.maj_adversaires(p); _couleurs()
			"revient": Ui.flotte(haut, Vector2(size.x/2, size.y*.56), "Double jeu !", Ui.OR, 40); await _donner([e.c])
			"perdu":
				Son.joue("tacle", 1.0); Son.chaleur(0); _flash(); tremble = 1.0; await table.tacle(e.adv); Son.joue("oh", .9); Ui.flotte(haut, Vector2(size.x/2, size.y*.36), "BALLON PERDU !", Color("ff8a7d"), 64)
				_compteurs(0, 0); _actions(); await _attends(.7); table.range_table()
			"abandon": _compteurs(0, 0); _actions(); table.range_table(); await _attends(.15)
			"tir": await _tir(e, ev)
			"action": essai_perdu.emit(); table.replace_gardien(); table.adversaires(p); Son.joue("bat", .4); await _redonne()
			"gagne": termine = true; premier = e.premier; est_lucarne = e.lucarne; await _attends(.1); fini.emit(true)
			"fini": termine = true; await _attends(.4); Son.joue("sifflet_fin", .8); await _attends(.9); fini.emit(false)
func _reussie(e: Dictionary) -> void:
	var x: Partie.Coup = e.x; var pos: Vector3 = table.poses[-1].pos; var ec := _ec(pos+Vector3(0, 1.4, 0)); Son.note(p.chaine.size()*2+x.mult-2, x.ud or x.suite)
	if x.ud or x.suite: Ui.flotte(haut, ec+Vector2(0, -52), "UNE-DEUX !" if x.ud else "SUITE !", Ui.OR if x.ud else Color("8ff0bd"), 52); table.poussiere(pos+Vector3(0, .5, 0), Ui.OR, 20)
	if x.fois > 1: Ui.flotte(haut, ec+Vector2(70, 30), "×%d" % x.fois, Ui.OR, 44); Son.joue("magie", .5)
	Ui.flotte(haut, ec, "+%d" % x.gain, Color("9fc4ff"), 32+mini(20, x.gain)); var n := 0
	for q in x.bat: table.bat(q); Son.joue("bat", .9, 1.0+.12*n); n += 1
	for q in x.src: var b := banc[p.banc.find(q[0])]; Ui.saute(b, 1.22, .28); Ui.flotte(haut, b.position+Vector2(44, 146), "+%d" % q[1] if q[1] else "+%d multi" % q[2], Color("9fc4ff") if q[1] else Color("ff9d8f"), 28)
	if x.bat.size() > 1: Ui.flotte(haut, ec+Vector2(0, -96), "DOUBLÉ !" if x.bat.size() == 2 else "TRIPLÉ !", Color("d9b8ff"), 44)
	_compteurs(e.points, e.mult); await _attends(.12)
func _flash() -> void:
	var f := ColorRect.new(); f.color = Color(.85, .1, .08, .32); f.mouse_filter = MOUSE_FILTER_IGNORE; haut.add_child(f); Ui.fond(f); var t := f.create_tween(); t.tween_property(f, "modulate:a", 0.0, .35); t.tween_callback(f.queue_free)
func _tir(e: Dictionary, ev: Array) -> void:
	for id in ["boulanger", "legende", "buteuse", "radin", "banquier", "tireur", "volant"]: var i := p.banc.find(id); if i >= 0 and p.a(id): Ui.saute(banc[i], 1.22, .3)
	var gagne := true; var f := clampf(e.valeur/maxf(1.0, p.lucarne), .25, 1)
	var g := Ui.contour(Ui.label("0", 110, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER), 22); haut.add_child(g); g.size = Vector2(900, 140); g.position = Vector2(size.x/2-450, size.y*.3); g.pivot_offset = g.size/2; var t := create_tween()
	t.tween_method(func(k: float): g.text = Ui.nombre(int(e.valeur*k)); g.scale = Vector2.ONE*(.7+.5*k); Son.joue("compte", .35, .8+.9*k), 0.0, 1.0, (.32+.35*f)/vit).set_ease(Tween.EASE_IN_OUT); await t.finished
	Son.joue("frappe", 1.0, .95); await table.tir(gagne, f); Ui.saute(jauge, 1.08, .3)
	if gagne: Son.joue("but", 1.0); _annonce("LUCARNE !" if e.lucarne and p.mode != "lecon" else "BUT !"); table.celebre(); confettis(); Son.chaleur(10); await _attends(1.4 if p.mode != "defi" else .8)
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
	var v := Ui.pile(true, 6); v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v); v.add_child(Ui.label("DÉFI DU JOUR" if p.mode == "defi" else ("FINALE DE DIVISION" if p.mode == "course" and p.manche else ("GRAND MATCH" if p.manche else "MATCH")), 26, Ui.OR, "Black")); v.add_child(Ui.label("3 essais" if p.mode == "defi" else (Donnees.GARDIENS[p.boss].nom if p.boss else p.gardien), 58, Ui.CREME, "Black"))
	v.add_child(Ui.label("Fais le plus gros tir possible" if p.mode == "defi" else "Fais un tir à %s. Tu as %d essai%s." % [Ui.nombre(p.cible), p.actions, "s" if p.actions > 1 else ""], 27, Ui.CREME, "Bold"))
	if p.boss: v.add_child(Ui.label(Donnees.GARDIENS[p.boss].txt, 24, Ui.OR, "ExtraBold"))
	if p.lim_c: v.add_child(Ui.label("Effectif réduit : tu ne poses que %d cartes" % p.lim_c, 24, Color("ff9d8f"), "ExtraBold"))
	if p.lim_b: v.add_child(Ui.label("Banc réduit : choisis les %d remplaçants qui jouent" % p.lim_b, 24, Color("ff9d8f"), "ExtraBold"))
	if p.consigne: v.add_child(Ui.label("Consigne : "+Donnees.CONSIGNES[p.consigne], 24, Color("ffb066"), "ExtraBold"))
	var neuf: Array = Donnees.NOUVEAUTES.get(p.echelon, []) if p.manche == 0 and p.mode == "ascension" else []
	if neuf.size(): var hn := Ui.pile(false, 14); v.add_child(hn); hn.add_child(Ui.image(Ui.ico(neuf[0]), Vector2(56, 56), Ui.OR)); var vn := Ui.pile(true, 0); hn.add_child(vn); vn.add_child(Ui.label("Nouveau : "+neuf[1], 27, Ui.OR, "Black")); vn.add_child(Ui.label(neuf[2], 21, Ui.CREME, "Bold"))
	b.reset_size(); var s := b.get_combined_minimum_size(); b.position = Vector2(size.x/2-s.x/2, size.y*.36-s.y/2); b.pivot_offset = s/2; b.scale = Vector2(.3, .3); Son.joue("sifflet", .5); Son.joue("oh", .3, 1.25)
	var t := b.create_tween(); t.tween_property(b, "scale", Vector2.ONE, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); await t.finished; var fin := Time.get_ticks_msec()+int((4200 if neuf.size() else (2200 if p.boss or p.consigne or p.lim_c or p.lim_b else 1200))/vit/Engine.time_scale)
	while Time.get_ticks_msec() < fin and not saute_intro: await get_tree().process_frame
	t = b.create_tween(); t.tween_property(b, "scale", Vector2(1.1, 0), .16); await t.finished; b.queue_free()

# ---------------------------------------------------------------- affichage
func _compteurs(pts: int, m: int) -> void:
	if pts != int(points_vus): Ui.saute(l_points.get_parent().get_parent(), 1.1, .2)
	if m != mult_vu: Ui.saute(l_mult.get_parent().get_parent(), 1.18, .24)
	create_tween().tween_method(func(v: float): points_vus = v; l_points.text = Ui.nombre(int(round(v))), points_vus, float(pts), .16/vit); mult_vu = m; l_mult.text = str(m); Son.chaleur(int(m*1.4)); _bouton_tir()
func _bouton_tir() -> void:
	var v := p.valeur(); var vide := p.chaine.is_empty(); var ok := p.peut_tirer(); var rate := p.bloque() and not ok and not termine and not occupe; b_rate.visible = rate; b_tir.visible = not rate; b_tir.disabled = not ok; b_encore.disabled = vide; jauge.queue_redraw(); if p.mode != "defi": l_cible.text = "Il faut %s en un tir" % Ui.nombre(p.cible)
	b_tir.text = "TIRER" if vide else (("Trop loin" if p.consigne == "" else "Consigne !") if not p.cadre() else ("TIRER  %s" % Ui.nombre(v) if p.mode == "defi" else ("Encore %s" % Ui.nombre(p.cible-v) if not ok else ("LUCARNE !  %s" if v >= p.lucarne and p.mode != "lecon" else "BUT !  %s") % Ui.nombre(v)))); b_tir.add_theme_font_size_override("font_size", 40 if b_tir.text.length() < 12 else 31); var bat := ok and (p.mode != "defi" or p.bloque())
	if bat and not b_tir.has_meta("bat"):
		b_tir.pivot_offset = b_tir.size/2; var w := b_tir.create_tween().set_loops(); w.tween_property(b_tir, "scale", Vector2(1.05, 1.05), .28); w.tween_property(b_tir, "scale", Vector2.ONE, .28); b_tir.set_meta("bat", w)
	elif not bat and b_tir.has_meta("bat"): b_tir.get_meta("bat").kill(); b_tir.remove_meta("bat"); b_tir.scale = Vector2.ONE
func _actions() -> void:
	for c in l_actions.get_children(): c.queue_free()
	var ta := 44 if p.essais_max < 5 else 32
	for i in p.essais_max: l_actions.add_child(Ui.image(Ui.ico("ballon"), Vector2(ta, ta), Color.WHITE if i < p.actions else Color(1, 1, 1, .16)))
func _maj() -> void: _bouton_tir(); _actions(); _couleurs(); _pose_reste(); _banc()
