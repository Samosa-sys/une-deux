class_name EcranMercato extends Control
## Entre deux matchs : acheter des remplaçants, ouvrir des pochettes, préparer la suite.
signal suivant
signal pause
var p: Partie
var l_pieces: Label
var offres: HBoxContainer
var banc: HBoxContainer
var detail: PanelContainer
var b_relance: Button
var voile: Control
func ouvre(partie: Partie) -> void:
	p = partie; Ui.plein(self); Son.musique("mercato"); var f := ColorRect.new(); f.color = Color("1f4d56"); add_child(f); Ui.plein(f); f.draw.connect(func(): for i in 14: for j in 9: f.draw_circle(Vector2(i*150+(j % 2)*75, j*125), 5, Color(1, 1, 1, .06)))
	var t := Ui.label("MERCATO", 54, Ui.CREME, "Black"); add_child(t); Ui.ancre(t, Vector2.ZERO, Vector2(36, 18), Vector2(500, 70))
	var pc := Ui.panneau(Color(Ui.ENCRE, .9), 24, 12); add_child(pc); Ui.ancre(pc, Vector2.ZERO, Vector2(400, 22), Vector2(150, 62)); var ph := Ui.pile(false, 10); ph.alignment = BoxContainer.ALIGNMENT_CENTER; pc.add_child(ph); ph.add_child(Ui.image(Ui.ico("piece"), Vector2(36, 36), Ui.OR)); l_pieces = Ui.label("", 34, Ui.OR, "Black"); ph.add_child(l_pieces)
	offres = Ui.pile(false, 18); add_child(offres); Ui.ancre(offres, Vector2.ZERO, Vector2(36, 104), Vector2(1050, 400))
	b_relance = Ui.bouton("", Color("4fb6a8"), 22, Vector2(230, 58), "changer"); add_child(b_relance); Ui.ancre(b_relance, Vector2.ZERO, Vector2(570, 22), Vector2(260, 62)); b_relance.pressed.connect(_relance)
	# prochain match
	var m := Ui.panneau(Color(Ui.ENCRE, .92), 26, 22); add_child(m); Ui.ancre(m, Vector2(1, 0), Vector2(-440, 22), Vector2(410, 640)); var v := Ui.pile(true, 8); v.alignment = BoxContainer.ALIGNMENT_CENTER; m.add_child(v)
	v.add_child(Ui.label("Prochain match" if p.manche < 2 else "GRAND MATCH", 26, Ui.OR, "Black", HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(Ui.label("Échelon %d, %s" % [p.echelon+1, Donnees.ECHELONS[p.echelon].nom if p.echelon < 8 else "au-delà"], 19, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	var im := Ui.image(Ui.tete("b_"+p.boss if p.boss else "g_%d" % (hash(p.gardien) % 4)), Vector2(250, 280)); im.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(im); v.add_child(Ui.label(Donnees.GARDIENS[p.boss].nom if p.boss else p.gardien, 40, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(Ui.label("%s points à faire" % Ui.nombre(p.pv_max), 26, Color("ff9d8f"), "ExtraBold", HORIZONTAL_ALIGNMENT_CENTER))
	var r := Ui.label(Donnees.GARDIENS[p.boss].txt if p.boss else "", 21, Ui.OR, "ExtraBold", HORIZONTAL_ALIGNMENT_CENTER); r.autowrap_mode = TextServer.AUTOWRAP_WORD; r.custom_minimum_size = Vector2(350, 56); v.add_child(r)
	var bs := Ui.bouton("JOUER", Ui.OR, 40, Vector2(410, 100)); add_child(bs); Ui.ancre(bs, Vector2(1, 1), Vector2(-440, -124), Vector2(410, 100)); bs.pressed.connect(func(): suivant.emit())
	var be := Ui.bouton("Voir l'équipe", Color("35406b"), 22, Vector2(230, 62), "maillot"); add_child(be); Ui.ancre(be, Vector2(1, 1), Vector2(-440, -200), Vector2(330, 62)); be.pressed.connect(func(): _equipe("Ton équipe", 0, Callable()))
	var bp := Ui.bouton("", Color("35406b"), 26, Vector2(66, 62), "pause"); add_child(bp); Ui.ancre(bp, Vector2(1, 1), Vector2(-96, -200), Vector2(66, 62)); bp.pressed.connect(func(): pause.emit())
	var tb := Ui.label("Ton banc", 26, Ui.CREME, "Black"); add_child(tb); Ui.ancre(tb, Vector2(0, 1), Vector2(36, -358), Vector2(400, 36)); banc = Ui.pile(false, 14); add_child(banc); Ui.ancre(banc, Vector2(0, 1), Vector2(36, -316), Vector2(900, 290))
	voile = Control.new(); add_child(voile); Ui.plein(voile); voile.visible = false; voile.z_index = 30; _maj()
func _relance() -> void:
	if p.relancer(): Son.joue("retourne", .8); _maj()
	else: Son.joue("refus")
func _prix(n: int, ok: bool) -> HBoxContainer:
	var h := Ui.pile(false, 6); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(Ui.image(Ui.ico("piece"), Vector2(24, 24), Ui.OR if ok else Ui.GRIS)); h.add_child(Ui.label(str(n), 26, Ui.OR if ok else Ui.GRIS, "Black")); return h
func _maj() -> void:
	l_pieces.text = str(p.pieces); b_relance.text = "Relancer  %d" % p.boutique.relance; b_relance.disabled = p.pieces < p.boutique.relance
	for c in offres.get_children()+banc.get_children(): c.get_parent().remove_child(c); c.queue_free()
	for k in 3:
		var id: String = p.boutique.remp[k] if k < p.boutique.remp.size() else ""; var pan := Ui.panneau(Color(Ui.ENCRE, .55 if id == "" else .85), 22, 14); pan.custom_minimum_size = Vector2(208, 396); offres.add_child(pan)
		if id == "": continue
		var d: Dictionary = Donnees.REMP[id]; var ok: bool = p.pieces >= d.prix and p.banc.size() < Partie.BANC_MAX; var v := Ui.pile(true, 6); pan.add_child(v); var c := CarteUI.remp(id, d.get("dep", 0)); c.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(c)
		var tx := Ui.label(Donnees.texte_remp(id), 17, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); tx.autowrap_mode = TextServer.AUTOWRAP_WORD; tx.custom_minimum_size = Vector2(180, 74); v.add_child(tx)
		var b := Ui.bouton("Acheter  %d" % d.prix if p.banc.size() < 5 else "Banc plein", Ui.OR, 20, Vector2(180, 52)); b.disabled = not ok; v.add_child(b); var achat := func(): _acheter(k)
		b.pressed.connect(achat); c.cliquee.connect(func(_c): _acheter(k))
	var pv := Ui.pile(true, 14); offres.add_child(pv)
	for k in 2:
		var t: String = p.boutique.pochettes[k]; var ok: bool = t != "" and p.pieces >= Partie.PRIX_POCHETTE; var pan := Ui.panneau(Color(Ui.ENCRE, .55) if t == "" else (Color("8a4b6e") if t == "joueurs" else Color("2f6a8a")), 22, 14); pan.custom_minimum_size = Vector2(296, 191); pv.add_child(pan)
		if t == "": continue
		var v := Ui.pile(true, 8); v.alignment = BoxContainer.ALIGNMENT_CENTER; pan.add_child(v); var h := Ui.pile(false, 14); v.add_child(h); h.add_child(Ui.image(Ui.ico("maillot" if t == "joueurs" else "haltere"), Vector2(64, 64))); var hv := Ui.pile(true, 2); h.add_child(hv); hv.add_child(Ui.label("Pochette Joueurs" if t == "joueurs" else "Entraînement", 21, Ui.CREME, "Black")); var tx := Ui.label("Un joueur au choix\nparmi trois" if t == "joueurs" else "Améliore une carte :\nun choix parmi trois", 16, Ui.CREME, "SemiBold"); hv.add_child(tx)
		var b := Ui.bouton("Ouvrir  %d" % Partie.PRIX_POCHETTE, Ui.OR, 20, Vector2(0, 52)); b.disabled = not ok; v.add_child(b); b.pressed.connect(func(): _ouvrir(k, t))
	for i in Partie.BANC_MAX:
		if i >= p.banc.size():
			var vide := PanelContainer.new(); vide.add_theme_stylebox_override("panel", Ui.boite(Color(0, 0, 0, .16), 18, 3, Color(1, 1, 1, .16))); vide.custom_minimum_size = CarteUI.T; vide.size_flags_vertical = SIZE_SHRINK_BEGIN; banc.add_child(vide); continue
		var v := Ui.pile(true, 6); banc.add_child(v); var c := CarteUI.remp(p.banc[i].id, p.banc[i].n); v.add_child(c); var h := Ui.pile(false, 4); v.add_child(h)
		var g := Ui.bouton("", Color("35406b"), 14, Vector2(34, 44), "gauche"); g.disabled = i == 0; h.add_child(g); g.pressed.connect(func(): _bouge(i, -1)); var bv := Ui.bouton("Vendre %d" % p.prix_vente(i), Color("a8443a"), 15, Vector2(80, 44)); h.add_child(bv); bv.pressed.connect(func(): p.vendre(i); Son.joue("piece"); _maj()); var dr := Ui.bouton("", Color("35406b"), 14, Vector2(34, 44), "droite"); dr.disabled = i >= p.banc.size()-1; h.add_child(dr); dr.pressed.connect(func(): _bouge(i, 1))
		for b in [g, bv, dr]: for e in ["normal", "hover", "pressed", "disabled"]: var s: StyleBoxFlat = b.get_theme_stylebox(e); s.content_margin_left = 5; s.content_margin_right = 5; s.set_corner_radius_all(10)
		c.survolee.connect(func(q, oui): _detail(q if oui else null))
func _bouge(i: int, d: int) -> void: var b = p.banc[i]; p.banc[i] = p.banc[i+d]; p.banc[i+d] = b; _maj()
func _detail(c) -> void:
	if detail: detail.queue_free(); detail = null
	if c == null: return
	detail = Ui.panneau(Color(Ui.ENCRE, .96), 16, 14); detail.mouse_filter = MOUSE_FILTER_IGNORE; detail.z_index = 20; add_child(detail); var l := Ui.label(Donnees.texte_remp(c.data, c.n), 20, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); detail.add_child(l); detail.reset_size(); var s := detail.get_combined_minimum_size(); detail.position = Vector2(clampf(c.global_position.x+78-s.x/2, 10, size.x-s.x-10), c.global_position.y-s.y-8)
func _acheter(k: int) -> void:
	var id: String = p.boutique.remp[k]
	if p.acheter(k): Son.joue("achat"); Profil.colle("remp", id); _maj(); if banc.get_child_count() >= p.banc.size(): Ui.saute(banc.get_child(p.banc.size()-1).get_child(0), 1.15, .35)
	else: Son.joue("refus", .5)

# ---------------------------------------------------------------- pochettes
func _voile(titre: String, sous := "") -> VBoxContainer:
	for c in voile.get_children(): c.queue_free()
	voile.visible = true; var f := ColorRect.new(); f.color = Color(.05, .07, .16, .9); voile.add_child(f); Ui.plein(f); var v := Ui.pile(true, 18); v.alignment = BoxContainer.ALIGNMENT_CENTER; voile.add_child(v); Ui.plein(v); v.add_child(Ui.label(titre, 46, Ui.CREME, "Black", HORIZONTAL_ALIGNMENT_CENTER))
	if sous: v.add_child(Ui.label(sous, 23, Ui.OR, "Bold", HORIZONTAL_ALIGNMENT_CENTER))
	return v
func _ferme() -> void:
	voile.visible = false
	for c in voile.get_children(): c.queue_free()
	_maj()
func _ouvrir(k: int, t: String) -> void:
	var l := p.ouvrir(k)
	if l.is_empty(): Son.joue("refus"); return
	Son.joue("pochette"); _maj(); var v := _voile("Choisis un joueur" if t == "joueurs" else "Choisis un entraînement"); var h := Ui.pile(false, 34); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h); var i := 0
	for x in l:
		var b := Ui.pile(true, 10); h.add_child(b); var c := CarteUI.joueur(x) if t == "joueurs" else CarteUI.fiche(x); c.size_flags_horizontal = SIZE_SHRINK_CENTER; c.dos = true; b.add_child(c); var tx := Ui.label((Donnees.EDITIONS[x.e] if x.e != "" else Donnees.POSTES[x.p]) if t == "joueurs" else Donnees.ENTRAINEMENTS[x].txt, 18, Ui.CREME, "Bold", HORIZONTAL_ALIGNMENT_CENTER); tx.autowrap_mode = TextServer.AUTOWRAP_WORD; tx.custom_minimum_size = Vector2(230, 56); b.add_child(tx)
		c.cliquee.connect(func(_c): _choisit(c, t, x))
		get_tree().create_timer(.25+.16*i).timeout.connect(func(): if is_instance_valid(c) and c.dos: Son.joue("retourne", .7, 1+.1*l.find(x)); c.retourne()); i += 1
	var bp := Ui.bouton("Passer", Color("35406b"), 22, Vector2(200, 58)); bp.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(bp); bp.pressed.connect(_ferme)
func _choisit(c: CarteUI, t: String, x) -> void:
	if c.dos: return
	if t == "joueurs": p.equipe.append(x); Profil.colle("joueurs", x.n); Son.joue("faute", .7); _ferme()
	else: _entrainer(x)
func _entrainer(id: String) -> void:
	var e: Dictionary = Donnees.ENTRAINEMENTS[id]; _equipe(e.nom, e.n, func(l): p.entrainer(id, l); Son.joue("magie"); Son.joue("faute", .6); _ferme(), e.txt)
func _coche(c: CarteUI, ch: Array, n: int, ok: Button) -> void:
	Son.joue("clic", .6)
	if c.choisie: c.choisie = false; ch.erase(c)
	else:
		if ch.size() >= n: ch.pop_front().choisie = false
		c.choisie = true; ch.append(c)
	ok.disabled = ch.is_empty()
## affiche l'équipe ; si n > 0 on choisit jusqu'à n cartes
func _equipe(titre: String, n: int, fait: Callable, sous := "") -> void:
	var v := _voile(titre, sous); var tri := p.equipe.duplicate(); tri.sort_custom(func(a, b): return a.v < b.v or (a.v == b.v and a.p > b.p)); var ch := []; var g := GridContainer.new(); var col := 12; var k := minf(.74, 560.0/(ceilf(tri.size()/float(col))*232)); g.columns = col; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8); g.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(g); var bas := Ui.pile(false, 20); bas.alignment = BoxContainer.ALIGNMENT_CENTER
	var ok := Ui.bouton("Valider", Ui.OR, 26, Vector2(240, 66)); ok.disabled = true
	for q in tri:
		var b := Control.new(); b.custom_minimum_size = CarteUI.T*k; g.add_child(b); var c := CarteUI.joueur(q); c.scale = Vector2(k, k); c.pivot_offset = Vector2.ZERO; b.add_child(c)
		if n > 0: c.cliquee.connect(func(_c): _coche(c, ch, n, ok))
	v.add_child(bas)
	if n > 0: bas.add_child(ok); ok.pressed.connect(func(): fait.call(ch.map(func(c): return c.data)))
	var bf := Ui.bouton("Annuler" if n > 0 else "Fermer", Color("35406b"), 24, Vector2(200, 66)); bas.add_child(bf); bf.pressed.connect(_ferme)
