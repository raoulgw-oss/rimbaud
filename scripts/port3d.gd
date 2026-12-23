extends CanvasLayer
## La visite à pied d'un port en vraie 3D (règle 14).
## Codex livre la scène entière (art/ports/<port>/<port>.tscn) : décor, marche, plan M, repères.
## Ici, le jeu ne fait que se brancher sur ses repères nommés : il ne touche jamais au décor.
##   repere_atteint(nom)  → ouvrir l'échoppe, l'agence Bardey, reprendre la mer…
##   bloquer_marche(oui)  → pendant une vente ou un dialogue
##   Échap                → fermer ce qui est ouvert, sinon rappeler comment partir

signal remonter

const Ecran := preload("res://scripts/ecran.gd")
const Quete := preload("res://scripts/quete_bardey.gd")
const Rue := preload("res://scripts/rue_aden.gd")
## Qui est là dans chaque port en 3D, et ce qu'il dit (un script par port)
const RUES := {"aden": preload("res://scripts/rue_aden.gd"), "zeila": preload("res://scripts/rue_zeila.gd")}
## Le marchand de l'échoppe, derrière son comptoir (repères marchand_/comptoir_<nom>)
const MARCHANDS := {"aden": "said", "zeila": "abdi"}
const Rencontre := preload("res://scripts/rencontre.gd")

## Gwendal (21 déc., 17 h 42) : on parle à quelqu'un en s'approchant à 1,5 m ou moins ;
## le bandeau bleu s'ouvre, et s'efface quand on s'éloigne (un peu plus loin, pour ne pas clignoter).
const PORTEE := 1.55   # 5 cm de marge : une personne qui vient à nous s'arrête à 1,5 m pile
const PORTEE_FIN := 1.8
## Gwendal (0.14.11) : la table devant l'abban gêne l'accès. On lui parle par-dessus, de plus loin.
const PORTEES := {"abban": 2.4}


static func portee(nom: String) -> float:
	return PORTEES.get(nom, PORTEE)
var _avec := ""        # la personne près de qui l'on se tient
var _points := {}      # nom → l'endroit où on lui parle (sol, x et z)
var _presents := {}    # qui était dans la rue au dernier passage
var _chemin: Array = []   # points du sol où l'on marche tout seul (entrer chez Bardey)
var nom_port: PanelContainer


## « Entrer chez Bardey » (Gwendal, 18 h 50) : on entre vraiment, à pied, jusqu'au bureau de l'agent
func entrer_chez(lieu: String) -> void:
	_chemin.clear()
	_lance = false
	for r in ["porte_" + lieu, "comptoir_" + lieu]:
		var n: Node = scene.get_node_or_null("Reperes/" + r)
		if n is Node3D:
			_chemin.append(Vector2(n.global_position.x, n.global_position.z))
	_avec = ""


## « Vendre d'abord » : on va à pied chez le marchand du port. Faux si l'on n'y va pas à pied.
func aller_vendre() -> bool:
	var qui: String = MARCHANDS.get(port.port_id, "")
	if qui == "" or plan_ciel == null or _point(qui) == Vector2.INF or _avec == qui:
		return false
	_y_aller(qui)
	return true


func _y_aller(qui: String) -> void:
	if not await plan_ciel._aller(_point(qui), 0.3):
		port.ouvrir_marche()   # aucun chemin : la vente s'ouvre sur place, comme avant


func marcher_vers(points: Array) -> void:
	## Le plan M : on marche tout seul le long de ces points du sol
	_chemin = points.duplicate()
	_lance = false
	# En quittant quelqu'un par le plan M, on ne rouvre pas sa conversation au premier pas
	var ici := _position_joueur()
	_avec = ""
	for nom in _candidats():
		var p := _point(nom)
		if ici.distance_to(p) <= portee(nom) and not points.is_empty() and points[-1].distance_to(p) > portee(nom) + 0.5:
			_avec = nom


var _lance := false   # on a déjà donné un point à la scène : si elle l'oublie, c'est qu'on a repris la main

func _marcher_seul() -> void:
	if _chemin.is_empty() or not ("cible" in scene) or bloque or (plan_ciel and plan_ciel.visible):
		_lance = false
		return
	var ici := _position_joueur()
	# On coupe un peu les virages, sauf au coin d'un mur : le capitaine s'y arrêtait (rue des caravanes)
	var reste := ici.distance_to(_chemin[0])
	if reste < 0.07 or (reste < 0.25 and (_chemin.size() == 1 or plan_ciel == null or plan_ciel._droit(ici, ici + (_chemin[1] - ici).limit_length(1.5)))):
		_chemin.pop_front()
		if _chemin.is_empty():
			return
	elif _lance and scene.cible == Vector2.INF:
		var detour := Vector2.INF if Input.is_anything_pressed() else _contourner(ici, _chemin[0])
		if detour == Vector2.INF:
			_chemin.clear()   # une touche de marche, ou un passant en travers : on s'arrête là
			_lance = false
			return
		_chemin.push_front(detour)
	scene.cible = _chemin[0]
	_lance = true
	# On regarde où l'on va : sinon, vu de dos (V), le capitaine marche à reculons (Gwendal, 20 h 06)
	var vers: Vector2 = _chemin[0] - ici
	if vers.length() > 0.3 and "angle" in scene:
		var but := -Vector2.UP.angle_to(vers)
		scene.angle = lerp_angle(scene.angle, but, 1.0 - exp(-6.0 * get_process_delta_time()))


func _contourner(ici: Vector2, vers: Vector2) -> Vector2:
	## Arrêté au coin d'un mur : un pas de côté d'où la suite est libre, le plus court d'abord
	if plan_ciel == null:
		return Vector2.INF
	for marge in [true, false]:   # d'abord au large des murs, sinon en les frôlant
		for pas in [0.2, 0.4, 0.7]:
			for k in 12:
				var p: Vector2 = ici + Vector2.from_angle(TAU * k / 12.0) * pas
				if not scene.libre(p) or not scene.libre(ici.lerp(p, 0.5)):
					continue
				var suite := (vers - p).limit_length(1.5)
				var passe := true
				if marge:
					passe = plan_ciel._droit(p, p + suite)
				else:
					for i in range(1, 16):
						passe = passe and scene.libre(p + suite * i / 15.0)
				if passe:
					return p
	return Vector2.INF


## Pour les essais : une autre scène à la place de celle de Codex
static var scene_forcee := ""

var port: Node2D
var plan_ciel: Control   # le plan M « Vue du ciel » (scripts/plan_port.gd)
var jeu: Node
var scene: Node
var bloque := false
var en_arrivant := false   # on arrive de la mer : panorama du port, puis accostage
var accoste := false
var _apres: Array[Callable] = []


## Les essais automatiques (lancés avec -s) n'attendent pas qu'on appuie sur Espace
static var essai_auto := "-s" in OS.get_cmdline_args()


func en_attente_accostage() -> bool:
	return en_arrivant and not accoste and not essai_auto and scene != null and scene.has_signal("accoste")


func apres_accostage(f: Callable) -> void:
	## Les scènes de quête de l'arrivée attendent la fin de l'accostage
	if en_attente_accostage():
		_apres.append(f)
	else:
		f.call()


func _accoste() -> void:
	accoste = true
	# Zeila : la barque touche la plage, coupe au noir, et tout le monde est à terre. Avant, Rimbaud
	# et Righas y étaient d'un coup, sous nos yeux (revue, 15)
	if port.port_id == "zeila" and jeu and jeu.voile.color.a < 0.05:
		jeu.voile.color.a = 1.0
		synchroniser_dans_le_noir()
		var tw := create_tween()
		tw.tween_interval(0.35)
		tw.tween_property(jeu.voile, "color:a", 0.0, 0.7)
	var rue = _rue()
	if rue != null and rue.has_method("barque"):
		rue.barque(scene, jeu, false)
	for f in _apres:
		f.call()
	_apres.clear()
var aide: Label
var _vu := ""          # ce qu'on a dit à la scène la dernière fois (présences et marques)
var _depuis := 0.0


static func chemin_scene(id: String) -> String:
	if scene_forcee != "":
		return scene_forcee
	return "res://art/ports/%s/%s.tscn" % [id, id]


## F9 : un élément coupé à la fois (essai de fluidité, rien de retenu). [nom, ce qui est coupé, part de la résolution]
const ESSAIS_IMAGE := [
	["plein détail", [], 1.0],
	["sans Cowasjee", ["cowasjee"], 1.0],
	["sans personnages", ["personnages"], 1.0],
	["sans l'intérieur des boutiques", ["interieurs"], 1.0],
	["sans ombres", ["ombres"], 1.0],
	["sans eau", ["eau"], 1.0],
	["sans ciel (fond uni)", ["ciel"], 1.0],
	["sans effets (brume, halo)", ["effets"], 1.0],
	["ombres d'avant (carte 4096)", ["ombre4096"], 1.0],
	["matières simples (gris uni partout)", ["matieres"], 1.0],
	# « matières simples » calcule encore une lumière : celle-ci donne le vrai plancher
	["couleur unie, aucun calcul", ["matieres", "unie"], 1.0],
	["matières simples + sans effets", ["matieres", "effets"], 1.0],
	["sol seul en matière simple", ["matieres_sol"], 1.0],
	["façades seules en matière simple", ["matieres_facades"], 1.0],
	["tout sauf sol et façades en matière simple", ["matieres_autres"], 1.0],
	["résolution aux 3/4", [], 0.75],
	["résolution aux 2/3", [], 0.67],
	["résolution à moitié", [], 0.5],
	# Le coût fixe (Latitude, 23 déc. : ~60 ms sur 117 qui ne dépendent pas du nombre de points)
	["3D minuscule (1/10) : triangles, dessins et pilote", [], 0.1],
	["3D minuscule + matières simples + sans effets", ["matieres", "effets"], 0.1],
	["décor non dessiné (ciel et effets seuls)", ["decor"], 1.0],
	["sans 3D (textes et interface seuls)", ["3d"], 1.0],
	["sans interface (3D seule)", ["interface"], 1.0],
	["sans attendre l'écran (vsync coupée)", ["vsync"], 1.0],
]
## F10 court (Gwendal, 0.14.13 : « test F10 très long ») : moins d'une minute, les étapes qui servent
## « Sans effets » refait tous les programmes de la carte graphique (plusieurs secondes d'arrêt et
## 200 Mo de mémoire vive) : gardé pour l'essai long seulement
const F10_COURT := ["sans Cowasjee", "sans personnages", "sans l'intérieur des boutiques", "sans ombres",
	"matières simples (gris uni partout)", "couleur unie, aucun calcul", "3D minuscule (1/10) : triangles, dessins et pilote", "sans 3D (textes et interface seuls)"]
