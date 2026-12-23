extends Control
## L'étal du marchand, en vue directe : on clique sur ses sacs pour acheter,
## sur les nôtres pour vendre. Pas de panneau : le marchand parle dans une bulle.
## Images de Codex (art/etals/<port>/fond.png, marchand.png, marchandise.png, art/etals/sac.png)
## prises toutes seules si elles existent ; sinon, une échoppe provisoire.

signal ferme

const Sons := preload("res://scripts/sons.gd")

var port: Node          # le port, qui tient acheter() et vendre()
## Commerce direct dans le port en 3D (Gwendal, 21 déc. 14 h 28) : plus de fenêtre peinte.
## On voit la vraie échoppe de Codex ; on clique sur les paniers du marchand pour acheter,
## sur nos sacs pour vendre. La scène peut fournir marchandise_<lieu> (Marker3D) pour
## caler la zone des paniers, et pose_marchand(lieu, pose) pour faire parler son marchand.
var en_scene := false
var scene3d: Node
var lieu3d := ""
var jeu: Node
var port_id := "aden"
var m: Dictionary

var tex_fond: Texture2D
var tex_marchand: Texture2D
var tex_marchandise: Texture2D
var icones := {}
var piles := {}
var lueur: Texture2D

var bulle: PanelContainer
var bulle_nom: Label
var bulle_texte: Label
var bulle_savoir: Label
var retour: Button

var survol := ""          # "lui", "nous" ou ""
var appui := -1.0          # durée du clic maintenu
var repetition := 0.0
var t := 0.0
var secousse_lui := 0.0
var secousse_nous := 0.0

# Les zones de l'image (1280×720)
const ZONE_LUI_PEINTE := Rect2(150, 470, 470, 200)
var ZONE_LUI := ZONE_LUI_PEINTE   # devient la zone des paniers à l'écran dans le port en 3D
const ZONE_NOUS := Rect2(790, 430, 450, 180)   # la cargaison, au-dessus de nos lots (#62)
const PORTRAIT := Rect2(120, 40, 352, 440)


func _ready() -> void:
	size = Vector2(1280, 720)   # écran du jeu (parent : CanvasLayer, pas d'ancres)
	mouse_filter = Control.MOUSE_FILTER_STOP
	m = Reglages.MARCHES[port_id].duplicate()   # « achete » change selon notre cargaison (Zeila)
	lueur = Style.lueur()
	for sorte in Reglages.MARCHANDISES:
		icones[sorte] = _charger("res://art/icones/%s.png" % sorte)
		if icones[sorte] == null:
			icones[sorte] = _charger("res://donnees/icones/%s.png" % sorte)   # icône provisoire
	if icones.get("sel") == null and icones.get("cafe") != null:
		icones["sel"] = _sac_blanchi(icones["cafe"])   # en attendant l'icône de Codex (#36)
	icones["thaler"] = _charger("res://art/icones/thaler.png")
	icones["hausse"] = _charger("res://art/icones/hausse.png")
	icones["baisse"] = _charger("res://art/icones/baisse.png")
	# L'air de l'échoppe : rayons du dehors, poussière, coins dans l'ombre (sous la bulle et les boutons)
	atmosphere = Control.new()
	atmosphere.size = Vector2(1280, 720)
	atmosphere.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	atmosphere.material = add
	atmosphere.draw.connect(_dessiner_atmosphere)
	add_child(atmosphere)
	var vignette := TextureRect.new()
	vignette.texture = _vignette()
	vignette.size = Vector2(1280, 720)
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vignette)
	# La bulle du marchand
	bulle = PanelContainer.new()
	var st: StyleBox = Style.parchemin(14, 0.96)   # bleu nuit, comme tous les bandeaux (Gwendal, 18 h 22)
	bulle_peinte = false
	bulle.add_theme_stylebox_override("panel", st)
	bulle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bulle.position = Vector2(520, 60)
	bulle.custom_minimum_size = Vector2(620, 0)
	add_child(bulle)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	bulle.add_child(vb)
	bulle_nom = Style.label(m.marchand, 24, true)
	vb.add_child(bulle_nom)
	bulle_texte = Style.label("", 21, false, Style.ENCRE)
	bulle_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bulle_texte.custom_minimum_size = Vector2(588, 0)
	vb.add_child(bulle_texte)
	bulle_savoir = Style.label("", 17, false, Style.ENCRE_DOUCE)
	bulle_savoir.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bulle_savoir.custom_minimum_size = Vector2(588, 0)
	vb.add_child(bulle_savoir)
	_creer_lots()
	retour = Style.bouton("‹  Retour au port", 20, "retour")
	retour.position = Vector2(24, 638)
	retour.pressed.connect(fermer)
	add_child(retour)
	accueillir()


func _sac_blanchi(tex: Texture2D) -> Texture2D:
	# Le sac de café, rempli de sel : on blanchit son contenu (les couleurs sombres)
	var img := tex.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.1 and c.get_luminance() < 0.42:
				var l := 0.80 + 0.2 * c.get_luminance()
				img.set_pixel(x, y, Color(l, l, l * 0.97, c.a))
	return ImageTexture.create_from_image(img)


var _peint := false


func _charger_peinture() -> void:
	## L'échoppe peinte ne se lit qu'en l'ouvrant : dans un port en 3D on commerce dans la vraie
	## boutique, et ces images prenaient 8 Mo de la carte graphique pour rien.
	if _peint:
		return
	_peint = true
	var dossier := "res://art/etals/%s/" % port_id
	tex_fond = _charger(dossier + "fond.png")
	# Décision de Claude (nuit du 21 déc.) : quand l'échoppe a son fond peint, on le garde.
	# Les plans Blender de #50 donnent la même boutique aux quatre ports ; ils ne servent
	# que là où il n'y a pas de fond peint.
	tex_marchand = _charger(dossier + "marchand.png")
	tex_marchandise = _charger(dossier + "marchandise.png")
	if tex_marchand == null:
		tex_marchand = _charger("res://art/portraits/%s.png" % m.get("portrait", ""))
	if tex_marchand == null:
		tex_marchand = _charger("res://art/portraits/abdi.png")   # en attendant le portrait de Codex (#53)
	# Échoppe en plans (rendus Blender de Codex, ticket #46) : calage.json → "plans", et poses du marchand
	if tex_fond == null and FileAccess.file_exists(dossier + "calage.json"):
		var cal = JSON.parse_string(FileAccess.get_file_as_string(dossier + "calage.json"))
		if cal is Dictionary:
			for pl in cal.get("plans", []):
				var tx := _charger(dossier + str(pl.get("fichier", "")))
				if tx:
					var coin: Array = pl.get("coin", [0, 0])
					plans_etal.append({"tex": tx, "coin": Vector2(coin[0], coin[1]), "profondeur": float(pl.get("profondeur", 0.0)), "devant": bool(pl.get("devant", false))})
	for pose in ["repos", "salut", "propose", "accord", "refus", "adieu"]:
		var tp := _charger(dossier + "marchand_%s.png" % pose)
		if tp:
			poses[pose] = tp
	for id in Reglages.MARCHES:
		piles[Reglages.MARCHES[id].vend] = _charger("res://art/etals/%s/marchandise.png" % id)


func _charger(chemin: String) -> Texture2D:
	return load(chemin) if ResourceLoader.exists(chemin) else null


func _jour() -> float:
	return jeu.jour() if jeu else 0.0


func prix_lui() -> int:
	return jeu.commerce.prix_vente(port_id, _jour()) if jeu else m.prix_vente


func prix_nous() -> int:
	return jeu.commerce.prix_achat(port_id, _jour(), m.achete) if jeu else m.prix_achat


func _choisir_achat() -> void:
	## Zeila achète dattes et sel : on propose la sorte qu'on a le plus en cale
	if jeu == null:
		return
	var meilleure: String = Reglages.MARCHES[port_id].achete
	for sorte in Reglages.sortes_achetees(port_id):
		if jeu.cale.get(sorte, 0) > jeu.cale.get(meilleure, 0):
			meilleure = sorte
	if meilleure != m.achete:
		m.achete = meilleure
		m.prix_achat = Reglages.prix_achat_de(port_id, meilleure)


