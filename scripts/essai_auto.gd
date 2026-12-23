extends Node
## L'essai automatique (Gwendal, 23 déc.) : le jeu se joue seul environ cinq minutes, mesure, écrit
## un seul fichier dans « Rimbaud - à envoyer » et se ferme. Lancé par l'icône « Rimbaud – essai
## automatique » (lanceur.sh essai) ou par le menu de test F2.
## Aden avec les moutons ; quatre fois le chemin de la passerelle à Cowasjee : avec lui, sans lui,
## figé, puis avec lui à nouveau ; la livraison ; les boutiques ; Zeila.
## Si la mémoire du PC manque, l'essai s'arrête et le dit. Rien n'est envoyé par Internet.

const MenuEssai := preload("res://scripts/menu_essai.gd")
const MEMOIRE_MIN := 150     # Mo encore libres sur le PC : au-dessous, on arrête
const LIMITE := 540.0        # secondes : jamais plus long
const ARRET := 0.5           # une image plus longue est comptée comme un arrêt

var jeu: Node
var vue: Node                # la vue 3D du port (port3d.gd)
var _t0 := 0
var _dernier_us := 0
var _images: PackedFloat32Array = []
var _travail := {}
var _memoire_s := 0
var _memoire_max := 0
var _libre_min := 999999
var _lignes: PackedStringArray = []
var _entete: PackedStringArray = []
var _fini := false
var _bandeau: PanelContainer
var _panneau: Label
var _barre: ProgressBar
var _reste: Label
var _etape := 0
var _depuis_etape := 0

## Ce que l'on voit, dans l'ordre, et la durée de chaque étape sur le Latitude (secondes, à peu près)
const ETAPES := [["Ouverture d'Aden", 45], ["Le capitaine marche vers Cowasjee", 35],
	["Devant Cowasjee, on retire un élément à la fois", 50], ["Les moutons débarquent", 22],
	["Le capitaine va aux boutiques", 25], ["Ouverture de Zeila", 40], ["À pied dans Zeila", 55]]


static func demande() -> bool:
	return "--essai-auto" in OS.get_cmdline_user_args()


static func lancer(arbre: SceneTree) -> void:
	## L'essai vit à côté du jeu : il survit aux changements de moment
	if arbre.root.has_node("EssaiAuto"):
		return
	var e: Node = load("res://scripts/essai_auto.gd").new()
	e.name = "EssaiAuto"
	arbre.root.add_child.call_deferred(e)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Sans attendre l'écran : sur une carte puissante, c'est la réserve du PC que l'on veut connaître
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_t0 = Time.get_ticks_msec()
	var c := CanvasLayer.new()
	c.layer = 100      # par-dessus le voile noir des ouvertures
	add_child(c)
	_bandeau = PanelContainer.new()
	_bandeau.add_theme_stylebox_override("panel", Style.bandeau_bleu(9, 0.97))
	_bandeau.custom_minimum_size.x = 620
	_bandeau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	_bandeau.add_child(vb)
	_panneau = Style.label("", 22, true, Style.OR)
	_panneau.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_panneau)
	_barre = ProgressBar.new()
	_barre.show_percentage = false
	_barre.custom_minimum_size.y = 8
	_barre.max_value = ETAPES.size()
	vb.add_child(_barre)
	_reste = Style.label("", 17, false, Color("d8e2ea"))
	_reste.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_reste)
	c.add_child(_bandeau)
	_placer()
	_jouer.call_deferred()


func _process(_d: float) -> void:
	var us := Time.get_ticks_usec()
	if _dernier_us > 0:
		_images.append((us - _dernier_us) / 1000000.0)
	_dernier_us = us
	var s := (Time.get_ticks_msec() - _t0) / 1000
	if s == _memoire_s or _fini:
		return
	_memoire_s = s
	_dire_reste()
	var vive := Journal.memoire_vive()
	_memoire_max = maxi(_memoire_max, vive.jeu)
	_libre_min = mini(_libre_min, vive.libre)
	if vive.libre < MEMOIRE_MIN:
		_terminer("ARRÊTÉ : il ne restait que %d Mo de mémoire libre sur le PC." % vive.libre)
	if s > LIMITE:
		_terminer("ARRÊTÉ : l'essai durait plus de %d minutes." % int(LIMITE / 60))


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_terminer("ARRÊTÉ par le joueur (Échap).")


# ---------- Attendre ----------

func _image() -> void:
	await get_tree().process_frame


func _secondes(s: float) -> void:
	var fin := Time.get_ticks_msec() + s * 1000.0
	while Time.get_ticks_msec() < fin and not _fini:
		await _image()