# Maj+F10, essai long : tout, sauf les étapes sans effet dans tous les essais déjà reçus
const F10_SAUTE := ["sans eau", "sans ciel (fond uni)", "ombres d'avant (carte 4096)"]
var _essai_image := 0


## F10 : ce qui ne dépend pas de la taille de l'image (Latitude, 22 déc. : ~70 ms fixes).
const ESSAIS_CONTENU := [
	["tout", []],
	["sans personnages", ["personnages"]],
	["scène figée (animations et scripts arrêtés)", ["figer"]],
	["vue courte (rien au-delà de 40 m)", ["court"]],
	["vue courte + sans personnages", ["court", "personnages"]],
]
var _essai_contenu := 0
var _matiere_simple: ShaderMaterial
var _matiere_simple_std: StandardMaterial3D
var _matiere_unie: ShaderMaterial
var _caches_essai: Array = []


## F10 (Gwendal, 22 déc. : « un dump .txt pour éviter toute erreur ») : un seul appui lance
## tout l'essai depuis l'endroit où l'on est, étape par étape, et l'écrit dans un fichier daté
## à côté du jeu (~/Jeux/Rimbaud/). Puis tout revient au plein détail.
var _banc_en_cours := false
var _mesure_en_cours := false


func _banc_fluidite(long := false) -> void:
	_banc_en_cours = true
	# Gwendal (22 déc.) : on mesure là où l'on est, sans être déplacé
	var place := "là où se trouve le joueur"
	var etapes: Array = []
	for e in ESSAIS_IMAGE:
		if e == ESSAIS_IMAGE[0] or (e[0] in F10_COURT if not long else not e[0] in F10_SAUTE):
			etapes.append(["F9", e])
	if long:
		etapes.append(["F10", ESSAIS_CONTENU[2]])   # scène figée
	etapes.append(["F9", ESSAIS_IMAGE[0]])   # plein détail à nouveau : la mesure dérive-t-elle ?
	var lignes: PackedStringArray = []
	var maintenant := Time.get_datetime_dict_from_system()
	var horodatage := "%04d-%02d-%02d-%02dh%02d" % [maintenant.year, maintenant.month, maintenant.day, maintenant.hour, maintenant.minute]
	var version := ""
	var f_version := OS.get_executable_path().get_base_dir().path_join("version.txt")
	if FileAccess.file_exists(f_version):
		version = FileAccess.get_file_as_string(f_version).strip_edges()
	var cam := get_viewport().get_camera_3d()
	lignes.append("Essai de fluidité Rimbaud (%s) · version %s · %s" % ["long, Maj+F10" if long else "court, F10", version, horodatage])
	lignes.append("Port %s · place %s · caméra %s regard %s" % [port.port_id, place, str(cam.global_position.snapped(Vector3.ONE * 0.1)) if cam else "?", str((-cam.global_transform.basis.z).snapped(Vector3.ONE * 0.01)) if cam else "?"])
	lignes.append("Carte %s · %s · rendu %s · fenêtre %s · 3D %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), RenderingServer.get_current_rendering_method(), _definition(), "léger" if ("qualite" in scene and scene.qualite == "leger") else "détail"])
	lignes.append("")
	lignes.append("étape | i/s moyen | i/s mini | ms par image | triangles (moyenne) | dessins (moyenne) | ms processeur (dessin) | ms carte graphique")
	lignes.append_array(await mesurer(etapes, long))
	_fin_banc(lignes, horodatage)


func mesurer(etapes: Array, long := false) -> PackedStringArray:
	## Les étapes une à une, là où l'on est. Sert à F10 et à l'essai automatique du lanceur.
	var lignes: PackedStringArray = []
	_mesure_en_cours = true
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var n := 0
	for et in etapes:
		n += 1
		if et[0] == "F9":
			_essai_image = ESSAIS_IMAGE.find(et[1])
			_appliquer_essai(et[1])
			_essai_contenu = 0
		else:
			_appliquer_essai(ESSAIS_IMAGE[0])
			_essai_contenu = ESSAIS_CONTENU.find(et[1])
			_appliquer_contenu(et[1])
		jeu.port.annoncer("Essai de fluidité %d/%d : %s… Ne touchez à rien." % [n, etapes.size(), et[1][0]])
		var r: Array = await _mesure_banc(long)
		# Mesure troublée (le minimum décroche) : on refait l'étape une fois et on le note
		var note := ""
		if r[1] < r[0] * 0.75:
			r = await _mesure_banc(long)
			note = " (refaite : mesure troublée)" if r[1] >= r[0] * 0.75 else " ⚠ mesure troublée deux fois"
		lignes.append("%s %s | %.1f | %.1f | %.0f | %dk | %d | %.1f | %.1f%s" % [et[0], et[1][0], r[0], r[1], r[2], r[3], r[4], r[5], r[6], note])
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), false)
	_mesure_en_cours = false
	return lignes


func _definition() -> String:
	## Taille réelle de la fenêtre et définition du décor (Gwendal refuse une image réduite sans le savoir)
	var part := get_viewport().scaling_3d_scale
	var vue: Vector2 = get_viewport().get_visible_rect().size * get_window().get_final_transform().get_scale()
	return "%s, décor tracé en %d×%d (%d %%%s)" % [get_window().size, roundi(vue.x * part), roundi(vue.y * part), roundi(part * 100.0),
		", réduit tout seul car le jeu est sous 45 images/s, F4 pour changer" if part < 0.99 and jeu.get("image_legere") else ""]


func _mesure_banc(long := false) -> Array:
	await get_tree().create_timer(1.5 if long else 0.7).timeout
	var images := 0
	var pire := 0.0
	var t0 := Time.get_ticks_usec()
	var avant := t0
	var tri := 0
	var dessins := 0
	var proc := 0.0
	var carte := 0.0
	var vue := get_viewport().get_viewport_rid()
	var mesure := 3000000 if long else 2200000
	while Time.get_ticks_usec() - t0 < mesure:
		await get_tree().process_frame
		var ici := Time.get_ticks_usec()
		pire = maxf(pire, (ici - avant) / 1000.0)
		avant = ici
		images += 1
		tri += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		dessins += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		proc += RenderingServer.viewport_get_measured_render_time_cpu(vue) + RenderingServer.get_frame_setup_time_cpu()
		carte += RenderingServer.viewport_get_measured_render_time_gpu(vue)
	var duree := (Time.get_ticks_usec() - t0) / 1000.0
	return [images * 1000.0 / duree, 1000.0 / maxf(pire, 0.001), duree / images, tri / images / 1000, dessins / images, proc / images, carte / images]


func _fin_banc(lignes: PackedStringArray, horodatage: String) -> void:
	_essai_image = 0
	_appliquer_essai(ESSAIS_IMAGE[0])
	_essai_contenu = 0
	_appliquer_contenu(ESSAIS_CONTENU[0])
	# Gwendal (22 déc.) : envoi pratique. Dossier « Rimbaud - à envoyer » sur le Bureau
	# (le vrai, quel que soit son nom), et le texte copié pour un simple Ctrl+V.
	var dossier := Journal.dossier_envoi()
	var chemin := dossier.path_join("essai-fluidite-%s-%s.txt" % [port.port_id, horodatage])
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		chemin = OS.get_user_data_dir().path_join(chemin.get_file())
		f = FileAccess.open(chemin, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(lignes) + "\n")
		f.close()
	print("\n".join(lignes))
	DisplayServer.clipboard_set("\n".join(lignes))
	Journal.noter("Essai de fluidité F10 à %s, fichier %s." % [port.port_id.capitalize(), chemin.get_file()])
	jeu.port.annoncer("Essai terminé, plein détail remis. Résultats copiés : collez-les (Ctrl+V) avant de quitter le jeu. Fichier : " + chemin)
	_banc_en_cours = false