func _humeur_du_marche() -> String:
	if not jeu:
		return ""
	var phrases := []
	var t1: int = jeu.commerce.tendance(port_id, m.vend, _jour())
	var t2: int = jeu.commerce.tendance(port_id, m.achete, _jour())
	const RARE := {"dattes": "Les dattes sont rares ces jours-ci, elles sont chères.", "cafe": "Le café est rare ces jours-ci, il est cher.", "sel": "Les caravanes du lac Assal tardent : le sel est cher.", "peaux": "Les caravanes de l'Ogaden tardent : les peaux sont chères."}
	const BRADE := {"dattes": "J'ai trop de dattes, je les brade !", "cafe": "J'ai trop de café, je le brade !", "sel": "Une grande caravane de sel est arrivée : je le brade !", "peaux": "Toute la brousse est venue à la foire : je brade mes peaux !"}
	const DEMANDE := {"dattes": "Les dattes se vendent bien en ce moment.", "cafe": "Le café se vend bien en ce moment.", "sel": "Les caravanes de Harar réclament du sel.", "peaux": "Les maisons d'Aden réclament des peaux pour l'Amérique."}
	const BOUDE := {"dattes": "Les dattes se vendent moins bien que d'habitude.", "cafe": "Le café se vend moins bien que d'habitude.", "sel": "Le sel se vend moins bien que d'habitude.", "peaux": "Les peaux se vendent moins bien que d'habitude."}
	if t1 > 0:
		phrases.append(RARE[m.vend])
	elif t1 < 0:
		phrases.append(BRADE[m.vend])
	if t2 > 0:
		phrases.append(DEMANDE[m.achete])
	elif t2 < 0:
		phrases.append(BOUDE[m.achete])
	if jeu.commerce.baisse(port_id, _jour()) > 0:
		phrases.append("On m'en a déjà beaucoup vendu, je paie moins.")
	return " ".join(phrases)


func accueillir() -> void:
	## Trois choses au plus, les plus utiles d'abord : il parlait six fois de suite et disait deux fois
	## la même (la foire de Berbera), dans un pavé que personne ne lit
	var dires: Array[String] = []
	if jeu:
		var P := preload("res://scripts/palier.gd")
		var nouvelle: String = preload("res://scripts/quete_bardey.gd").mot_de_said(jeu) if port_id == "aden" else ""
		# Ce qu'il sait des autres ports : à écouter avant de remplir sa cale (règle du commerce)
		for b: Dictionary in jeu.commerce.bruits(port_id, _jour()):
			jeu.retenir_bruit(b, port_id)   # toujours gardé dans « Les marchés du golfe »
			if nouvelle.contains(Geo.PORTS[str(b.cle).get_slice(":", 0)].nom):
				continue                    # l'histoire en cours en parle déjà
			dires.append(b.texte)
			break
		if nouvelle != "":
			dires.append(nouvelle)
		# Palier 1, acte II : ce que le marchand sait de vous, et ce que ça change à ses prix
		var trace: String = P.mot_du_marchand(jeu, port_id)
		if trace != "":
			dires.append(trace)
	var humeur := _humeur_du_marche()
	if humeur != "" and dires.size() < 2:
		dires.append(humeur)
	# La première fois, il se présente et dit où revendre ce qu'il vend (le sel de Houmed)
	# (la bulle se refait quand le port se met à jour : la « première fois » dure le temps de la lire)
	var connu := false
	if jeu:
		var quand: int = jeu.quete.get_or_add("connu_" + port_id, Time.get_ticks_msec())
		connu = Time.get_ticks_msec() - quand > 30000
	if not connu:
		var ou: Array = []
		for autre in Geo.PORTS:
			if autre != port_id and Reglages.prix_achat_de(autre, m.vend) > 0:
				ou.append(Geo.PORTS[autre].nom)
		dires = dires.slice(0, 1)
		if ou.size() > 0:
			dires.push_front("Revente à %s." % Reglages.liste(ou))
	if dires.is_empty() or not connu:
		dires.push_front(str(m.get("mot", "")))
	if not en_scene:
		# Le tableau peint n'a pas de bandeau : le prix se dit
		var nom: String = Reglages.MARCHANDISES[m.vend]
		dires.insert(1, "%s · %s le %s." % [nom.left(1).to_upper() + nom.substr(1), Reglages.thalers(prix_lui()), Reglages.unite(m.vend)])
	_dire("\n".join(dires.slice(0, 4)))


# ---------- Le marchand parle : il accueille, propose, acquiesce, refuse, prend congé ----------
# Formules d'Aden (arabe) et de Zeila (somali). Voix de Codex dans art/sons/voix/<marchand>_<moment>_<n>.ogg
const PAROLES := {
	"said": {
		"accord": ["Tayyib ! Marché conclu, capitaine.", "Que Dieu bénisse ce marché.", "C'est entendu, mes garçons les portent à votre barque."],
		"vente": ["Tayyib ! Je prends votre marchandise.", "Que Dieu bénisse ce marché.", "Mes garçons vont tout chercher à votre barque."],
		"propose": ["Goûtez-moi ça, capitaine : elles fondent dans la bouche.", "Pour vous, je fais un prix d'ami."],
		"refus": ["Ah, capitaine… on ne peut pas tout avoir.", "Revenez quand vous aurez de quoi, la porte reste ouverte."],
		"adieu": ["Ma'a salama, capitaine ! Bon vent jusqu'à Zeila.", "Allez en paix, et revenez-moi vite."],
	},
	"houmed": {
		"accord": ["Inch'Allah, c'est conclu.", "Bien, capitaine. Le sel ne pourrit jamais.", "Entendu. Mes hommes chargent votre barque."],
		"vente": ["Inch'Allah, c'est conclu.", "Bien, capitaine. Mes hommes déchargent votre barque."],
		"propose": ["Tâtez ce sel : il vient du lac Assal, à deux jours d'ici.", "Le sel paie tout, jusqu'au Choa."],
		"refus": ["Pas cette fois, capitaine.", "Il vous faut de la place et des thalers."],
		"adieu": ["Ma'a salama, capitaine ! Que Dieu garde votre voile.", "Allez en paix, et ramenez-moi des dattes."],
	},
	"jama": {
		"accord": ["Haa, waa hagaag ! C'est conclu.", "Bien, capitaine. De bonnes peaux, bien sèches.", "Entendu. Mes garçons les portent à la barque."],
		"vente": ["Haa, waa hagaag ! C'est conclu.", "Bien, capitaine. Mes garçons déchargent votre barque."],
		"propose": ["Touchez-les : pas un trou, pas un ver.", "Toute la brousse vient vendre ici l'hiver, capitaine."],
		"refus": ["Pas cette fois, capitaine.", "Il faut de la place et des thalers."],
		"adieu": ["Nabad gelyo, capitaine ! Que le vent vous porte.", "Allez en paix. Revenez avant la fin de la foire."],
	},
	"abdi": {
		"accord": ["Haye ! C'est fait.", "Mahadsanid, capitaine. Bon café, bon marché.", "Entendu. Mes porteurs s'en occupent."],
		"vente": ["Haye ! C'est fait.", "Mahadsanid, capitaine. Mes porteurs vont décharger."],
		"propose": ["Sentez-le : c'est le café des collines de Harar.", "Le meilleur café de la côte, capitaine."],
		"refus": ["Pas aujourd'hui, capitaine.", "Il faut de la place et des thalers, capitaine."],
		"adieu": ["Nabad gelyo, capitaine ! Que la mer soit calme.", "Allez en paix. Mes amitiés à Aden."],
	},
}

var _voix_avant := {}
var voix: AudioStreamPlayer
var regard := Vector2.ZERO     # -1..1 : d'où l'on regarde l'échoppe (relief par plans)
var atmosphere: Control
var plans_etal: Array = []     # [{tex, coin, profondeur 0 (loin) → 1 (près), devant}]
var poses := {}                # pose → image du marchand (même cadre que marchand.png)
var pose := "repos"
var pose_jusqu_a := 0.0
var parle := 0.0          # le marchand anime ses lèvres et sa tête quand il parle


