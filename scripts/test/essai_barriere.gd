extends SceneTree
## Les moutons débarquent, entrent au parc, et la barrière se ferme derrière la dernière bête, le
## commis à côté (Gwendal, 23 déc.). PHOTOS=dossier garde des images (vrai dessin demandé).
const MenuEssai := preload("res://scripts/menu_essai.gd")


func _initialize() -> void:
	_go.call_deferred()


func _photo(nom: String) -> void:
	if OS.get_environment("PHOTOS") != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(OS.get_environment("PHOTOS").path_join(nom + ".jpg"), 0.9)


func _go() -> void:
	MenuEssai.choisi = "moutons"
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.quai_couche == null or jeu.port.quai_couche.scene == null or jeu.voile.color.a > 0.05:
		await process_frame
	var v: Node = jeu.port.quai_couche
	var s: Node = v.scene
	s.attente_rade = false
	s.accoster()
	v.sans_paroles = true
	for i in 5:
		await process_frame
	var commis: Node3D = s.get_node("Reperes/pnj_commis_parsi")
	var a_cote := Vector2(commis.position.x, commis.position.z).distance_to(Vector2(-3.35, 6.8))
	s.position_sol = Vector2(-0.6, 8.6)
	s.angle = 1.05
	var avant := is_zero_approx(s.troupeau.porte.rotation.y) if s.troupeau else true
	load("res://scripts/quete_foire.gd").livrer(jeu)
	Engine.time_scale = 4.0
	var fin := Time.get_ticks_msec() + 60000
	while not s.troupeau.arrive and Time.get_ticks_msec() < fin:
		await process_frame
	await _photo("barriere-1-ouverte")
	var ouverte: bool = not is_zero_approx(s.troupeau.porte.rotation.y)
	while not is_zero_approx(s.troupeau.porte.rotation.y) and Time.get_ticks_msec() < fin:
		await process_frame
	Engine.time_scale = 1.0
	for i in 3:
		await process_frame
	await _photo("barriere-2-fermee")
	var fermee: bool = is_zero_approx(s.troupeau.porte.rotation.y)
	var juste: bool = not avant and ouverte and fermee and a_cote < 0.7
	print("  %s barrière ouverte pendant l'entrée %s, fermée ensuite %s, commis à %.2f m du battant" % ["OK   " if juste else "ÉCHEC", ouverte, fermee, a_cote])
	print("RÉSULTAT barrière : ", "tout va bien" if juste else "échec")
	quit(0 if juste else 1)