func _cacher_essai(coupe: Array) -> void:
	## Cache un groupe d'objets le temps d'un essai, et remet ceux de l'essai d'avant.
	## L'affichage est coupé au plus près de la carte graphique : les scripts du port n'en savent rien.
	for n in _caches_essai:
		if is_instance_valid(n):
			RenderingServer.instance_set_visible(n.get_instance(), n.is_visible_in_tree())
	_caches_essai.clear()
	var groupes: Array = []
	var tous: Array = scene.find_children("*", "GeometryInstance3D", true, false)
	if "cowasjee" in coupe:
		for k in ["cowasjee", "dallal"]:
			var c = (scene.personnages as Dictionary).get(k) if "personnages" in scene else null
			if c is Node3D:
				groupes.append(c)
	if "personnages" in coupe:
		for sk in scene.find_children("*", "Skeleton3D", true, false):
			groupes.append(sk.get_parent())
		if "personnages" in scene:
			groupes.append_array((scene.personnages as Dictionary).values())
	for g: GeometryInstance3D in tous:
		var cacher := false
		for n in groupes:
			if n == g or n.is_ancestor_of(g):
				cacher = true
				break
		# Zeila : figurants sans squelette, reconnus à leur matière (personne.gdshader)
		if "personnages" in coupe and not cacher:
			var m: Material = g.material_override
			cacher = m is ShaderMaterial and m.shader and m.shader.resource_path.ends_with("personne.gdshader")
		# Ce qui ne se dessine que de près : l'intérieur des boutiques et leurs marchandises
		if "interieurs" in coupe and not cacher:
			cacher = g.visibility_range_end > 0.0 and g.visibility_range_end <= 24.0
		if cacher:
			RenderingServer.instance_set_visible(g.get_instance(), false)
			_caches_essai.append(g)


func _appliquer_contenu(essai: Array) -> void:
	var coupe: Array = essai[1]
	_cacher_essai(coupe)
	scene.process_mode = Node.PROCESS_MODE_DISABLED if "figer" in coupe else Node.PROCESS_MODE_INHERIT
	var cam := get_viewport().get_camera_3d()
	if cam:
		if not cam.has_meta("essai_far"):
			cam.set_meta("essai_far", cam.far)
		cam.far = 40.0 if "court" in coupe else cam.get_meta("essai_far")
	jeu.port.annoncer("Essai F10 (%d/%d) : %s. Notez les images/s, puis F10 pour la suite." % [_essai_contenu + 1, ESSAIS_CONTENU.size(), essai[0]])
	if _banc_en_cours:
		return
	await get_tree().create_timer(1.0).timeout
	var tri := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var appels := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	jeu.port.annoncer("Essai F10 (%d/%d) : %s · %d k triangles, %d dessins. F10 pour la suite." % [_essai_contenu + 1, ESSAIS_CONTENU.size(), essai[0], tri / 1000, appels])


## Essai des ombres allégées (Gwendal, 22 déc., 21 h 29 : « oui ») : F12 passe d'un rendu à
## l'autre sur place. Rien n'est gardé : au lancement suivant, les ombres d'origine reviennent.
## DÉCIDÉ (Gwendal, 22 déc. 22 h 21) : « on garde les ombres allégées à Zeila ». Carte d'ombre
## 2048 par défaut dans toutes les vues 3D (modèle commun, docs/MODELE-VUES-3D.md), filtre moyen.
const CARTE_OMBRE := 2048
const ESSAIS_OMBRES := [
	["ombres allégées (carte 2048, réglage du jeu)", 0, false],
	["ombres d'avant (carte 4096), pour comparer", 4096, false],
]
var _essai_ombres := 0


func _regler_ombres(taille: int, filtre_simple: bool) -> void:
	var t: int = taille if taille > 0 else CARTE_OMBRE
	RenderingServer.directional_shadow_atlas_set_size(t, true)
	var q: int = RenderingServer.SHADOW_QUALITY_SOFT_LOW if filtre_simple else int(ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality", 2))
	RenderingServer.directional_soft_shadow_filter_set_quality(q)


## Familles de matières pour F9/F10 (agent artistique, 23 déc.) : le sol d'Aden porte
## « #define SOL_ADEN », les façades lisent la chaux ; tout le reste est « autres ».
func _famille_matiere(m: Material) -> String:
	if m is ShaderMaterial and (m as ShaderMaterial).shader:
		var code: String = (m as ShaderMaterial).shader.code
		if code.begins_with("#define SOL_ADEN"):
			return "sol"
		if code.find("uniform sampler2D chaux") >= 0:
			return "facades"
	return "autres"


func _appliquer_essai(essai: Array) -> void:
	var coupe: Array = essai[1]
	_cacher_essai(coupe)
	for l in scene.find_children("*", "Light3D", true, false):
		if not l.has_meta("essai_ombre"):
			l.set_meta("essai_ombre", l.shadow_enabled)
		l.shadow_enabled = l.get_meta("essai_ombre") and not "ombres" in coupe
	# L'eau : le grand plan de la mer (Aden : plan de 1200 m ; Zeila : nœud « Mer »)
	for m in scene.find_children("*", "MeshInstance3D", true, false):
		var mer: bool = m.name == "Mer" or (m.mesh is PlaneMesh and (m.mesh as PlaneMesh).size.x >= 500.0)
		if mer:
			if not m.has_meta("essai_vu"):
				m.set_meta("essai_vu", m.visible)
			m.visible = m.get_meta("essai_vu") and not "eau" in coupe
	for l in scene.find_children("*", "Light3D", true, false):
		if l is DirectionalLight3D:
			continue
		if not l.has_meta("essai_vu"):
			l.set_meta("essai_vu", l.visible)
		l.visible = l.get_meta("essai_vu") and not "lampes" in coupe
	# Matières : tout en gris uni, pour mesurer le coût des matières de Codex (rien n'est retenu)
	if _matiere_simple == null:
		# Un ShaderMaterial (et non Standard) : les scripts de Codex peuvent y régler leurs paramètres sans erreur
		var sh := Shader.new()
		sh.code = "shader_type spatial;\nvoid fragment() { ALBEDO = vec3(0.62, 0.58, 0.52); ROUGHNESS = 0.9; }\n"
		_matiere_simple = ShaderMaterial.new()
		_matiere_simple.shader = sh
		var uni := Shader.new()
		uni.code = "shader_type spatial;\nrender_mode unshaded, fog_disabled;\nvoid fragment() { ALBEDO = vec3(0.62, 0.58, 0.52); }\n"
		_matiere_unie = ShaderMaterial.new()
		_matiere_unie.shader = uni
	for g in scene.find_children("*", "GeometryInstance3D", true, false):
		if not g.has_meta("essai_matiere"):
			g.set_meta("essai_matiere", [g.material_override])
		var orig: Material = g.get_meta("essai_matiere")[0]
		if _matiere_simple_std == null:
			_matiere_simple_std = StandardMaterial3D.new()
			_matiere_simple_std.albedo_color = Color(0.62, 0.58, 0.52)
		# Même sorte de matière que l'original : les scripts de Codex continuent de la régler sans erreur
		var simple: Material = _matiere_simple_std if orig is BaseMaterial3D else (_matiere_unie if "unie" in coupe else _matiere_simple)
		var famille := _famille_matiere(orig)
		var couper: bool = "matieres" in coupe or ("matieres_" + famille) in coupe
		g.material_override = simple if couper else orig
	var envs: Array = []
	for w in scene.find_children("*", "WorldEnvironment", true, false):
		envs.append(w.environment)
	var cam := get_viewport().get_camera_3d()
	if cam and cam.environment:
		envs.append(cam.environment)
	for env: Environment in envs:
		if env == null:
			continue
		if not env.has_meta("essai"):
			env.set_meta("essai", [env.background_mode, env.fog_enabled, env.glow_enabled, env.adjustment_enabled])
		var o: Array = env.get_meta("essai")
		env.background_mode = Environment.BG_COLOR if "ciel" in coupe else o[0]
		if "ciel" in coupe:
			env.background_color = Color(0.62, 0.72, 0.84)
		env.fog_enabled = o[1] and not "effets" in coupe
		# Aden : les matières portent elles-mêmes la brume.
		var communs: Dictionary = scene.get_script().get_script_constant_map() if scene.get_script() else {}
		if o[1] and communs.has("Programmes"):
			communs["Programmes"].couper_brume("effets" in coupe)
		env.glow_enabled = o[2] and not "effets" in coupe
		env.adjustment_enabled = o[3] and not "effets" in coupe
	_regler_ombres(4096 if "ombre4096" in coupe else 0, false)
	if cam:
		if not cam.has_meta("essai_masque"):
			cam.set_meta("essai_masque", cam.cull_mask)
		cam.cull_mask = 0 if "decor" in coupe else cam.get_meta("essai_masque")
	get_viewport().disable_3d = "3d" in coupe
	get_viewport().canvas_cull_mask = 0 if "interface" in coupe else 0xFFFFFFFF
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if "vsync" in coupe or get_tree().root.has_node("EssaiAuto") else DisplayServer.VSYNC_ENABLED)
	_part_essai = essai[2]
	_regler_echelle()
	if not _mesure_en_cours:
		jeu.port.annoncer("Essai F9 (%d/%d) : %s. Notez les images/s, puis F9 pour la suite." % [_essai_image + 1, ESSAIS_IMAGE.size(), essai[0]])


var attente_chargement := 0.0
## UN SEUL port 3D en mémoire (Gwendal, 0.14.12 : carte graphique de 512 Mo pleine, PC bloqué)
static var _gardes := {}   # chemin -> PackedScene : le port 3D en cours, un seul


static func en_memoire(id: String) -> bool:
	return _gardes.has(chemin_scene(id))


static func garder(chemin: String, paquet: PackedScene) -> void:
	if not _gardes.has(chemin):
		lacher()
	_gardes[chemin] = paquet