func _parler(moment: String, texte_aussi := false, attente := 0.0) -> void:
	var qui: String = m.get("portrait", "")
	var p: Dictionary = PAROLES.get(qui, {})
	if attente > 0.0 and t - float(_voix_avant.get(moment, -99.0)) < attente:
		return
	_voix_avant[moment] = t
	parle = 0.9
	if poses.has(moment):
		pose = moment
		pose_jusqu_a = t + 1.8
	if en_scene and is_instance_valid(scene3d) and scene3d.has_method("pose_marchand"):
		scene3d.pose_marchand(lieu3d, moment)
	if texte_aussi and p.has(moment):
		var phrases: Array = p[moment]
		_dire(phrases[randi() % phrases.size()])
	var n := 1 + randi() % 3
	for essai in [n, 1]:
		var nom := "voix/%s_%s_%d" % [qui, moment, essai]
		if ResourceLoader.exists("res://art/sons/%s.ogg" % nom):
			# Une seule réplique à la fois (conseil de Codex) : la nouvelle coupe l'ancienne
			if voix == null:
				voix = AudioStreamPlayer.new()
				add_child(voix)
			voix.stop()
			voix.stream = Sons.charger(nom)
			# Garder les voix à environ 7 LU au-dessus de la rade.
			voix.volume_db = -7.0 if qui == "jama" else (-13.0 if qui == "houmed" else -10.0)
			voix.play()
			return


func _phrase(moment: String) -> String:
	var phrases: Array = PAROLES.get(m.get("portrait", ""), {}).get(moment, [""])
	return phrases[randi() % phrases.size()]


func _dire(texte: String) -> void:
	if bulle_texte.text != texte and is_inside_tree():
		# La bulle se gonfle un instant : on voit qu'il vient de parler
		bulle.pivot_offset = Vector2(0, bulle.size.y * 0.5)
		bulle.scale = Vector2(0.97, 0.97)
		create_tween().tween_property(bulle, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bulle_texte.text = texte
	bulle_savoir.text = _savoir()
	if en_scene:
		bulle.size = Vector2.ZERO   # la bulle épouse sa phrase
		bulle.reset_size()


func _pas_preneur() -> String:
	## Le marchand ne veut pas de notre cargaison : il dit où la porter
	var phrases: Array = []
	for sorte in jeu.cale:
		if int(jeu.cale[sorte]) <= 0 or Reglages.prix_achat_de(port_id, sorte) > 0:
			continue
		var ou: Array = []
		for autre in Geo.PORTS:
			if autre != port_id and Reglages.prix_achat_de(autre, sorte) > 0:
				ou.append(Geo.PORTS[autre].nom)
		var art: String = Reglages.ARTICLES[sorte][0]
		phrases.append("%s ? Je n'en veux pas : portez-les à %s." % [art.left(1).to_upper() + art.substr(1), " ou à ".join(ou)] if sorte in ["dattes", "peaux"]
			else "%s ? Je n'en veux pas : portez-le à %s." % [art.left(1).to_upper() + art.substr(1), " ou à ".join(ou)])
	phrases.append("Moi, j'achète %s." % Reglages.liste(Reglages.sortes_achetees(port_id).map(func(x): return Reglages.ARTICLES[x][0])))
	return " ".join(phrases)


func _savoir() -> String:
	# Ce que le capitaine sait des autres ports : qui vend quoi, qui achète quoi, et les prix vus
	var lignes: Array = []
	for autre in Geo.PORTS:
		if autre == port_id:
			continue
		var ma: Dictionary = Reglages.MARCHES[autre]
		var vu: bool = jeu != null and jeu.prix_vus.has(autre)
		var pv: Dictionary = jeu.prix_vus[autre] if vu else {}
		var achats: Array = []
		for sorte in Reglages.sortes_achetees(autre):
			var prix := ""
			if vu and sorte == ma.achete:
				prix = " %d" % pv.achete
			elif vu:
				prix = " %d" % Reglages.prix_achat_de(autre, sorte)   # prix d'habitude pour l'achat d'appoint
			achats.append(Reglages.MARCHANDISES[sorte] + prix)
		var vente: String = Reglages.MARCHANDISES[ma.vend] + ((" %d" % pv.vend) if vu else "")
		var quand := ""
		if vu:
			var age := int(_jour()) - int(pv.jour)
			quand = " (aujourd'hui)" if age <= 0 else (" (hier)" if age == 1 else " (il y a %d jours)" % age)
		lignes.append("%s%s : vend %s · achète %s" % [Geo.PORTS[autre].nom, quand, vente, ", ".join(achats)])
	return "\n".join(lignes)


func fermer() -> void:
	if bilan_en_attente() and not (bilan and bilan.visible):
		montrer_bilan()
		return
	if bilan and bilan.visible:
		bilan.visible = false
	if en_partance:
		return
	en_partance = true
	_parler("adieu", true)
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	var tw := create_tween()
	tw.tween_interval(1.1)
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func():
		visible = false
		modulate.a = 1.0
		en_partance = false
		ferme.emit())


var en_partance := false


func ouvrir() -> void:
	if not en_scene:
		_charger_peinture()
	visible = true
	modulate.a = 1.0
	en_partance = false
	if bilan:
		bilan.visible = false
	_choisir_achat()
	accueillir()
	_parler("salut")


# ---------- Le bilan du voyage ----------

var bilan: PanelContainer
var vendu_ici := false


func bilan_en_attente() -> bool:
	return vendu_ici and jeu and jeu.voyage.sacs > 0


func montrer_bilan() -> void:
	var v: Dictionary = jeu.voyage
	jeu.numero_voyage += 1
	var net: int = v.recette - v.cout - v.frais
	var record: bool = net > jeu.meilleur_voyage
	var ancien: int = jeu.meilleur_voyage
	jeu.meilleur_voyage = maxi(jeu.meilleur_voyage, net)
	if bilan:
		bilan.queue_free()
	bilan = PanelContainer.new()
	var tex: Texture2D = null   # plus de parchemin pâle : le bilan prend le bleu des bandeaux
	if tex:
		var sb := StyleBoxTexture.new()
		sb.texture = tex
		sb.content_margin_left = 56
		sb.content_margin_right = 56
		sb.content_margin_top = 48
		sb.content_margin_bottom = 48
		bilan.add_theme_stylebox_override("panel", sb)
	else:
		var st := Style.parchemin(12, 0.98)
		st.content_margin_left = 36
		st.content_margin_right = 36
		st.content_margin_top = 24
		st.content_margin_bottom = 24
		bilan.add_theme_stylebox_override("panel", st)
	add_child(bilan)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	bilan.add_child(vb)
	vb.add_child(Style.label("Bilan du voyage n° %d" % jeu.numero_voyage, 28, true))
	var nom: String = Reglages.MARCHANDISES.get(v.sorte, "")
	var lignes := [
		["%d %s de %s vendus" % [v.sacs, Reglages.unite(v.sorte, v.sacs), nom], "+%d" % v.recette],
		["Ce qu'ils vous avaient coûté", "−%d" % v.cout],
		["Vivres et équipage (%s de mer)" % jeu.texte_jours(v.jours), "−%d" % v.frais],
	]
	var grille := GridContainer.new()
	grille.columns = 2
	grille.add_theme_constant_override("h_separation", 40)
	vb.add_child(grille)
	for l in lignes:
		grille.add_child(Style.label(l[0], 20, false, Style.ENCRE))
		var c := Style.label(l[1] + " thalers", 20, true, Style.ENCRE)
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grille.add_child(c)
	var filet := ColorRect.new()
	filet.color = Color(Style.ENCRE_DOUCE, 0.6)
	filet.custom_minimum_size = Vector2(0, 2)
	vb.add_child(filet)
	var g := Style.label("Gain net : %+d thalers" % net, 26, true, Color(0.18, 0.42, 0.16) if net >= 0 else Style.ROUGE)
	vb.add_child(g)
	var rec := "Votre meilleur voyage !" if record and ancien > -999999 else ("Premier voyage de la saison." if ancien <= -999999 else "Meilleur voyage jusque-là : %+d thalers." % ancien)
	vb.add_child(Style.label(rec, 18, false, Style.ENCRE_DOUCE))
	vb.add_child(Style.label(preload("res://scripts/palier.gd").ligne(jeu), 18, false, Style.ENCRE_DOUCE))
	var ok := Style.bouton("Continuer", 19)
	ok.pressed.connect(func(): bilan.visible = false)
	vb.add_child(ok)
	# Le voyage suivant commence
	jeu.voyage = {"recette": 0, "sacs": 0, "cout": 0, "frais": 0, "jours": 0.0, "sorte": ""}
	vendu_ici = false
	bilan.modulate.a = 0.0
	await get_tree().process_frame
	bilan.reset_size()
	bilan.position = (Vector2(1280, 720) - bilan.size) * 0.5
	create_tween().tween_property(bilan, "modulate:a", 1.0, 0.35)