func _dire(n: int, quoi := "") -> void:
	## L'étape en cours, visible de loin : le premier essai de Gwendal semblait ne rien faire
	_etape = n
	_depuis_etape = Time.get_ticks_msec()
	_panneau.text = "Essai automatique · %d / %d\n%s%s" % [n + 1, ETAPES.size(), ETAPES[n][0], " · " + quoi if quoi != "" else ""]
	_barre.value = n
	_dire_reste()


func _dire_reste() -> void:
	var reste := 0.0
	for k in range(_etape + 1, ETAPES.size()):
		reste += ETAPES[k][1]
	reste += maxf(float(ETAPES[_etape][1]) - (Time.get_ticks_msec() - _depuis_etape) / 1000.0, 0.0)
	var minutes := ceili(reste / 60.0)
	_reste.text = "Encore %s environ. Ne touchez à rien. Échap pour arrêter." % ("%d minutes" % minutes if minutes > 1 else "une minute")
	_placer()


func _placer() -> void:
	# En bas : le tableau de bord tient le haut de l'écran
	_bandeau.reset_size()
	_bandeau.position = Vector2(roundf((1280 - _bandeau.size.x) * 0.5), 720 - _bandeau.size.y - 16)


func _debut_mesure() -> void:
	_images.clear()
	_travail = Journal.travail_du_jeu()


func _mesure(nom: String) -> void:
	## Une ligne : rythme habituel, le pire, les arrêts, et ce que le processeur faisait
	if _images.is_empty() or _fini:
		return
	var tri := _images.duplicate()
	tri.sort()
	var total := 0.0
	var arrets := 0
	for i in tri:
		total += i
		arrets += 1 if i > ARRET else 0
	var t := Journal.travail_du_jeu()
	var occupe: float = 100.0 * (t.calcul + t.systeme - _travail.calcul - _travail.systeme) / maxf(total, 0.01) if t.has("calcul") and _travail.has("calcul") else 0.0
	_lignes.append("%-44s | %5.1f | %4d | %4d | %5.2f | %d | %4d k | %4d | %3d %% | %4d | %4d" % [nom, tri.size() / maxf(total, 0.001),
		int(tri[tri.size() / 2] * 1000.0), int(tri[int(tri.size() * 0.95)] * 1000.0), tri[-1], arrets,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), int(occupe),
		int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0), _memoire_max])
	_ecrire("")


# ---------- La partie ----------

func _ouvrir(moment: String, nom: String) -> bool:
	## Lance la partie à un moment du menu de test et attend d'être à pied sur le quai
	_dire(0 if nom == "Aden" else 5)
	_debut_mesure()
	var depart := Time.get_ticks_msec()
	if jeu == null and _trouver() == null:
		MenuEssai.choisi = moment
		get_tree().change_scene_to_file("res://scenes/jeu.tscn")
	else:
		for c in _trouver().get_children():
			if c is MenuEssai:
				c.aller(moment)
	await _image()
	await _image()
	jeu = null
	while jeu == null and not _fini:
		jeu = _trouver()
		await _image()
	while not _fini and (jeu.port.quai_couche == null or jeu.port.quai_couche.scene == null or jeu.voile.color.a > 0.05):
		await _image()
	if _fini:
		return false
	vue = jeu.port.quai_couche
	vue.sans_paroles = true
	_mesure("Ouverture de %s (%.1f s)" % [nom, (Time.get_ticks_msec() - depart) / 1000.0])
	if "attente_rade" in vue.scene:
		vue.scene.attente_rade = false
	while not _fini and vue.scene.get("arrive") == false:
		await _image()
	await _secondes(1.0)
	_fermer()
	return not _fini


func _trouver() -> Node:
	for n in get_tree().root.get_children():
		if "quete" in n and "port" in n and n.get("port") != null and not n.is_queued_for_deletion():
			return n
	return null


func _fermer() -> void:
	## Les bandeaux et les rencontres ne doivent pas arrêter l'essai
	if not is_instance_valid(jeu):
		return
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	if jeu.port.etal and jeu.port.etal.visible:
		jeu.port.etal.fermer()