static func lacher() -> void:
	## Le port précédent rend sa mémoire : sa scène, puis les images et matières que ses scripts gardent
	var fichiers := {}
	for chemin in _gardes:
		_dependances(chemin, fichiers)
		var paquet: PackedScene = _gardes[chemin]
		var script: Script = null
		for i in paquet.get_state().get_node_property_count(0):
			if paquet.get_state().get_node_property_name(0, i) == &"script":
				script = paquet.get_state().get_node_property_value(0, i)
		if script and script.has_method("vider"):
			script.call("vider")   # caches communs du port (art/ports)
	_gardes.clear()
	# Godot 4.8 garde pour toujours ce qu'un chargement en arrière-plan a lu par ricochet (les images
	# d'un modèle, par exemple) : 78 Mo d'Aden restaient dans la carte graphique à Zeila. Redemander
	# le fichier rend sa part au chargement, et l'image part si plus personne ne s'en sert.
	for f in fichiers:
		if ResourceLoader.has_cached(f):
			load(f)


static func _dependances(chemin: String, vus: Dictionary) -> void:
	for d in ResourceLoader.get_dependencies(chemin):
		var f: String = d.get_slice("::", 2) if "::" in d else d
		if f == "" or vus.has(f) or f.ends_with(".gd") or f.ends_with(".gdshader"):
			continue
		vus[f] = true
		if f.get_extension() in ["scn", "tscn", "res", "tres", "glb"]:
			_dependances(f, vus)


static var _scripts: Array = []


static func preparer_scripts() -> void:
	## Les scripts des ports 3D (sans image ni modèle, donc légers) sont lus d'avance par le jeu
	## lui-même. Sinon le chargement en arrière-plan les compile pendant que le jeu compile les
	## siens, et les deux peuvent s'attendre pour toujours : jeu figé au démarrage (23 déc.).
	if not _scripts.is_empty():
		return
	var dossiers: Array[String] = ["res://art/bibliotheque/"]
	for id in Geo.PORTS:
		if existe(id):
			dossiers.append(chemin_scene(id).get_base_dir() + "/")
	while not dossiers.is_empty():
		var d: String = dossiers.pop_back()
		for nom in ResourceLoader.list_directory(d):
			if nom.ends_with("/"):
				dossiers.append(d + nom)
			elif nom.ends_with(".gd"):
				_scripts.append(load(d + nom))


## Lire une vue 3D en arrière-plan. En Ultra (Forward+), un seul fil lit : quand plusieurs fils lisent
## des modèles, Godot 4.8 y fabrique les programmes de la carte, chacun attend l'autre, et le jeu
## reste figé sur l'écran titre (vu une fois sur deux ici, 23 déc.).
static func demander(chemin: String) -> void:
	ResourceLoader.load_threaded_request(chemin, "PackedScene", RenderingServer.get_current_rendering_method() == "gl_compatibility")


static func existe(id: String) -> bool:
	return ResourceLoader.exists(chemin_scene(id))


func _ready() -> void:
	layer = 7     # sous l'échoppe (8) et les dialogues (12)
	var chemin := chemin_scene(port.port_id)
	var paquet: PackedScene
	var t0 := Time.get_ticks_msec()
	if _gardes.has(chemin):
		paquet = _gardes[chemin]
	elif ResourceLoader.load_threaded_get_status(chemin) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		paquet = ResourceLoader.load_threaded_get(chemin)   # préparé en arrière-plan (jeu.gd)
	else:
		paquet = load(chemin)
	attente_chargement = (Time.get_ticks_msec() - t0) / 1000.0
	# Le port 3D visité reste en mémoire jusqu'à ce qu'on parte vers un autre port 3D : au retour
	# de Berbera, rien n'est relu sur le disque.
	if paquet:
		garder(chemin, paquet)
	scene = paquet.instantiate() if paquet else null
	if scene == null or scene.get_script() == null:
		# Paquet incomplet (ex. 0.14.2 Windows : bibliothèque commune absente) : on le dit
		# à l'écran et on reste sur le port peint, au lieu d'une vue vide.
		push_error("Port 3D illisible : " + chemin)
		if scene:
			scene.free()
		scene = null
		port.annoncer.call_deferred("La vue 3D de ce port n'a pas pu se charger (paquet de décors incomplet). Le port reste en image peinte.")
		remonter.emit.call_deferred()
		return
	print("Port 3D ouvert : ", chemin)
	_regler_ombres(0, false)
	# Gwendal (22 déc.) : la vue V (par-dessus l'épaule) par défaut dans tous les ports en 3D
	if "epaule" in scene:
		scene.epaule = true
	add_child(scene)
	Ecran.remplir(true)
	# Gwendal (21 déc., 14 h 41) : le rendu de Codex en pleine qualité par défaut, même sur
	# le Latitude ; F6 passe en léger, F7 revient au détaillé, et le choix est retenu.
	if "qualite" in scene:
		var c := ConfigFile.new()
		c.load("user://reglages.cfg")
		scene.qualite = "leger" if c.get_value("image", "port_leger", false) else "detail"
		# Gwendal (22 déc.) : « perte de détail ». Si l'image légère (F6) a été retenue, on le dit.
		if c.get_value("image", "port_leger", false):
			port.annoncer("Image légère (touche F6) : la 3D est moins nette. F7 pour le plein détail.")
	# Qui marche dans le port s'écarte du capitaine sans entrer dans les murs ni dans l'eau
	var murs_seuls: bool = scene.has_method("libre") and scene.get_method_list().any(func(m): return m.name == "libre" and m.args.size() > 2)
	Esquive.sol = (func(p: Vector2) -> bool: return scene.libre(p, false, true)) if murs_seuls else Callable(scene, "libre")
	if scene.has_signal("repere_atteint"):
		scene.repere_atteint.connect(_repere)
	if scene.has_signal("accoste"):
		scene.accoste.connect(_accoste)
	_synchroniser()
	if en_attente_accostage() and _rue() != null and _rue().has_method("barque"):
		_rue().barque(scene, jeu, true)
	if scene.has_signal("sortie_demandee"):
		scene.sortie_demandee.connect(_echap)
	if scene.has_signal("moutons_rentres"):
		scene.moutons_rentres.connect(_fermer_parc)
	_synchroniser()
	# Le nom du port en haut de l'écran, tant qu'on est au port (Gwendal, 18 h 50)
	nom_port = PanelContainer.new()
	nom_port.add_theme_stylebox_override("panel", Style.bandeau_bleu(8))
	nom_port.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := Label.new()
	t.text = Geo.PORTS[port.port_id].nom.to_upper() + "   ·   1880"
	t.add_theme_font_override("font", Style.police_titre())
	t.add_theme_font_size_override("font_size", 22)
	t.add_theme_color_override("font_color", Style.OR)
	nom_port.add_child(t)
	add_child(nom_port)
	nom_port.reset_size()
	nom_port.position = Vector2(roundf((1280 - nom_port.size.x) * 0.5), 14)
	# Le plan M « Vue du ciel » (Gwendal, 21 déc., choix A), par-dessus celui de la scène
	var plan_du_jeu: bool = port.port_id == "zeila" and scene.has_method("libre")   # Zeila : pas de plan de Codex, le jeu fait le sien
	if (port.port_id == "aden" and scene.get("plan") is CanvasItem and scene.has_method("libre")) or plan_du_jeu:
		var couche := CanvasLayer.new()
		couche.layer = 22
		add_child(couche)
		plan_ciel = preload("res://scripts/plan_port.gd").new()
		plan_ciel.regler(port.port_id)
		plan_ciel.p3d = self
		plan_ciel.scene = scene
		couche.add_child(plan_ciel)
	Rencontre.en_bandeau = true
	tree_exiting.connect(func(): Rencontre.en_bandeau = false)
	process_priority = 100   # après la scène, pour compléter son bandeau
	if "position_sol" in scene and scene.has_method("libre"):
		cadrage = preload("res://scripts/cadrage.gd").new()
		cadrage.vue = self
		add_child(cadrage)
	bouton_depart = Style.bouton("Départ", 20, "action")
	bouton_depart.tooltip_text = "Prendre la mer tout de suite (B)"
	bouton_depart.pressed.connect(_partir)
	add_child(bouton_depart)
	bouton_depart.reset_size()
	bouton_depart.position = Vector2(1280 - bouton_depart.size.x - 20, 720 - bouton_depart.size.y - 18)
	# L'arrivée de la mer (demande de Gwendal à Codex, 11 h 31) : la scène joue le panorama
	# du port et de notre boutre, puis l'accostage. Sans cela, on commence sur le pont, à quai.
	if en_arrivant and scene.has_method("arriver"):
		scene.arriver()
		# On s'arrête d'abord sur la rade, pour la découvrir ; Espace, Entrée ou un clic pour accoster
		# (seulement si la scène sait la lever elle-même : Aden l'affiche dans son bandeau)
		if "attente_rade" in scene and "message" in scene and not essai_auto:
			scene.attente_rade = true
	if scene.get("aide") != null:
		return     # la scène a ses propres indications
	# Une aide discrète, en bas à gauche, qui s'efface d'elle-même
	aide = Style.label("Approchez d'une porte pour entrer · B pour prendre la mer", 17, false, Color(1, 0.95, 0.85))
	aide.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.04, 0.9))
	aide.add_theme_constant_override("outline_size", 5)
	aide.position = Vector2(24, 682)
	add_child(aide)
	aide.hide()
	apres_accostage(func():       # au large, il n'y a encore aucune porte (revue, 93)
		aide.show()
		var tw := create_tween()
		tw.tween_interval(6.0)
		tw.tween_property(aide, "modulate:a", 0.0, 1.0))