# ---------- Les clics ----------

func _zone_vente() -> Rect2:
	# En cale mixte, un clic sur le café ne doit pas vendre le sel.
	if not jeu or jeu.cale.get(m.achete, 0) <= 0:
		return ZONE_NOUS
	var nb := 0
	var indice := 0
	for sorte in Reglages.MARCHANDISES:
		if jeu.cale.get(sorte, 0) > 0:
			if sorte == m.achete:
				indice = nb
			nb += 1
	if nb < 2:
		return ZONE_NOUS
	var pas := _pas_cale(nb)
	var x := ZONE_NOUS.get_center().x + (indice - nb * 0.5) * pas
	var y := _niveau_cale(ZONE_NOUS) + (16.0 if _cale_compacte(ZONE_NOUS) else 50.0)
	return Rect2(x, y, pas, ZONE_NOUS.end.y - y)


func _pas_cale(nb: int) -> float:
	return minf(264.0, 440.0 / nb)


func _cote(p: Vector2) -> String:
	if ZONE_LUI.has_point(p):
		return "lui"
	if ZONE_NOUS.has_point(p) and _zone_vente().has_point(p):
		return "nous"
	return ""


func _gui_input(e: InputEvent) -> void:
	if bilan and bilan.visible:
		return
	if e is InputEventMouseMotion:
		var p: Vector2 = e.position
		var avant := survol
		survol = _cote(p)
		if survol != avant:
			appui = -1.0
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if survol != "" else Control.CURSOR_ARROW
			_annoncer()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			survol = _cote(e.position)
		if e.pressed and survol != "":
			appui = 0.0
			repetition = 0.0
			_agir(1)
		elif not e.pressed:
			appui = -1.0


func _unhandled_key_input(e: InputEvent) -> void:
	# Les touches 1 à 3 achètent, 4 à 6 vendent (le chiffre est sur chaque bouton)
	if visible and bandeau and bandeau.visible and e is InputEventKey and e.pressed and not e.echo and not (bilan and bilan.visible):
		for b in b_achats + b_ventes:
			if e.keycode == KEY_0 + int(b.get_meta("touche")) and b.is_visible_in_tree() and not b.disabled:
				get_viewport().set_input_as_handled()
				b.pressed.emit()
				return
	if visible and e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		fermer()
		get_viewport().set_input_as_handled()


func _annoncer() -> void:
	if survol == "lui":
		# Le simple passage du pointeur ne coupe pas une phrase en cours.
		if not en_partance and (voix == null or not voix.playing):
			_parler("propose", false, 6.0)
		_dire("Un %s de %s ? %d thalers. Gardez le doigt appuyé pour en prendre plusieurs." % [Reglages.unite(m.vend), Reglages.MARCHANDISES[m.vend], prix_lui()])
	elif survol == "nous":
		var n: int = jeu.cale.get(m.achete, 0) if jeu else 0
		if n > 0:
			_dire("Votre %s ? Je vous en donne %d thalers pour ce %s. Plus vous m'en vendez d'un coup, moins je paie." % [Reglages.MARCHANDISES[m.achete], prix_nous(), Reglages.unite(m.achete)])
		elif jeu and jeu.sacs() > 0:
			_dire(_pas_preneur())
		else:
			_dire("Votre cale est vide, capitaine. Moi, j'achète %s." % Reglages.ARTICLES[m.achete][0])


func _agir(q: int) -> void:
	if survol == "lui":
		var prix_avant := prix_lui()
		var n: int = port.acheter(q)
		if n > 0:
			secousse_lui = 1.0
			# Gwendal (17 h 47) : l'acte sur sa ligne, puis la parole du marchand
			_dire("✓ Acheté : %d %s de %s, −%d thalers. %d à bord.\n%s" % [n, Reglages.unite(m.vend, n), Reglages.MARCHANDISES[m.vend],
				n * prix_avant, jeu.cale.get(m.vend, 0), _phrase("accord")])
			_parler("accord", false, 1.2)
		elif jeu.sacs() >= jeu.cale_max():
			_dire("Votre cale est pleine, capitaine. " + _phrase("refus"))
			_parler("refus", false, 2.0)
		else:
			_dire("Il vous manque des thalers, capitaine. " + _phrase("refus"))
			_parler("refus", false, 2.0)
	elif survol == "nous":
		var r: Array = port.vendre(q)
		if r[0] > 0:
			secousse_nous = 1.0
			vendu_ici = true
			var suivant := prix_nous()
			var reste: int = jeu.cale.get(m.achete, 0)
			# Gwendal (17 h 43) : « Le prochain, je vous le prends… » n'était pas clair
			var unite: String = Reglages.unite(m.achete)
			var phrase_prix := ""
			if reste > 0:
				phrase_prix = (" J'en ai beaucoup acheté : le %s suivant, je ne le paie plus que %d thalers." % [unite, suivant]) if suivant < r[1] / maxi(r[0], 1) \
					else " Le %s suivant, je le paie toujours %d thalers." % [unite, suivant]
			_dire("✓ Vendu : %d %s de %s, +%d thalers.\n%s%s" % [r[0], Reglages.unite(m.achete, r[0]), Reglages.MARCHANDISES[m.achete], r[1], _phrase("vente"), phrase_prix])
			_parler("accord", false, 1.2)
			jeu.verifier_but()
			if reste <= 0 and not jeu.fini:
				montrer_bilan()
		else:
			_annoncer()


func _process(delta: float) -> void:
	if not visible:
		return
	t += delta
	parle = maxf(0.0, parle - delta)
	# Le regard suit doucement la souris ; sans mouvement, la scène respire à peine
	var souris := get_local_mouse_position()
	var vise := ((souris - Vector2(640, 360)) / Vector2(640, 360)).clamp(Vector2(-1, -1), Vector2(1, 1))
	vise += Vector2(sin(t * 0.21), sin(t * 0.17) * 0.5) * 0.25
	regard = regard.lerp(vise, 1.0 - exp(-2.5 * delta))
	var cible: String = m.achete
	_choisir_achat()
	if survol == "nous" and (cible != m.achete or not _zone_vente().has_point(souris)):
		appui = -1.0
		survol = ""
		mouse_default_cursor_shape = Control.CURSOR_ARROW
	secousse_lui = maxf(0.0, secousse_lui - delta * 4.0)
	_maj_lots()
	secousse_nous = maxf(0.0, secousse_nous - delta * 4.0)
	# Clic maintenu : on continue, de plus en plus vite
	if appui >= 0.0 and survol != "" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		appui += delta
		if appui > 0.45:
			repetition += delta
			var pas := 0.14 if appui < 1.5 else 0.06
			if repetition >= pas:
				repetition = 0.0
				_agir(1)
	queue_redraw()
	if atmosphere:
		atmosphere.queue_redraw()


# ---------- Le dessin ----------