func _marcher(points: Array, vitesse := 1.5) -> void:
	## Le capitaine suit ces points à son pas, et regarde où il va
	var s = vue.scene
	s.position_sol = points[0]
	for k in range(1, points.size()):
		var a: Vector2 = points[k - 1]
		var b: Vector2 = points[k]
		var vers := -Vector2.UP.angle_to(b - a)
		var duree: float = a.distance_to(b) / vitesse
		var debut := Time.get_ticks_msec()
		while not _fini and is_instance_valid(s):
			var part := (Time.get_ticks_msec() - debut) / 1000.0 / duree
			s.position_sol = a.lerp(b, minf(part, 1.0))
			s.angle = lerp_angle(s.angle, vers, 0.35)
			await _image()
			if part >= 1.0:
				break


func _rester(nom: String, ou: Vector2, vers: Vector2, duree := 4.0) -> void:
	vue.scene.position_sol = ou
	vue.scene.angle = -Vector2.UP.angle_to(vers - ou)
	await _secondes(0.7)
	_debut_mesure()
	await _secondes(duree)
	_mesure(nom)


func _jouer() -> void:
	var maintenant := Time.get_datetime_dict_from_system()
	_quand = "%04d-%02d-%02d-%02dh%02d" % [maintenant.year, maintenant.month, maintenant.day, maintenant.hour, maintenant.minute]
	if await _ouvrir("moutons", "Aden"):
		await _aden()
	if not _fini and await _ouvrir("rimbaud", "Zeila"):
		await _zeila()
	_terminer("Essai complet.")


const PASSERELLE := Vector2(1.5, 13.5)
const DEVANT_COWASJEE := Vector2(-0.2, 9.9)      # à 2,9 m : assez près pour le voir, sans qu'il parle


func _aden() -> void:
	var cowasjee := Vector2(-2.0, 7.6)
	await _rester("Aden, au pied de la passerelle", PASSERELLE, cowasjee)
	var acteur: Node3D = vue.scene.personnages.get("cowasjee") if "personnages" in vue.scene else null
	for cas in ["avec Cowasjee", "sans Cowasjee", "Cowasjee figé", "avec Cowasjee (2e fois)"]:
		if _fini:
			return
		_dire(1, cas)
		vue._cacher_essai(["cowasjee"] if cas == "sans Cowasjee" else [])
		if acteur:
			acteur.process_mode = Node.PROCESS_MODE_DISABLED if cas == "Cowasjee figé" else Node.PROCESS_MODE_INHERIT
		_debut_mesure()
		await _marcher([PASSERELLE, Vector2(1.0, 11.5), DEVANT_COWASJEE])
		await _secondes(2.0)
		_mesure("Marche vers lui, " + cas)
		_fermer()
	# Devant lui, un élément retiré à la fois
	vue.scene.position_sol = DEVANT_COWASJEE
	var etapes: Array = []
	for e in vue.ESSAIS_IMAGE:
		if e == vue.ESSAIS_IMAGE[0] or e[0] in vue.F10_COURT:
			etapes.append(["F9", e])
	_dire(2)
	var detail: PackedStringArray = await vue.mesurer(etapes)
	vue._appliquer_essai(vue.ESSAIS_IMAGE[0])
	_detail = detail
	await _face_a_rimbaud()
	# La livraison des moutons
	if _fini:
		return
	_dire(3)
	_debut_mesure()
	load("res://scripts/quete_foire.gd").livrer(jeu)
	await _image()
	_fermer()
	await _secondes(12.0)
	_mesure("Les moutons débarquent")
	_fermer()
	await _rester("Même endroit, après la livraison", DEVANT_COWASJEE, cowasjee)
	# Les boutiques : tout ce qui n'apparaissait qu'en approchant
	_dire(4)
	for m in [["Vers la boutique de Saïd", "said"], ["Vers l'agence de Bardey", "bardey"]]:
		if _fini:
			return
		var but: Vector2 = vue._point(m[1])
		var chemin: Array = vue.plan_ciel.chemin(vue.scene.position_sol, but, 2.6) if vue.plan_ciel else []
		_debut_mesure()
		await _marcher([vue.scene.position_sol] + chemin if not chemin.is_empty() else [vue.scene.position_sol, but], 2.2)
		await _secondes(1.5)
		_mesure(m[0])
		_fermer()


const PLACE_RIMBAUD := Vector2(3.0, 10.5)