func _maj_plan() -> void:
	if plan_ciel == null or not (scene.get("plan") is CanvasItem):
		if plan_ciel and nom_port:
			nom_port.visible = not plan_ciel.visible
		return
	var sien: CanvasItem = scene.plan
	if sien.visible and not plan_ciel.visible:
		sien.modulate.a = 0.0     # celui de la scène reste ouvert (elle s'arrête), mais on montre le nôtre
		_fermer_bandeaux()
		_avec = ""
		_chemin.clear()
		plan_ciel.ouvrir()
	elif not sien.visible and plan_ciel.visible:
		plan_ciel.fermer()
	nom_port.visible = not plan_ciel.visible


func _process(delta: float) -> void:
	if scene == null:
		return
	_maj_plan()
	Esquive.joueur = _position_joueur() if scene.get("arrive") != false else Vector2.INF
	_marcher_seul()
	_tailler_capitaine()
	_regler_echelle()
	_tourner_acteurs(delta)
	_cadrer_conversation(delta)
	_maj_bandeau()
	# Qui attend dans la rue, et les marques du plan M, suivent les quêtes
	_depuis += delta
	if _depuis > 0.5:
		_depuis = 0.0
		_synchroniser()
	# La marche s'arrête dès qu'une fenêtre du jeu est ouverte
	# Sauf les bandeaux bleus (comptoir, rencontres) : ils laissent marcher
	if not (plan_ciel and plan_ciel.visible):
		_maj_interlocuteur()
	var e: Control = port.etal
	var au_comptoir: bool = e != null and e.visible and e.en_scene
	var b: bool = (e != null and e.visible and not au_comptoir) or (au_comptoir and e.bilan != null and e.bilan.visible) or _dialogue_bloquant() \
		or jeu.carnet_ouvert()   # on lit le carnet : le capitaine ne marche pas
	if b != bloque:
		bloque = b
		if scene.has_method("bloquer_marche"):
			scene.bloquer_marche(b)


## Gwendal (0.14.11) : « le capitaine est beaucoup plus petit que Cowasjee ». Son nouveau corps
## (Codex) fait 1,71 m avec turban ; on le remet au niveau des yeux de Cowasjee, 1,83 m avec turban.
## Une seule table pour les deux ports (docs/PERSONNAGES.md, « Tailles »).
const TAILLE_CAPITAINE := {"aden": 1.07, "zeila": 1.07}   # le même homme partout (0b8c889)


func _tailler_capitaine() -> void:
	var homme = scene.get("nakhoda") if port.port_id == "aden" else scene.get("capitaine")
	if not is_instance_valid(homme):
		return
	var t: float = TAILLE_CAPITAINE.get(port.port_id, 1.0)
	if not is_equal_approx(homme.scale.x, t):
		homme.scale = Vector3.ONE * t


## Pendant une conversation, le capitaine vu de dos cachait la personne à qui il parle (tour d'Aden,
## 23 déc.). La caméra se décale doucement sur le côté ; elle revient quand on s'éloigne.
const DECALAGE_CONVERSATION := 1.05
var cadrage: Node     # la caméra des conversations mal cadrées (cadrage.gd)


func _regler_echelle() -> void:
	## La 3D seule change de définition ; les textes restent à la taille de l'écran (jeu.gd)
	if scene.get("auto_resolution"):
		return
	var e: float = _part_essai * (jeu.echelle_3d() if jeu and jeu.has_method("echelle_3d") else 1.0)
	if "qualite" in scene and scene.qualite == "leger":
		e = 1.0 / 3.0
	if absf(get_viewport().scaling_3d_scale - e) > 0.001:
		get_viewport().scaling_3d_scale = e


var _part_essai := 1.0