func _draw() -> void:
	# Relief : chaque plan glisse selon le regard (souris ou pavé), le fond le moins, la marchandise le plus
	var d_fond := -regard * 7.0
	var d_marchand := -regard * 15.0
	var d_devant := -regard * 24.0
	if en_scene:
		return   # la vraie échoppe de Codex ; le commerce passe par le bandeau
	if tex_fond and plans_etal.is_empty():
		# Fond agrandi de 3 % pour que le glissement ne montre jamais ses bords
		draw_texture_rect(tex_fond, Rect2(Vector2(-19.2, -10.8) + d_fond, Vector2(1318.4, 741.6)), false)
		# Un léger voile sur le fond : il recule, le marchand avance
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.10, 0.05, 0.02, 0.14))
	elif tex_fond == null and plans_etal.is_empty():
		_echoppe_provisoire()
	_plans(false)
	# Le marchand respire doucement
	var tex_m: Texture2D = poses.get(pose if t < pose_jusqu_a else "repos", tex_marchand)
	if tex_m == null:
		tex_m = tex_marchand
	if tex_m:
		var r := PORTRAIT
		var souffle := sin(t * 1.6) * 0.006 + absf(sin(t * 11.0)) * 0.006 * parle   # il hoche la tête en parlant
		r = Rect2(r.position.x + d_marchand.x, r.position.y - r.size.y * souffle + d_marchand.y, r.size.x, r.size.y * (1.0 + souffle))
		if tex_fond == null:
			draw_rect(r.grow(10), Color(0.30, 0.18, 0.09))
			draw_rect(r.grow(4), Color(0.55, 0.38, 0.18))
		else:
			# Son ombre portée sur le mur et les étagères, à l'opposé de la lumière du dehors
			var ombre := Rect2(r.position + Vector2(-22, 10) - d_marchand * 0.5, r.size)
			draw_texture_rect(tex_m, ombre, false, Color(0.05, 0.02, 0.0, 0.30))
		draw_texture_rect(tex_m, r, false)
		if tex_fond == null:
			_comptoir()
	# Sa marchandise
	if survol == "lui":
		_lueur(ZONE_LUI)
	var dec_lui := Vector2(0, -sin(secousse_lui * PI) * 6.0) + d_devant
	if tex_marchandise:
		# Ombre de contact sur le comptoir
		draw_set_transform(ZONE_LUI.position + dec_lui + Vector2(225, 188), 0.0, Vector2(1.0, 0.16))
		draw_circle(Vector2.ZERO, 210.0, Color(0.06, 0.03, 0.01, 0.38))
		draw_set_transform(Vector2.ZERO)
		draw_texture(tex_marchandise, ZONE_LUI.position + dec_lui)
	else:
		_tas(ZONE_LUI, m.vend, 12, dec_lui)
	_plans(true)
	_etiquette_prix(Vector2(ZONE_LUI.get_center().x, ZONE_LUI.position.y - 30) + d_devant, prix_lui(), jeu.commerce.tendance(port_id, m.vend, _jour()) if jeu else 0)
	# Notre cargaison
	if survol == "nous":
		_lueur(_zone_vente())
	_cargaison(Vector2(0, -sin(secousse_nous * PI) * 6.0) + d_devant * 0.8)
	if jeu and jeu.cale.get(m.achete, 0) > 0:
		var tend: int = jeu.commerce.tendance(port_id, m.achete, _jour())
		if jeu.commerce.baisse(port_id, _jour()) > 0:
			tend = -1
		_etiquette_prix(Vector2(ZONE_NOUS.end.x - 74, _niveau_cale(ZONE_NOUS) + 8), prix_nous(), tend)
	# La queue de la bulle, vers la bouche du marchand
	if bulle_peinte:
		return   # la bulle peinte a sa propre pointe
	var a := bulle.position + Vector2(18, 46)
	draw_colored_polygon(PackedVector2Array([a, a + Vector2(0, 34), a + Vector2(-44, 52)]), Color(Color("172528"), 0.96))


func _plans(devant: bool) -> void:
	# Les plans sont agrandis de 38 px de chaque côté (autour du centre de l'écran) :
	# en glissant avec le regard, ils ne montrent jamais leurs bords (Codex, #50)
	const K := (1280.0 + 76.0) / 1280.0
	var centre := Vector2(640, 360)
	for pl in plans_etal:
		if pl.devant == devant:
			var tex: Texture2D = pl.tex
			var coin: Vector2 = centre + (pl.coin - centre) * K - regard * (6.0 + 24.0 * pl.profondeur)
			draw_texture_rect(tex, Rect2(coin, tex.get_size() * K), false)


const LUMIERE := {"aden": Color(1.0, 0.62, 0.30), "zeila": Color(1.0, 0.92, 0.75), "tadjourah": Color(1.0, 0.72, 0.62), "berbera": Color(1.0, 0.84, 0.58)}

func _dessiner_atmosphere() -> void:
	# Deux rayons obliques venus du dehors (à droite), qui glissent avec le regard
	var c: Color = LUMIERE.get(port_id, Color(1, 0.8, 0.5))
	var d := -regard * 10.0
	for i in 2:
		var x0 := 980.0 + i * 170.0 + d.x
		var w := 120.0 - i * 40.0
		var a := (0.075 - i * 0.025) * (0.85 + 0.15 * sin(t * 0.6 + i))
		var haut := [Vector2(x0, -20), Vector2(x0 + w, -20)]
		var bas := [Vector2(x0 - 520 + w * 0.3, 720), Vector2(x0 - 380 + w, 720)]
		atmosphere.draw_polygon(PackedVector2Array([haut[0], haut[1], bas[1], bas[0]]),
			PackedColorArray([Color(c, a), Color(c, a), Color(c, 0.0), Color(c, 0.0)]))
	# Poussière dorée qui flotte dans la lumière
	for i in 34:
		var g := float(i) * 7.31
		var h1 := fposmod(sin(g) * 43758.5453, 1.0)
		var h2 := fposmod(sin(g + 1.7) * 24634.6345, 1.0)
		var h3 := fposmod(sin(g + 3.1) * 12345.6789, 1.0)
		var y := fposmod(h1 * 720.0 - t * (5.0 + 7.0 * h3), 720.0)
		var x := 640.0 + h2 * 620.0 + sin(t * 0.5 + g) * 18.0 - (720.0 - y) * 0.25 + d.x * 1.5
		var al := 0.10 + 0.12 * sin(t * 1.1 + g * 2.0)
		if al > 0.0:
			atmosphere.draw_circle(Vector2(x, y), 1.2 + h3 * 1.6, Color(c, al))


static var _tex_vignette: Texture2D

static func _vignette() -> Texture2D:
	if _tex_vignette == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.06, 0.03, 0.01, 0.05), Color(0.06, 0.03, 0.01, 0.55)])
		var tx := GradientTexture2D.new()
		tx.gradient = g
		tx.fill = GradientTexture2D.FILL_RADIAL
		tx.fill_from = Vector2(0.45, 0.45)
		tx.fill_to = Vector2(1.05, 1.05)
		tx.width = 256
		tx.height = 144
		_tex_vignette = tx
	return _tex_vignette


func _echoppe_provisoire() -> void:
	# Un intérieur d'échoppe sobre : mur chaulé dans la pénombre, auvent rayé
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.16, 0.10, 0.06, 0.82))
	for i in 9:
		var x := i * 150.0 - 20.0
		var c := Color(0.62, 0.20, 0.12, 0.85) if i % 2 == 0 else Color(0.90, 0.82, 0.66, 0.85)
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 150, 0), Vector2(x + 165, 34), Vector2(x + 15, 34)]), c)
	draw_line(Vector2(0, 34), Vector2(1280, 34), Color(0.25, 0.15, 0.08), 3.0)


func _comptoir() -> void:
	# Le comptoir de bois devant le marchand
	var haut := 540.0
	draw_rect(Rect2(60, haut, 640, 720 - haut), Color(0.36, 0.22, 0.11))
	draw_rect(Rect2(50, haut - 14, 660, 18), Color(0.52, 0.34, 0.17))
	for i in 5:
		var y := haut + 30.0 + i * 36.0
		draw_line(Vector2(60, y), Vector2(700, y), Color(0.24, 0.14, 0.07, 0.8), 2.0)
	draw_line(Vector2(50, haut + 4), Vector2(710, haut + 4), Color(0.75, 0.55, 0.30, 0.6), 2.0)