func _face_a_rimbaud() -> void:
	## Ce que coûte son visage quand on lui parle : la même vue avec lui, puis sans lui.
	## L'œil est à la place d'un visage en conversation ; le capitaine, de dos, le cacherait.
	var lui: Node3D = vue.scene.personnages.get("rimbaud") if "personnages" in vue.scene else null
	if lui == null or _fini:
		return
	var avant := lui.global_transform
	var visible_avant := lui.visible
	var camera := vue.get_viewport().get_camera_3d() as Camera3D
	lui.global_transform = Transform3D(Basis.IDENTITY, Vector3(PLACE_RIMBAUD.x, avant.origin.y, PLACE_RIMBAUD.y))
	vue.scene.position_sol = PLACE_RIMBAUD + Vector2(1.6, 1.6)
	var oeil := Camera3D.new()
	oeil.fov = camera.fov
	oeil.near = camera.near
	oeil.far = camera.far
	oeil.environment = camera.environment
	vue.scene.add_child(oeil)
	var tete := lui.global_position + Vector3(0, 1.6, 0)
	oeil.look_at_from_position(tete + Vector3(-0.35, 0.05, 1.45), tete - Vector3(0, 0.15, 0))
	oeil.make_current()
	for cas in ["Rimbaud de près, à 1,5 m", "Même endroit, sans Rimbaud"]:
		if _fini:
			break
		_dire(2, cas)
		lui.visible = cas.begins_with("Rimbaud")
		await _secondes(0.7)
		_debut_mesure()
		await _secondes(4.0)
		_mesure(cas)
	if is_instance_valid(oeil):
		camera.make_current()
		oeil.queue_free()
		lui.global_transform = avant
		lui.visible = visible_avant


func _zeila() -> void:
	var ici: Vector2 = vue.scene.position_sol
	_dire(6)
	await _rester("Zeila, à l'arrivée", ici, ici + Vector2(0, -10))
	for m in [["Zeila, vers la boutique d'Abdi", "porte_abdi"], ["Zeila, vers le caravansérail", "porte_caravanserail"]]:
		if _fini:
			return
		var repere: Node3D = vue.scene.get_node_or_null("Reperes/" + m[1])
		if repere == null:
			continue
		var but := Vector2(repere.global_position.x, repere.global_position.z)
		var chemin: Array = vue.plan_ciel.chemin(vue.scene.position_sol, but, 2.6) if vue.plan_ciel else []
		if chemin.is_empty():
			continue
		_debut_mesure()
		await _marcher([vue.scene.position_sol] + chemin, 3.0)
		await _secondes(1.5)
		_mesure(m[0])
		_fermer()


# ---------- Le fichier ----------

var _quand := ""
var _detail: PackedStringArray = []


func _ecrire(fin: String) -> String:
	var l: PackedStringArray = []
	l.append("ESSAI AUTOMATIQUE — ADEN, Je est un autre — version %s — %s" % [Journal.actif._version() if Journal.actif else "de travail", _quand])
	l.append("Carte %s · %s (%s) · image %s · durée %d s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_method(),
		RenderingServer.get_current_rendering_driver_name(), get_window().size, (Time.get_ticks_msec() - _t0) / 1000])
	var hz := DisplayServer.screen_get_refresh_rate()
	l.append("%s · %s · écran %s Hz, mesuré sans attendre l'écran" % [OS.get_name(), OS.get_processor_name(), str(roundi(hz)) if hz > 1.0 and hz < 1000.0 else "?"])
	l.append(fin if fin != "" else "ESSAI INTERROMPU : le jeu s'est arrêté avant la fin.")
	l.append("Mémoire : jeu %d Mo%s au plus haut, PC %s Mo libres au plus bas." % [_memoire_max, "" if OS.get_name() == "Linux" else " environ (autres programmes compris)", str(_libre_min) if _libre_min < 999999 else "?"])
	l.append("")
	l.append("%-44s | %5s | %4s | %4s | %5s | %s | %6s | %4s | %5s | %4s | %4s" % ["où", "i/s", "ms", "95 %", "pire", "arrêts", "triangles", "dessins", "processeur", "vidéo", "jeu Mo"])
	l.append_array(_lignes)
	if not _detail.is_empty():
		l.append("")
		l.append("DEVANT COWASJEE, un élément retiré à la fois (i/s | mini | ms | triangles | dessins | processeur | carte)")
		l.append_array(_detail)
	var chemin := Journal.dossier_envoi().path_join("essai-automatique-%s.txt" % _quand)
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(l) + "\n")
		f.close()
	return chemin


func _terminer(fin: String) -> void:
	if _fini:
		return
	_fini = true
	var chemin := _ecrire(fin)
	printerr("Essai automatique : ", fin, " ", chemin)
	_barre.value = ETAPES.size()
	_panneau.text = "Essai automatique : %s" % fin
	_reste.text = "Fichier : %s. Le jeu se ferme." % chemin.get_file()
	_placer()
	await get_tree().create_timer(2.5).timeout
	get_tree().quit()