func _cadrer_conversation(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var homme = scene.get("capitaine")
	var vu_de_dos: bool = homme is Node3D and (homme as Node3D).visible
	if cadrage and cadrage.actif:
		return   # la caméra de conversation est déjà bien placée
	var but := DECALAGE_CONVERSATION if _avec != "" and vu_de_dos and _bandeau_ouvert() else 0.0
	cam.h_offset = lerpf(cam.h_offset, but, 1.0 - exp(-4.0 * minf(delta, 0.15)))
	if but == 0.0 and absf(cam.h_offset) < 0.002:
		cam.h_offset = 0.0


func _tourner_acteurs(delta: float) -> void:
	## Les personnes posées par le jeu (pas encore d'ordre « regarder » chez Codex, ex. Cowasjee)
	## se tournent d'un bloc vers le capitaine qui leur parle, puis reprennent leur cap.
	var acteurs: Dictionary = scene.get_meta("acteurs_du_jeu", {})
	if acteurs.is_empty():
		return
	var ici := _position_joueur()
	for nom in acteurs:
		var a: Node3D = acteurs[nom]
		if not is_instance_valid(a) or not a.visible:
			continue
		if not a.has_meta("cap"):
			a.set_meta("cap", a.rotation.y)
		var cap: float = a.get_meta("cap")
		if _avec == nom and ici != Vector2.INF:
			var g := a.global_position
			cap = atan2(ici.x - g.x, ici.y - g.z) - a.get_parent().global_rotation.y
		# La tête (ordre « regarder » de Codex, ±46°) mène, le corps suit : on redonne la cible
		# à la tête pendant que le corps pivote (le pivot complet viendra avec aller_vers, #85)
		# Codex (7681f08) : le pivot sur appuis est dans « regarder » ; le jeu ne tourne plus le corps
		if not a.has_method("aller_vers"):
			a.rotation.y = lerp_angle(a.rotation.y, cap, 1.0 - exp(-2.5 * delta))
		if _avec == nom and a.has_method("regarder"):
			_regard_depuis += delta
			if _regard_depuis > 0.25:
				_regard_depuis = 0.0
				_ordre("regarder", [nom, "joueur"])


var _regard_depuis := 0.0


func _rue():
	return RUES.get(port.port_id)


var _coupe := false


func synchroniser_dans_le_noir() -> void:
	## Pendant un fondu, chacun peut apparaître à sa place
	_coupe = true
	_vu = ""
	_synchroniser()
	_coupe = false


func _synchroniser() -> void:
	var rue = _rue()
	if rue == null:
		return
	var p: Dictionary = rue.presents(jeu)
	var m: Dictionary = rue.marques(jeu)
	var b: Dictionary = rue.a_bord(jeu)
	var d: Dictionary = rue.deplaces(jeu) if rue.has_method("deplaces") else {}
	var parc: bool = rue.has_method("parc_plein") and rue.parc_plein(jeu)
	var cle := str(p) + str(m) + str(b) + str(d) + str(parc)
	if cle == _vu:
		return
	# Grand principe (proposé, Gwendal 0.14.8) : personne n'apparaît ni ne disparaît sous les
	# yeux du joueur. Qui doit partir ou changer de place sans savoir marcher attend que le
	# joueur ne le voie plus (loin, ou hors du regard). Le plan M, lui, suit tout de suite.
	var attend := false
	var applique := p.duplicate()
	for nom in p:
		var marche: bool = nom == "rimbaud" and port.port_id == "aden" and scene.has_method("faire_partir")
		var change: bool = _presents.has(nom) and _presents[nom] != p[nom] and not (marche and not p[nom])
		if change and not _coupe and (_vu_du_joueur(nom) if p[nom] else _pres_du_joueur(nom)):
			applique[nom] = _presents[nom]
			attend = true
	var bouge := false
	# Zeila : le dialogue de la plage fini, Rimbaud part à pied vers la ville (scène de Claude,
	# faire_partir) ; Righas, assis, attend toujours qu'on soit loin.
	if d.has("rimbaud") and scene.has_signal("arrive_en_ville") and _places.get("rimbaud", false) and not d.rimbaud:
		if _avec in ["rimbaud", "righas"] and not _rencontres().is_empty():
			_vu = ""
			return
		scene.faire_partir("rimbaud", "ville")
		_places["rimbaud"] = false
	for nom in d:
		if _places.has(nom) and _places[nom] != d[nom] and _pres_du_joueur(nom):
			bouge = true
	if bouge:
		attend = true
	_vu = "" if attend else cle
	if scene.has_method("montrer_pnj"):
		for nom in applique:
			if applique[nom] == _presents.get(nom, not applique[nom]):
				continue
			# Gwendal (18 h 50) : qui s'en va part en marchant (vers le sambouk), si la scène sait le faire
			if not applique[nom] and _presents.get(nom, false) and scene.has_method("faire_partir"):
				scene.faire_partir(nom, "embarquer")
			else:
				scene.montrer_pnj(nom, applique[nom])
		_presents = applique
	if not bouge:
		_places = d
	if rue.has_method("placer") and not bouge:
		rue.placer(scene, jeu)
		_points.erase("rimbaud")
		_points.erase("righas")
		_points.erase("commis_parsi")
		_points.erase("cowasjee")
		_points.erase("officier_residence")
		_points.erase("interprete")
		_points.erase("tolosa")
	if scene.has_method("montrer_a_bord"):
		for quoi in b:
			# Gwendal (0.14.8) : Righas ne s'assoit pas à bord avant Rimbaud, qui y marche encore
			# ni personne à bord tant qu'elle attend encore dans la rue (jamais deux fois la même)
			if quoi != "rimbaud" and b[quoi] and (_presents.get(quoi, false) or (quoi == "righas" and scene.get("trajet") != null)):
				scene.montrer_a_bord(quoi, false)
				_vu = ""   # on réessaie dans une demi-seconde
				continue
			# Gwendal (0.14.10) : les moutons livrés descendent du sambouk et vont au parc du quai
			# (Codex #85) ; au retour au port après la livraison, le parc est déjà plein
			if quoi == "moutons" and not b[quoi] and scene.has_method("debarquer_moutons") \
					and str(jeu.quete.get("foire", "")) == "livree":
				var vivants := int(jeu.quete.get("moutons_livres", 0)) if parc else 0
				if not parc and _a_bord_vus.has(quoi) and _parc_vu():
					_vu = ""   # le jour a changé pendant l'escale : on attend qu'on regarde ailleurs
					continue
				if not parc:
					scene.debarquer_moutons(0)
				elif not _a_bord_vus.has(quoi) or _a_bord_vus[quoi]:
					scene.debarquer_moutons(vivants, not _a_bord_vus.get(quoi, false))
				_a_bord_vus[quoi] = false
				continue
			# Gwendal (0.14.10) : les moutons livrés ne s'évaporent pas du pont sous nos yeux ;
			# ils restent à bord tant qu'on regarde le sambouk (descente à quai : Codex #85)
			if not b[quoi] and _a_bord_vus.get(quoi, false) and _sambouk_vu():
				_vu = ""
				continue
			_a_bord_vus[quoi] = bool(b[quoi])
			scene.montrer_a_bord(quoi, b[quoi])
	_marquer_plan(m)


var _a_bord_vus := {}


func _fermer_parc() -> void:
	## La dernière bête est au fond : le battant se ferme, commis à côté. On attend que le
	## capitaine ne soit plus dans sa course.
	await get_tree().create_timer(0.7).timeout
	while is_instance_valid(scene) and is_instance_valid(scene.troupeau):
		if _position_joueur().distance_to(Vector2(-3.1, 6.0)) > 1.9:
			scene.fermer_barriere()
			return
		await get_tree().create_timer(0.3).timeout


func _sambouk_vu() -> bool:
	var rep: Node = scene.get_node_or_null("Reperes/embarquer")
	var cam := get_viewport().get_camera_3d()
	if not (rep is Node3D) or cam == null:
		return false
	var pos: Vector3 = (rep as Node3D).global_position + Vector3(0, 1.0, 0)
	return cam.global_position.distance_to(pos) < 45.0 and cam.is_position_in_frustum(pos)


var _places := {}
var _marques_vues := ""


func _marquer_plan(m: Dictionary) -> void:
	if not scene.has_method("marquer") or str(m) == _marques_vues:
		return
	_marques_vues = str(m)
	if scene.has_method("effacer_marques"):
		scene.effacer_marques()
	for r in m:
		scene.marquer(r, m[r][0], m[r][1])


## Gwendal (0.14.11) : « Rimbaud ET Righas disparaissent dès l'interaction ». Hors du champ ne
## suffit pas quand on est à côté : personne ne s'en va à moins de 18 m, ni dans le champ à moins
## de 90 m. Vaut pour tous les personnages des deux ports.
const PRES := 18.0
const LOIN := 90.0


func _pres_du_joueur(nom: String) -> bool:
	var rep: Node = scene.get_node_or_null("Reperes/pnj_" + nom)
	if not (rep is Node3D):
		return false
	return _point_surveille((rep as Node3D).global_position)


func _parc_vu() -> bool:
	var parc = scene.get("troupeau")
	return is_instance_valid(parc) and _point_surveille(parc.to_global(Vector3(-5.4, 0, 6.2)))


func _point_surveille(pos: Vector3) -> bool:
	var ici := _position_joueur()
	if ici != Vector2.INF and ici.distance_to(Vector2(pos.x, pos.z)) < PRES:
		return true
	var cam := get_viewport().get_camera_3d()
	var milieu := pos + Vector3(0, 1.0, 0)
	return cam != null and cam.global_position.distance_to(milieu) < LOIN and cam.is_position_in_frustum(milieu) \
		and not _derriere_un_mur(cam.global_position, pos)


# Les gros murs de chaque port : quelques milliers de triangles, préparés une seule fois
const MURS := {"zeila": ["FrontDeMer", "Maisons", "Cour", "Enclos", "Boiseries"]}
var _murs: Array = []        # [transformation inverse, triangles]
var _murs_prets := false


func _derriere_un_mur(oeil: Vector3, pieds: Vector3) -> bool:
	## Vrai si un mur cache la personne en entier : tête, épaules et genoux. Sans cela, l'abban
	## restait au caravansérail tant qu'on regardait la ville depuis la plage.
	_preparer_murs()
	if _murs.is_empty():
		return false
	var cote := (pieds - oeil).cross(Vector3.UP).normalized() * 0.45
	for but in [Vector3(0, 1.95, 0), Vector3(0, 0.4, 0), Vector3(0, 1.4, 0) + cote, Vector3(0, 1.4, 0) - cote]:
		if not _mur_entre(oeil, pieds + but):
			return false
	return true


func _preparer_murs() -> void:
	if _murs_prets:
		return
	_murs_prets = true
	for nom in MURS.get(port.port_id, []):
		var n = scene.get_node_or_null(NodePath(nom))
		if n is MeshInstance3D and n.mesh:
			_murs.append([n.global_transform.affine_inverse(), n.mesh.generate_triangle_mesh()])


func _mur_entre(a: Vector3, b: Vector3) -> bool:
	_preparer_murs()
	for m in _murs:
		if not m[1].intersect_segment(m[0] * a, m[0] * b).is_empty():
			return true
	return false


func _vu_du_joueur(nom: String) -> bool:
	## Vrai si la personne est à moins de 45 m et dans le champ de la caméra
	var rep: Node = scene.get_node_or_null("Reperes/pnj_" + nom)
	var cam := get_viewport().get_camera_3d()
	if not (rep is Node3D) or cam == null:
		return false
	var pos: Vector3 = (rep as Node3D).global_position + Vector3(0, 1.0, 0)
	return cam.global_position.distance_to(pos) < 45.0 and cam.is_position_in_frustum(pos)


func _repere(nom: String) -> void:
	nom = nom.trim_prefix("zone_")
	if bloque:
		return
	# Les personnes (Saïd, l'agent de Bardey, Rimbaud, Righas, le commis) : à 1,5 m, voir _maj_interlocuteur
	match nom:
		"embarquer":
			# Gwendal (21 déc., 16 h 59) : près du sambouk, on demande avant de partir.
			_demander_depart()
			_regarder_passagers()


var _passagers_vus := false


func _regarder_passagers() -> void:
	## En montant à bord, la vue s'ouvrait dos à Rimbaud assis sur sa malle (revue, 73). Elle se
	## tourne doucement vers lui, une fois par escale ; tourner soi-même l'arrête aussitôt.
	var cargaison = scene.get("cargaison")
	if _passagers_vus or cargaison == null:
		return
	var lui = cargaison.passagers.get("rimbaud")
	if not (lui is Node3D) or not lui.visible:
		return
	_passagers_vus = true
	var ici := _position_joueur()
	var la: Vector3 = lui.global_position
	var de: float = scene.angle
	var vers: float = de + angle_difference(de, atan2(ici.x - la.x, ici.y - la.z) + 0.38)   # un peu à côté : le capitaine ne le cache pas
	var tw := create_tween()
	tw.tween_interval(0.35)
	tw.tween_method(func(k: float):
		if scene == null or bloque or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_RIGHT) or _part:
			tw.kill()
			return
		scene.angle = lerpf(de, vers, k), 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _rencontres() -> Array:
	## Les rencontres ouvertes (couche 12 du jeu)
	var l: Array = []
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12 and not c.is_queued_for_deletion():
			for r in c.get_children():
				if r is Control and r.get_script() == Rencontre and not r.is_queued_for_deletion():
					l.append(r)
				elif r is Control:
					l.append(r)   # autre fenêtre de quête : elle bloque
	return l


func _dialogue_bloquant() -> bool:
	for r in _rencontres():
		if not (r.get_script() == Rencontre and r.marche_libre):
			return true
	return false


func _bandeau_ouvert() -> bool:
	if port.etal != null and port.etal.visible and port.etal.en_scene:
		return true
	for r in _rencontres():
		if r.get_script() == Rencontre and r.marche_libre:
			return true
	return false


func _candidats() -> Array:
	var l: Array = []
	var rue = _rue()
	if rue == null:
		return l
	if MARCHANDS.has(port.port_id):
		l.append(MARCHANDS[port.port_id])
	if port.port_id == "aden":
		l.append("bardey")
	var p: Dictionary = rue.presents(jeu)
	var muets: Array = rue.muets() if rue.has_method("muets") else []
	for nom in p:
		# Seulement quelqu'un que la scène montre déjà : jamais une voix sans corps
		if p[nom] and _presents.get(nom, true) and not nom in muets and not (nom == "rimbaud" and scene.get("trajet") != null):
			l.append(nom)
	return l


func _point(nom: String) -> Vector2:
	## Où l'on parle à quelqu'un. Derrière un comptoir, on compte depuis le devant du comptoir :
	## on ne peut pas s'approcher à 1,5 m de Saïd ou de l'agent, assis derrière.
	var acteur: Node3D = scene.get_meta("acteurs_du_jeu", {}).get(nom) if scene else null
	if is_instance_valid(acteur):
		return Vector2(acteur.global_position.x, acteur.global_position.z)   # il marche : on le suit
	if _points.has(nom) and not (nom == "rimbaud" and scene.get("trajet") != null):
		return _points[nom]
	var marchand := nom in ["said", "abdi", "bardey"]
	var rep: Node = scene.get_node_or_null("Reperes/" + ("marchand_" if marchand else "pnj_") + nom)
	if not (rep is Node3D):
		return Vector2.INF
	var p := Vector2(rep.global_position.x, rep.global_position.z)
	var devant: Node = scene.get_node_or_null("Reperes/comptoir_" + nom)
	if marchand and devant is Node3D and scene.has_method("libre"):
		var vers := Vector2(devant.global_position.x, devant.global_position.z)
		var n := ceili(p.distance_to(vers) / 0.05)
		for i in n + 1:
			var q := p.move_toward(vers, i * 0.05)
			if scene.libre(q):
				p = q
				break
	_points[nom] = p
	return p


var sans_paroles := false   # l'essai automatique : personne ne l'aborde pendant qu'il mesure


func _maj_interlocuteur() -> void:
	if not scene or sans_paroles or _part or scene.get("en_depart") or (scene.get("arrive") == false and not essai_auto):
		return
	var ici := _position_joueur()
	if ici == Vector2.INF:
		return
	# Qui a une affaire pour nous (en rouge sur le plan M) passe avant son voisin : au caravansérail,
	# Righas, assis à côté de Rimbaud, gardait la parole pendant que « À faire » disait Rimbaud.
	var voulus: Dictionary = _rue().marques(jeu) if _rue() != null else {}
	if _avec != "":
		if ici.distance_to(_point(_avec)) <= portee(_avec) + PORTEE_FIN - PORTEE and not _voisin_attendu(ici, voulus):
			return
		_quitter()
	_venir_a_nous(ici)
	var proche := ""
	var d := 1.0   # part de la portée de chacun : le plus proche, à portée égale
	for nom in _candidats():
		var dd := ici.distance_to(_point(nom)) / portee(nom)
		if dd > 1.0:
			continue
		# Le plan M nous mène à quelqu'un : ceux qu'on croise ne nous arrêtent pas en route
		# (Righas prenait la parole deux pas avant Rimbaud, et la marche s'arrêtait là)
		if not _chemin.is_empty() and _chemin[-1].distance_to(_point(nom)) > portee(nom):
			continue
		if _attendu(nom, voulus):
			dd *= 0.55
		if dd <= d:
			proche = nom
			d = dd
	if proche == "" or _dialogue_bloquant() or _bandeau_ouvert():
		return
	_avec = proche
	# Règle 14 (ordres convenus avec Codex, #81) : la personne se tourne vers le joueur et parle ;
	# le marchand présente sa marchandise. Sans effet tant que la scène ne connaît pas l'ordre.
	_ordre("regarder", [proche, "joueur"])
	_ordre("parler", [proche, true])
	if proche in MARCHANDS.values():
		_ordre("presenter", [proche, VENTES.get(proche, "")])
	Rencontre.ouverte_en_approchant = true
	match proche:
		"said", "abdi":
			port.ouvrir_marche()
		"bardey":
			if Quete.agence_ouverte(jeu):
				Quete.ouvrir_agence(jeu)
			else:
				Quete.agence_fermee(jeu)
		_:
			_rue().parler(jeu, proche)
	Rencontre.ouverte_en_approchant = false


static func _attendu(nom: String, voulus: Dictionary) -> bool:
	return voulus.get("pnj_" + nom, [""])[0] == "quete"


func _voisin_attendu(ici: Vector2, voulus: Dictionary) -> bool:
	## On parle à quelqu'un qui n'a rien pour nous, et celui qui nous attend est à portée aussi
	if _attendu(_avec, voulus) or _avec in MARCHANDS.values() or _avec == "bardey":
		return false
	for nom in _candidats():
		if nom != _avec and _attendu(nom, voulus) and ici.distance_to(_point(nom)) <= portee(nom) - 0.1:
			return true
	return false


func _fermer_bandeaux() -> void:
	var e: Control = port.etal
	if e != null and e.visible and e.en_scene and not e.en_partance:
		e.fermer()
	for r in _rencontres():
		if r.get_script() == Rencontre and r.marche_libre and r.de_proximite:
			r.get_parent().queue_free()


## Ce que chaque marchand présente (ordre « presenter »)
const VENTES := {"said": "dattes", "abdi": "cafe"}


## Un ordre du jeu à la scène de Codex (règle 14) : envoyé seulement si la scène le connaît
func _ordre(nom: String, args: Array) -> void:
	if scene and scene.has_method(nom):
		scene.callv(nom, args)


var _retour := {}  # nom → elle rentre à sa place : on lui rend son cap quand elle y est
var _venu := {}   # nom → la personne s'est déjà avancée vers nous pour cette affaire


func _venir_a_nous(ici: Vector2) -> void:
	## Gwendal (0.14.10) : « il attend, s'avance vers moi, parle, puis repart à pied ».
	## Qui a une affaire à proposer fait les derniers pas vers le capitaine (une fois par affaire).
	var rue = _rue()
	if rue == null or not rue.has_method("affaire") or _avec != "" or _dialogue_bloquant():
		return
	var acteurs: Dictionary = scene.get_meta("acteurs_du_jeu", {})
	for nom in acteurs:
		var a: Node3D = acteurs[nom]
		if not is_instance_valid(a) or not a.visible or not a.has_method("aller_vers") or a.en_marche():
			continue
		var dd := ici.distance_to(Vector2(a.global_position.x, a.global_position.z))
		# Venue vers nous, mais on est reparti sans lui parler : elle regagne sa place
		var place: Node3D = scene.get_node_or_null("Reperes/place_" + nom)
		if place and dd > 5.0 and a.global_position.distance_to(place.global_position) > 0.3:
			_ordre("aller_vers", [nom, "place_" + nom])
			continue
		var affaire: String = rue.affaire(jeu, nom)
		if affaire == "" or _venu.get(nom, "") == affaire:
			continue
		if dd > PORTEE + 0.2 and dd < 4.5:
			_venu[nom] = affaire
			_ordre("aller_vers", [nom, "joueur"])


func _quitter() -> void:
	## On s'éloigne : le bandeau de cette personne s'efface
	if _avec != "":
		_ordre("parler", [_avec, false])
		_ordre("regarder", [_avec, ""])
		# Elle retourne à sa place, à pied (Codex : aller_vers)
		var a = scene.get_meta("acteurs_du_jeu", {}).get(_avec)
		if is_instance_valid(a) and a.has_method("aller_vers") and scene.get_node_or_null("Reperes/place_" + _avec):
			var rep: Node3D = scene.get_node("Reperes/place_" + _avec)
			if a.global_position.distance_to(rep.global_position) > 0.3:
				_retour[_avec] = true
				_ordre("aller_vers", [_avec, "place_" + _avec])
	_avec = ""
	var e: Control = port.etal
	if e != null and e.visible and e.en_scene and not e.en_partance and not (e.bilan and e.bilan.visible):
		e.fermer()
	for r in _rencontres():
		if r.get_script() == Rencontre and r.marche_libre and r.de_proximite:
			r.get_parent().queue_free()


func _unhandled_input(e: InputEvent) -> void:
	## Les mêmes commandes dans tous les ports (revue, 76) : clic ou Entrée pour accoster, double-clic
	## pour marcher jusqu'à un endroit. Aden les a déjà dans sa scène ; ici, pour les autres.
	if scene == null or _part or scene.get("plan") is CanvasItem or (plan_ciel and plan_ciel.visible):
		return
	var clic: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	var entree: bool = e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ENTER, KEY_KP_ENTER]
	if scene.get("arrive") == false:
		if (clic or entree) and not scene.get("en_depart") and not scene.get("attente_rade"):
			get_viewport().set_input_as_handled()
			scene.accoster()
	elif clic and e.double_click and not bloque and not scene.get("en_depart"):
		_marcher_au_clic(e.position)