func _lueur(r: Rect2) -> void:
	var c := r.get_center()
	var s := r.size * 1.25
	draw_texture_rect(lueur, Rect2(c - s * 0.5, s), false, Color(Style.OR, 0.45 + 0.12 * sin(t * 4.0)))


func _sac(p: Vector2, sorte: String, taille: float) -> void:
	var tex: Texture2D = icones.get(sorte)
	if tex:
		draw_texture_rect(tex, Rect2(p - Vector2(taille, taille) * 0.5, Vector2(taille, taille)), false)
	else:
		draw_circle(p, taille * 0.4, Color(0.72, 0.6, 0.42))


func _tas(r: Rect2, sorte: String, n: int, dec: Vector2) -> void:
	# Un tas en pyramide sur le comptoir
	var taille := 84.0
	var rangs := [5, 4, 3]
	var reste := n
	var y := r.end.y - taille * 0.45
	for k in rangs.size():
		var nb: int = mini(rangs[k], reste)
		var x0 := r.get_center().x - (nb - 1) * taille * 0.42
		for i in nb:
			_sac(Vector2(x0 + i * taille * 0.84, y) + dec, sorte, taille)
		reste -= nb
		y -= taille * 0.55


func _cargaison(dec: Vector2) -> void:
	# Une pile par marchandise, avec sa quantité exacte.
	var r := ZONE_NOUS
	var sortes: Array = []
	if jeu:
		for sorte in Reglages.MARCHANDISES:
			if jeu.cale.get(sorte, 0) > 0:
				sortes.append(sorte)
	# Une natte où l'on pose la cargaison (seulement dans l'échoppe provisoire)
	if tex_fond == null:
		draw_rect(Rect2(r.position.x, r.end.y - 22, r.size.x, 16), Color(0.55, 0.42, 0.26, 0.9))
	if sortes.is_empty():
		# Cale vide : un mot discret, lisible sur le bois (ombre portée)
		var l := "La cale est vide"
		var pos_l := Vector2(r.position.x + 130, r.end.y - 40)
		draw_string(Style.police_titre(), pos_l + Vector2(0, 2), l, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0, 0, 0, 0.55))
		draw_string(Style.police_titre(), pos_l, l, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Style.PARCHEMIN)
		_entete(r)
		return
	var pas := _pas_cale(sortes.size())
	var haut := _niveau_cale(r) + (20.0 if _cale_compacte(r) else 55.0)
	var bas := r.end.y - 34.0
	haut = minf(haut, bas - 28.0)
	var police := Style.police_titre()
	for i in sortes.size():
		var sorte: String = sortes[i]
		var n := int(jeu.cale[sorte])
		var x := r.get_center().x + (i - (sortes.size() - 1) * 0.5) * pas
		var pile: Texture2D = piles.get(sorte)
		var pied := Vector2(x, bas) + dec * 0.14
		if n >= 3 and pile:
			var largeur := minf(pas - 6.0, (bas - haut) * 2.12)
			var dim := Vector2(largeur, largeur / 2.2)
			var coin := pied - Vector2(largeur * 0.5, dim.y)
			draw_texture_rect(pile, Rect2(coin + Vector2(1, 4), dim), false, Color(0.09, 0.04, 0.01, 0.48))
			draw_texture_rect(pile, Rect2(coin, dim), false)
		else:
			var taille := minf(64.0, (bas - haut) * 0.92)
			var copies := mini(2, n)
			for j in copies:
				_sac(pied + Vector2((j - (copies - 1) * 0.5) * 42, -taille * 0.5), sorte, taille)
	# Grouper les contours, puis le texte, pour limiter les changements de texture.
	var depart := Vector2(r.get_center().x - pas * sortes.size() * 0.5, r.end.y - 8)
	var noms: Array[String] = []
	for i in sortes.size():
		var sorte: String = sortes[i]
		noms.append("%s × %d" % [Reglages.MARCHANDISES[sorte].capitalize(), jeu.cale[sorte]])
		draw_string_outline(police, depart + Vector2(i * pas, 0), noms[i], HORIZONTAL_ALIGNMENT_CENTER, pas, 18, 6, Color(0.12, 0.06, 0.02))
	for i in sortes.size():
		var couleur := Style.OR if sortes[i] == m.achete else Style.PARCHEMIN
		draw_string(police, depart + Vector2(i * pas, 0), noms[i], HORIZONTAL_ALIGNMENT_CENTER, pas, 18, couleur)
	if sortes.size() > 1 and m.achete in sortes:
		var c := depart + Vector2((sortes.find(m.achete) + 0.5) * pas, 6)
		draw_line(c - Vector2(38, 0), c + Vector2(38, 0), Style.OR, 2.0)
	_entete(r)


func _niveau_cale(r: Rect2) -> float:
	var y := r.position.y - 46
	if bulle:
		y = maxf(y, bulle.position.y + bulle.size.y + 46)
	return y


func _cale_compacte(r: Rect2) -> bool:
	return _niveau_cale(r) > 410.0 and jeu != null and jeu.sacs() > 0


