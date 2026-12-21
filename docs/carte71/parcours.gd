extends SceneTree
# godot --headless --path . --script res://docs/carte71/parcours.gd
# Le test de navigation évite de charger la ville et ses objets 3D.
class Partie extends "res://scripts/jeu.gd":
	func _ready() -> void:
		carte = Carte.new()
		carte.jeu = self
		_interface()

var fin := ""
var echecs := 0

func verifier(ok: bool, raison: String) -> void:
	if not ok:
		printerr("ÉCHEC ", raison)
		echecs += 1

func _initialize() -> void:
	tester.call_deferred()

func tester() -> void:
	var j = Partie.new()
	root.add_child(j)
	j.set_process(false)
	var c = j.carte
	j._montrer(c)
	j.quete.foire = "achat"
	j._maj_date()
	j.maj_bourse()
	c.arrivee.connect(func(port): fin = port)
	await process_frame
	verifier(c.voisins.size() == 5, "navires manquants")
	for a in Geo.PORTS:
		for b in Geo.PORTS:
			if a == b:
				continue
			fin = ""
			j.temps_jeu = 0.0
			c.partir_de(a)
			c._tw_zoom.kill()
			c.zoomer(c._zoom_min()/c.zoom)
			var p = c.ETIQUETTES[b].get_center()
			c._survol(p)
			verifier(c.port_survole == b, "survol " + b)
			c._input_carte(p)
			verifier(c.autopilote_dest == b, "clic " + b)
			c._tw_zoom.kill()
			for i in 5500:
				j.temps_jeu += 0.1
				c.avancer(0.1,j.vent())
				if fin != "":
					break
			print(a, " → ", b, " arrivé à ", fin, " en ", snappedf(j.jour(), 0.01), " j")
			verifier(fin == b, a + " → " + b)
	c.partir_de("aden")
	c._input_carte(Vector2(830,330))
	verifier(c.cible == Vector2(830,330) and c.autopilote_dest == "", "barre manuelle")
	var cap = c.cap_vise
	c._input_carte((Vector2(45, 70) - c.position) / c.zoom)
	verifier(c.cap_vise == cap, "clic à travers le tableau de bord")
	verifier(c.atlas.get_child_count() == 0, "atlas chargé dès le départ")
	c.zoomer(0.01)
	verifier(c.atlas.get_child_count() == 1, "premier affichage de l’atlas")
	c._input_carte(Vector2(-2700, -2500))
	verifier(c.cap_vise == cap, "un clic sur la vue globale change le cap")
	c.zoomer(50)
	verifier(is_equal_approx(c.zoom, 1.4), "limite du zoom")
	for z in [0.7, 0.8, 1.0, 1.15, 1.4]:
		c.zoomer(z / c.zoom)
		for x in range(-800, 600, 10):
			c.position = Vector2(x, 0)
			c._borner_vue()
			var aden := Rect2(c.position + c.ETIQUETTES.aden.position * z, c.ETIQUETTES.aden.size * z)
			var cadran := Rect2(c.boussole.position, Vector2(164, 164))
			verifier(not cadran.intersects(aden), "Aden sous le cadran à " + str(z))
	c.zoomer(0.001)
	verifier(c.atlas.get_child_count() == 1, "atlas chargé en double")
	verifier(is_equal_approx(c.zoom, 0.085), "limite de l’atlas")
	c.free()
	verifier(j.bourse_panel.visible, "bourse cachée à terre")
	j.free()
	# Laisser le pilote audio terminer les sons de voile lancés en rafale par la simulation.
	await create_timer(0.5).timeout
	await process_frame
	await process_frame
	print("Fin des contrôles, erreurs = ", echecs)
	quit(echecs)