func _marcher_au_clic(ou: Vector2) -> void:
	var cam := get_viewport().get_camera_3d()
	var ici := _position_joueur()
	if cam == null or plan_ciel == null or ici == Vector2.INF:
		return
	var de := cam.project_ray_origin(ou)
	var vers := cam.project_ray_normal(ou)
	var c = scene.get("capitaine")
	var sol: float = c.global_position.y if c is Node3D and c.visible else de.y - 1.65
	if vers.y > -0.02:
		return   # le ciel, ou bien trop loin
	var p := de + vers * ((sol - de.y) / vers.y)
	var but := Vector2(p.x, p.z)
	if but.distance_to(ici) > 60.0:
		return
	var points: Array = plan_ciel.chemin(ici, but, 0.8)
	if not points.is_empty():
		marcher_vers(points)


func _unhandled_key_input(e: InputEvent) -> void:
	if scene == null:
		return
	if plan_ciel and plan_ciel.visible and e is InputEventKey and e.pressed and not e.echo:
		var n := -1
		if e.keycode >= KEY_1 and e.keycode <= KEY_9:
			n = e.keycode - KEY_1
		elif e.keycode >= KEY_KP_1 and e.keycode <= KEY_KP_9:
			n = e.keycode - KEY_KP_1
		if n >= 0:
			get_viewport().set_input_as_handled()
			plan_ciel.choisir(n)
		if e.keycode == KEY_ESCAPE or (e.keycode == KEY_M and not (scene.get("plan") is CanvasItem)):
			if not (scene.get("plan") is CanvasItem):
				get_viewport().set_input_as_handled()
				plan_ciel.fermer()   # Zeila : notre plan se ferme lui-même
			return    # Aden : la scène ferme son plan (et donc le nôtre), sans quitter le port
	# Zeila : M ouvre notre plan (Aden a la touche M de Codex)
	if plan_ciel and not plan_ciel.visible and not (scene.get("plan") is CanvasItem) and e is InputEventKey \
			and e.pressed and not e.echo and e.keycode == KEY_M and not bloque and scene.get("arrive") != false:
		get_viewport().set_input_as_handled()
		_fermer_bandeaux()
		_avec = ""
		_chemin.clear()
		plan_ciel.ouvrir()
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == TOUCHE_DEPART and depart_possible():
		get_viewport().set_input_as_handled()
		_partir()
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE and not bloque:
		get_viewport().set_input_as_handled()
		_echap()