func _entete(r: Rect2) -> void:
	var y := _niveau_cale(r)
	if _sb_bourse == null:
		_sb_bourse = Style.cadre("boutons/action_normal", 14)   # le bleu des boutons de Codex, comme sa maquette
	var n := 0
	if jeu:
		n = jeu.sacs()
	var piece: Texture2D = icones.get("thaler")
	var x := r.position.x + 6
	if _cale_compacte(r):
		# Même ligne compacte que dans #63, sous la bulle.
		var somme := "%d thalers" % (jeu.thalers if jeu else 0)
		var place := "  ·  cale %d / %d" % [n, jeu.cale_max()]
		var w_somme := Style.police_titre().get_string_size(somme, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var w_place := Style.police_texte().get_string_size(place, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		var cadre1 := Rect2(r.position.x - 8, y - 30, 14 + (38 if piece else 0) + w_somme + w_place + 18, 44)
		draw_style_box(_sb_bourse if _sb_bourse else _cartouche(), cadre1)
		if piece:
			draw_texture_rect(piece, Rect2(x, y - 24, 30, 30), false)
			x += 38
		draw_string(Style.police_titre(), Vector2(x, y), somme, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Style.OR)
		draw_string(Style.police_texte(), Vector2(x + w_somme, y), place, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Style.TEXTE_CLAIR)
		return
	# Un cartouche sombre pour que le texte se lise sur le décor
	var cadre := Rect2(r.position.x - 8, y - 34, 298, 84)
	draw_style_box(_sb_bourse if _sb_bourse else _cartouche(), cadre)
	if piece:
		draw_texture_rect(piece, Rect2(x, y - 26, 36, 36), false)
		x += 44
	draw_string(Style.police_titre(), Vector2(x, y), "%d thalers" % (jeu.thalers if jeu else 0), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Style.OR)
	draw_string(Style.police_texte(), Vector2(r.position.x + 6, y + 34), "Votre cale : %d / %d places" % [n, jeu.cale_max()], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Style.TEXTE_CLAIR)


func _etiquette_prix(c: Vector2, prix: int, tendance: int) -> void:
	# Une étiquette de bois : le prix du prochain sac, et une flèche si le prix bouge
	var texte := "%d thalers" % prix
	var police := Style.police_titre()
	var l := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	var w := l + (60.0 if tendance != 0 else 36.0)
	var r := Rect2(c.x - w * 0.5, c.y - 20, w, 40)
	if _sb_etiquette == null:
		_sb_etiquette = Style.cadre("etiquette", 10)
	if _sb_etiquette:
		draw_style_box(_sb_etiquette, r)
	else:
		draw_rect(r, Color(0.30, 0.18, 0.08, 0.92))
		draw_rect(r, Color(0.72, 0.52, 0.26), false, 2.0)
	draw_string(police, Vector2(r.position.x + 17, c.y + 8), texte, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Style.OR)
	if tendance != 0:
		var p := Vector2(r.end.x - 24, c.y)
		var nom := "hausse" if tendance > 0 else "baisse"
		var tex: Texture2D = icones.get(nom)
		if tex:
			draw_texture_rect(tex, Rect2(p - Vector2(8, 8), Vector2(16, 16)), false)
		else:
			var coul := Color(0.45, 0.85, 0.40) if tendance > 0 else Color(0.95, 0.45, 0.35)
			var s := -1.0 if tendance > 0 else 1.0
			draw_colored_polygon(PackedVector2Array([p + Vector2(-7, -5 * s), p + Vector2(7, -5 * s), p + Vector2(0, 7 * s)]), coul)


var _sb_cartouche: StyleBox
var _sb_bourse: StyleBox
var _sb_etiquette: StyleBox


func _cartouche() -> StyleBox:
	if _sb_cartouche == null:
		_sb_cartouche = Style.cadre("etiquette", 10, 0.96)   # étiquette sombre peinte par Codex (#25)
	if _sb_cartouche == null:
		_sb_cartouche = StyleBoxFlat.new()
		var f := _sb_cartouche as StyleBoxFlat
		f.bg_color = Color(0.12, 0.07, 0.03, 0.72)
		f.set_corner_radius_all(10)
		f.border_color = Color(0.72, 0.52, 0.26, 0.8)
		f.set_border_width_all(2)
	return _sb_cartouche


# ---------- Les lots : acheter ou vendre plusieurs sacs d'un seul clic ----------

var bulle_peinte := false
var lots_lui: HBoxContainer
var lots_nous: HBoxContainer


var totaux := {"lui": [], "nous": []}   # le prix de chaque lot, écrit sous le bouton
var _cle_totaux := ""


func _creer_lots() -> void:
	# D'après la maquette de Codex : lots de 144 × 54, espacés de 12 px, total dessous
	lots_lui = _rangee_lots([[1, "1 " + Reglages.unite(m.vend)], [5, "5 " + Reglages.unite(m.vend, 5)], [99, "Le plein"]], "lui")
	lots_lui.position = Vector2(262, 626)
	lots_nous = _rangee_lots([[1, "1"], [5, "5"], [99, "Tout vendre"]], "nous")
	lots_nous.position = Vector2(780, 626)   # en face des achats, sous la cargaison (#62 de Codex)


func _rangee_lots(lots: Array, cote: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	add_child(h)
	for l in lots:
		var b := Style.bouton(l[1], 20, "lot")
		b.custom_minimum_size = Vector2(144, 54)
		b.pressed.connect(_lot.bind(cote, l[0]))
		b.mouse_entered.connect(_annoncer_lot.bind(cote, l[0]))
		b.set_meta("q", l[0])
		h.add_child(b)
		var t := Style.label("", 19, true, Style.PARCHEMIN)
		t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
		t.add_theme_constant_override("shadow_offset_y", 2)
		t.add_theme_constant_override("shadow_offset_x", 0)
		t.add_theme_constant_override("shadow_outline_size", 3)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.size = Vector2(b.custom_minimum_size.x, 28)
		add_child(t)
		totaux[cote].append([b, t])
	return h


func _lot_quantite(cote: String, q: int) -> int:
	if cote == "lui":
		var prix := prix_lui()
		return maxi(0, mini(q, mini(jeu.cale_max() - jeu.sacs(), int(jeu.thalers / maxi(prix, 1)))))
	return maxi(0, mini(q, int(jeu.cale.get(m.achete, 0))))


func _maj_totaux() -> void:
	var cle := "%d|%d|%s|%d|%s" % [jeu.thalers, jeu.sacs(), m.achete, prix_lui(), str(jeu.cale)]
	for cote in totaux:
		var rangee: HBoxContainer = lots_lui if cote == "lui" else lots_nous
		for paire in totaux[cote]:
			var b: Button = paire[0]
			var t: Label = paire[1]
			t.visible = rangee.visible
			t.position = rangee.position + b.position + Vector2(0, 56)
			t.size.x = b.size.x
	if cle == _cle_totaux:
		return
	_cle_totaux = cle
	for cote in totaux:
		for paire in totaux[cote]:
			var b: Button = paire[0]
			var t: Label = paire[1]
			var n := _lot_quantite(cote, int(b.get_meta("q")))
			var total := 0
			if cote == "lui":
				total = n * prix_lui()
			else:
				var essai = jeu.commerce.duplicate_etat() if jeu.commerce.has_method("duplicate_etat") else null
				for i in n:
					total += essai.prix_achat(port_id, _jour(), m.achete) if essai else prix_nous()
					if essai:
						essai.vendu(port_id, _jour(), 1)
			t.text = ("%d thaler%s" % [total, "s" if total > 1 else ""]) if n > 0 else ""
			if b.get_meta("q") == 99 and n > 0:
				t.text = "%d %s · %d th." % [n, Reglages.unite(m.vend if cote == "lui" else m.achete, n), total]


func _lot(cote: String, q: int) -> void:
	var avant := survol
	survol = cote
	_agir(q)
	survol = avant


func _annoncer_lot(cote: String, q: int) -> void:
	if not jeu:
		return
	if cote == "lui":
		var prix := prix_lui()
		var n := mini(q, mini(jeu.cale_max() - jeu.sacs(), int(jeu.thalers / prix)))
		if n <= 0:
			_dire("Votre cale est pleine, capitaine." if jeu.sacs() >= jeu.cale_max() else "Il vous manque des thalers, capitaine.")
		else:
			_dire("%d %s de %s : %d thalers." % [n, Reglages.unite(m.vend, n), Reglages.MARCHANDISES[m.vend], n * prix])
	else:
		var n := mini(q, int(jeu.cale.get(m.achete, 0)))
		if n <= 0:
			_annoncer_survol_nous()
			return
		# Le prix baisse à chaque sac : on calcule le total sans rien vendre
		var total := 0
		var essai = jeu.commerce.duplicate_etat() if jeu.commerce.has_method("duplicate_etat") else null
		for i in n:
			total += essai.prix_achat(port_id, _jour(), m.achete) if essai else prix_nous()
			if essai:
				essai.vendu(port_id, _jour(), 1)
		_dire("%d %s de %s : je vous en donne %d thalers en tout." % [n, Reglages.unite(m.achete, n), Reglages.MARCHANDISES[m.achete], total])


func _annoncer_survol_nous() -> void:
	var avant := survol
	survol = "nous"
	_annoncer()
	survol = avant


func _maj_lots() -> void:
	if not jeu:
		return
	_maj_bandeau()
	return
	var peut_acheter: bool = jeu.thalers >= prix_lui() and jeu.sacs() < jeu.cale_max()
	for b in lots_lui.get_children():
		(b as Button).disabled = not peut_acheter
	var a_vendre: bool = jeu.cale.get(m.achete, 0) > 0
	lots_nous.visible = a_vendre
	# Les mots du lot suivent la marchandise qu'il nous prend (ballots de peaux, sacs de sel…)
	var seule := true
	for sorte in jeu.cale:
		if sorte != m.achete and int(jeu.cale[sorte]) > 0:
			seule = false
	var article: String = Reglages.ARTICLES[m.achete][1]
	for b in lots_nous.get_children():
		var q := int(b.get_meta("q"))
		if q == 99:
			b.text = "Tout vendre" if seule else ("Toutes " if article.begins_with("les") else "Tout ") + article
		else:
			b.text = "%d %s" % [q, Reglages.unite(m.achete, q)]
	_maj_totaux()


# ---------- Commerce direct dans le port en 3D ----------

func entrer_en_scene(scene: Node, lieu: String) -> void:
	en_scene = scene != null
	scene3d = scene
	lieu3d = lieu
	if atmosphere:
		atmosphere.visible = not en_scene
	for c in get_children():
		if c is TextureRect:
			c.visible = not en_scene   # la vignette sombre : la vraie lumière du port suffit
	ZONE_LUI = _zone_paniers() if en_scene else ZONE_LUI_PEINTE
	# Dans la rue en 3D : le bandeau du comptoir, une bulle courte, et l'on peut toujours marcher
	mouse_filter = Control.MOUSE_FILTER_IGNORE if en_scene else Control.MOUSE_FILTER_STOP
	# Gwendal (18 h 02) : le bandeau bleu dans tout le jeu, aussi dans les échoppes peintes
	if bandeau == null:
		_creer_bandeau()
	bandeau.visible = true
	for n in [lots_lui, lots_nous]:
		n.visible = false
	retour.visible = not en_scene
	retour.position = Vector2(1280 - retour.size.x - 24, 24)
	for cote in totaux:
		for paire in totaux[cote]:
			paire[1].visible = false
	bulle_savoir.visible = not en_scene
	# La bulle se range à droite, pour ne pas cacher le visage du marchand
	bulle.position = Vector2(760, 40) if en_scene else Vector2(520, 60)
	bulle.custom_minimum_size = Vector2(0 if en_scene else 620, 0)
	bulle_nom.add_theme_font_size_override("font_size", 19 if en_scene else 24)
	bulle_texte.add_theme_font_size_override("font_size", 18 if en_scene else 21)
	bulle_texte.custom_minimum_size = Vector2(420 if en_scene else 588, 0)
	bulle_savoir.custom_minimum_size = Vector2(498 if en_scene else 588, 0)
	bulle.reset_size()
	_cle_bandeau = ""


func _zone_paniers() -> Rect2:
	# Les paniers du marchand à l'écran : repère de Codex s'il existe, sinon le bas gauche du comptoir
	if is_instance_valid(scene3d):
		var rep: Node = scene3d.find_child("marchandise_" + lieu3d, true, false)
		var cam := get_viewport().get_camera_3d()
		if rep is Node3D and cam and not cam.is_position_behind(rep.global_position):
			var c := cam.unproject_position(rep.global_position)
			c -= (get_viewport().get_visible_rect().size - Vector2(1280, 720)) * 0.5
			return Rect2(c - Vector2(220, 90), Vector2(440, 180))
	return Rect2(40, 450, 520, 170)


# ---------- Le bandeau du comptoir (Gwendal, 21 déc. 17 h 37 : proposition A) ----------
# Dans le port en 3D, plus de fenêtre : un bandeau bleu en bas, comme celui de la ville,
# qui paraît quand on est près du comptoir. On continue de marcher ; il s'efface quand on s'éloigne.

const BLEU_BANDEAU := Color("172528e8")
const CLAIR_BANDEAU := Color("fff0d3")
const DOUX_BANDEAU := Color("c9bfa8")

var bandeau: PanelContainer
var b_titre_lui: Label
var b_prix_lui: Label
var b_titre_nous: Label
var b_prix_nous: Label
var b_cale: Label
var b_bord: Label
var b_achats: Array = []
var b_ventes: Array = []
var b_ventes_boite: HBoxContainer
var _cle_bandeau := ""


func _label_bandeau(taille: int, titre := false, couleur := CLAIR_BANDEAU) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", Style.police_titre() if titre else Style.police_texte())
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _bouton_bandeau(texte: String, cote: String, q: int, touche: int) -> Button:
	var b := Style.bouton_bandeau(texte, q == 1, 17, touche)
	b.set_meta("touche", touche)
	b.custom_minimum_size = Vector2(0, 34)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(_lot.bind(cote, q))
	b.mouse_entered.connect(_annoncer_lot.bind(cote, q))
	b.set_meta("q", q)
	return b


func _bloc(titre: Label, sous: Label, largeur: float) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.custom_minimum_size = Vector2(largeur, 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(titre)
	v.add_child(sous)
	return v


func _filet() -> ColorRect:
	var f := ColorRect.new()
	f.color = Color(CLAIR_BANDEAU, 0.22)
	f.custom_minimum_size = Vector2(1, 40)
	f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return f


func _creer_bandeau() -> void:
	bandeau = PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = BLEU_BANDEAU
	st.set_corner_radius_all(9)
	st.border_color = Color(Style.OR, 0.35)
	st.set_border_width_all(1)
	st.content_margin_left = 22
	st.content_margin_right = 22
	st.content_margin_top = 9
	st.content_margin_bottom = 9
	bandeau.add_theme_stylebox_override("panel", st)
	bandeau.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bandeau)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bandeau.add_child(h)
	# Ce qu'il vend
	b_titre_lui = _label_bandeau(22, true, Style.OR)
	b_prix_lui = _label_bandeau(16, false, DOUX_BANDEAU)
	h.add_child(_bloc(b_titre_lui, b_prix_lui, 120))
	for l in [[1, "1 " + Reglages.unite(m.vend)], [5, "5 " + Reglages.unite(m.vend, 5)], [99, "Le plein"]]:
		var b := _bouton_bandeau(l[1], "lui", l[0], b_achats.size() + 1)
		b_achats.append(b)
		h.add_child(b)
	h.add_child(_filet())
	# Ce qu'il achète
	b_titre_nous = _label_bandeau(18, true)
	b_prix_nous = _label_bandeau(16, false, DOUX_BANDEAU)
	h.add_child(_bloc(b_titre_nous, b_prix_nous, 120))
	b_ventes_boite = HBoxContainer.new()
	b_ventes_boite.add_theme_constant_override("separation", 10)
	b_ventes_boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(b_ventes_boite)
	for l in [[1, "1 " + Reglages.unite(m.achete)], [5, "5 " + Reglages.unite(m.achete, 5)], [99, "Tout"]]:
		var b := _bouton_bandeau(l[1], "nous", l[0], b_ventes.size() + 4)
		b_ventes.append(b)
		b_ventes_boite.add_child(b)
	h.add_child(_filet())
	# Notre bourse et notre cale
	b_cale = _label_bandeau(19, true)
	b_bord = _label_bandeau(16, false, DOUX_BANDEAU)
	b_bord.autowrap_mode = TextServer.AUTOWRAP_OFF
	b_bord.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b_bord.custom_minimum_size = Vector2(200, 0)
	b_bord.clip_text = true
	h.add_child(_bloc(b_cale, b_bord, 200))


func _maj_bandeau() -> void:
	if not bandeau or not jeu:
		return
	var tend_lui: int = jeu.commerce.tendance(port_id, m.vend, _jour())
	var a_bord: int = jeu.cale.get(m.achete, 0)
	var cle := "%d|%d|%s|%d|%d|%s|%d" % [jeu.thalers, jeu.sacs(), m.achete, prix_lui(), prix_nous(), str(jeu.cale), tend_lui]
	if cle != _cle_bandeau:
		_cle_bandeau = cle
		var nom: String = Reglages.MARCHANDISES[m.vend]
		b_titre_lui.text = nom.left(1).to_upper() + nom.substr(1)
		b_prix_lui.text = "%d thalers le %s%s" % [prix_lui(), Reglages.unite(m.vend), "  ▲ cher" if tend_lui > 0 else ("  ▼ bas" if tend_lui < 0 else "")]
		var peut_acheter: bool = jeu.thalers >= prix_lui() and jeu.sacs() < jeu.cale_max()
		for b in b_achats:
			b.disabled = not peut_acheter
		var achete: String = Reglages.MARCHANDISES[m.achete]
		b_titre_nous.text = "Il achète : " + achete
		if a_bord > 0:
			b_prix_nous.text = "Il paie %d thalers le %s" % [prix_nous(), Reglages.unite(m.achete)]
		else:
			b_prix_nous.text = "Vous n'en avez pas à bord"
		b_ventes_boite.visible = a_bord > 0
		for b in b_ventes:
			var q := int(b.get_meta("q"))
			b.text = "Tout" if q == 99 else "%d %s" % [q, Reglages.unite(m.achete, q)]
		b_cale.text = "Cale %d / %d   ·   %d thalers" % [jeu.sacs(), jeu.cale_max(), jeu.thalers]
		var bord: Array = []
		for sorte in Reglages.MARCHANDISES:
			var n: int = jeu.cale.get(sorte, 0)
			if n > 0:
				bord.append("%d %s" % [n, Reglages.MARCHANDISES[sorte]])
		b_bord.text = ("À bord : " + ", ".join(bord)) if not bord.is_empty() else "Cale vide"
		bandeau.reset_size()
	var vue := Vector2(1280, 720)
	bandeau.position = Vector2(roundf((vue.x - bandeau.size.x) * 0.5), vue.y - bandeau.size.y - 22)