func _echap() -> void:
	## Échap ferme le bandeau ouvert. Il ne quitte plus la vue 3D : derrière, l'ancien port peint
	## montrait une autre ville, d'où l'on ne pouvait plus redescendre (revue, défauts 9 et 40).
	## Rien d'ouvert : la pause du jeu, d'où l'on peut quitter (ecran.gd).
	if bloque or scene == null:
		return
	if _bandeau_ouvert():
		_fermer_bandeaux()
		return
	Ecran.ouvrir()


## Partir (Gwendal, 21 déc., 17 h) : dans le bandeau bleu de la scène, avec les autres commandes.
## Partout à terre : « B  Départ ». Près du sambouk : « Votre sambouk est prêt · B  Prendre la mer ».
## Avant, toucher le bateau faisait partir tout de suite.
const TOUCHE_DEPART := KEY_B
var bouton_depart: Button   # pour la souris : en bas à droite, toujours là à terre
var pret := false            # on est près du sambouk : le bandeau propose de prendre la mer
var _ou_pret := Vector2.INF


func _demander_depart() -> void:
	if _part:
		return
	pret = true
	_ou_pret = _position_joueur()


func _position_joueur() -> Vector2:
	var p = scene.get("position_sol") if scene else null
	return p if p is Vector2 else Vector2.INF


func depart_possible() -> bool:
	return not bloque and not _part and (accoste or not en_arrivant or essai_auto) \
		and not scene.get("en_depart") and not scene.get("attente_rade")


func _maj_bandeau() -> void:
	## Après la scène (process_priority) : on ajoute le départ au texte qu'elle vient d'écrire
	if pret:
		var p := _position_joueur()
		if p != Vector2.INF and _ou_pret != Vector2.INF and p.distance_to(_ou_pret) > 1.5:
			pret = false
	var comptoir: bool = _bandeau_ouvert()
	if plan_ciel and plan_ciel.visible:
		bouton_depart.visible = false
		var mm = _message()
		if mm is Label:
			mm.visible = false
		return
	bouton_depart.visible = depart_possible() and (scene.get("arrive") != false or essai_auto) and not comptoir
	_ecrire_bandeau()
	var m = _message()
	if comptoir and m is Label:
		m.visible = false   # le bandeau du comptoir prend sa place
		return
	if not (m is Label) or not m.visible or not depart_possible() or (scene.get("arrive") == false and not essai_auto):
		return
	if pret:
		m.text = "Votre sambouk est prêt    ·    B   Prendre la mer"
	elif not m.text.ends_with("B   Départ"):
		m.text += "      B   Départ"
	m.reset_size()
	var vue: Vector2 = Vector2(1280, 720) if m == bandeau_commandes else get_viewport().get_visible_rect().size
	m.position.x = (vue.x - m.size.x) / 2


var _part := false


## Le bandeau bleu des commandes, en bas (Gwendal, 22 déc. : « plus de bandeau bleu de
## direction » à Zeila). Aden a le sien (scene.message) ; sinon le jeu pose le sien.
var bandeau_commandes: Label
const LIEUX_ZEILA := {
	"porte_abdi": "Échoppe d'Abdi    ·    café de Harar",
	"porte_caravanserail": "Caravansérail    ·    les caravanes de Harar",
	"porte_gouverneur": "Maison d'Abou Bakr pacha, gouverneur",
}


func _message() -> Label:
	if scene and scene.get("message") is Label:
		return scene.get("message")
	return bandeau_commandes


func _ecrire_bandeau() -> void:
	if scene == null or scene.get("message") is Label:
		return
	if bandeau_commandes == null:
		bandeau_commandes = Label.new()
		bandeau_commandes.add_theme_stylebox_override("normal", Style.bandeau_bleu(10))
		bandeau_commandes.add_theme_font_override("font", Style.police_texte())
		bandeau_commandes.add_theme_font_size_override("font_size", 19)
		bandeau_commandes.add_theme_color_override("font_color", Color(1, 0.95, 0.85))
		bandeau_commandes.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bandeau_commandes)
	var nom: String = Geo.PORTS[port.port_id].nom
	var txt := "%s    ·    1880       ↑ ↓   Marcher      ← →   Tourner      V   Vue      M   Plan      C   Carnet" % nom.to_upper()
	if scene.get("en_depart"):
		txt = "Départ de %s       Espace   Passer" % nom
	elif scene.get("arrive") == false:
		txt = "RADE DE %s    ·    1880        La barque vous mène à terre        Clic ou Entrée   Accoster" % nom.to_upper()
	else:
		var ici := _position_joueur()
		if port.port_id == "zeila" and ici != Vector2.INF:
			for rep in LIEUX_ZEILA:
				var n: Node = scene.get_node_or_null("Reperes/" + rep)
				if n is Node3D and ici.distance_to(Vector2(n.global_position.x, n.global_position.z)) < 5.0:
					txt = LIEUX_ZEILA[rep] + "          ↑   Avancer      V   Vue      C   Carnet"
					break
	bandeau_commandes.text = txt
	bandeau_commandes.visible = true
	bandeau_commandes.reset_size()
	bandeau_commandes.position = Vector2((1280 - bandeau_commandes.size.x) / 2, 720 - 92)

func _partir() -> void:
	if _part:
		return
	pret = false
	bouton_depart.visible = false
	_part = true
	bloque = true
	# On quitte la personne avec qui l'on parlait : son bandeau restait ouvert, et sa réponse se
	# notait en pleine mer (journal du 23 déc.)
	_quitter()
	_fermer_bandeaux()
	if scene and scene.has_method("partir") and scene.has_signal("parti") and not essai_auto:
		scene.partir()
		await scene.parti
	port.prendre_la_mer()


var _f8_ms := -10000


func _input(e: InputEvent) -> void:
	if scene == null:
		return
	# F8 : le moteur de rendu du prochain lancement (auto → ultra → compatible)
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F8:
		var c := ConfigFile.new()
		c.load("user://reglages.cfg")
		if c.get_value("image", "sans_ultra", false):
			jeu.port.annoncer("Le rendu Ultra demande une carte graphique plus récente. Rien n'a changé.")
			return
		var dits := {"auto": "automatique (Ultra si la carte le permet)", "ultra": "Ultra (Forward+)", "compatible": "compatible (vieux PC)"}
		var ordre := ["auto", "ultra", "compatible"]
		var m: String = ordre[(ordre.find(str(c.get_value("image", "moteur", "auto"))) + 1) % 3]
		# Une touche pressée par erreur ne change rien : il faut appuyer deux fois
		if Time.get_ticks_msec() - _f8_ms > 5000:
			_f8_ms = Time.get_ticks_msec()
			jeu.port.annoncer("Changer le rendu au prochain lancement : %s ? Encore F8 pour confirmer." % dits[m])
			return
		_f8_ms = -10000
		c.set_value("image", "moteur", m)
		c.save("user://reglages.cfg")
		jeu.port.annoncer("Rendu au prochain lancement : " + dits[m])
	# Essai de fluidité (Gwendal, 22 déc. : F7 8 i/s, F6 16, F7 vers la mer 10) : F9 coupe
	# un élément à la fois pour savoir lequel coûte sur le Latitude. Rien n'est retenu.
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F10 and not _banc_en_cours:
		_banc_fluidite(e.shift_pressed)
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F12 and not _banc_en_cours:
		_essai_ombres = (_essai_ombres + 1) % ESSAIS_OMBRES.size()
		var o: Array = ESSAIS_OMBRES[_essai_ombres]
		_regler_ombres(o[1], o[2])
		jeu.port.annoncer("Essai F12 (%d/%d) : %s. F12 pour comparer." % [_essai_ombres + 1, ESSAIS_OMBRES.size(), o[0]])
		Journal.noter("F12 : %s." % o[0])
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F9:
		_essai_image = (_essai_image + 1) % ESSAIS_IMAGE.size()
		_appliquer_essai(ESSAIS_IMAGE[_essai_image])
	# Retenir le choix léger / détaillé du port (touches de Codex F6 et F7)
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_F6, KEY_F7]:
		var c := ConfigFile.new()
		c.load("user://reglages.cfg")
		c.set_value("image", "port_leger", e.keycode == KEY_F6)
		c.save("user://reglages.cfg")


const Esquive := preload("res://art/bibliotheque/personnages/esquive.gd")


func _exit_tree() -> void:
	Ecran.remplir(false)
	Esquive.joueur = Vector2.INF
	Esquive.sol = Callable()
	get_viewport().scaling_3d_scale = 1.0
	# Les essais d'ombres (F9, F12) ne survivent pas au port
	if _essai_ombres != 0 or _essai_image != 0:
		_regler_ombres(0, false)
	if _essai_image != 0 or _banc_en_cours:
		get_viewport().disable_3d = false
		get_viewport().canvas_cull_mask = 0xFFFFFFFF
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
