extends Node3D
## Scène factice qui respecte le contrat de la règle 14, en attendant la vraie scène d'Aden de Codex.
## Un sol, un ciel, trois cubes (Saïd, Bardey, le sambouk) et les repères nommés.

signal repere_atteint(nom: String)

var qualite := "leger"
var bloquee := false
var appels: Array = []
var marques := {}
var pnj := {}


func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.85, 0.62, 0.40)
	env.environment.ambient_light_color = Color(1, 0.9, 0.8)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	add_child(env)
	var soleil := DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-35, 40, 0)
	add_child(soleil)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.67, 6)
	cam.fov = 62
	add_child(cam)
	_boite(Vector3(0, -0.05, 0), Vector3(30, 0.1, 30), Color(0.78, 0.68, 0.52))
	_boite(Vector3(-3, 1.5, -4), Vector3(3, 3, 3), Color(0.92, 0.88, 0.78))
	_boite(Vector3(3, 2, -4), Vector3(3, 4, 3), Color(0.85, 0.80, 0.70))
	_boite(Vector3(0, 0.5, 4), Vector3(1.5, 1, 4), Color(0.45, 0.30, 0.18))
	var reperes := Node3D.new()
	reperes.name = "Reperes"
	add_child(reperes)
	for n in ["arrivee_bateau", "pied_passerelle", "boutre_joueur", "embarquer", "porte_said", "comptoir_said",
			"marchand_said", "porte_bardey", "comptoir_bardey", "marchand_bardey", "pnj_rimbaud", "pnj_righas",
			"vue_bout_du_quai", "vue_rade"]:
		var m := Marker3D.new()
		m.name = n
		reperes.add_child(m)


func _boite(p: Vector3, t: Vector3, c: Color) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = t
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	b.material = mat
	mi.mesh = b
	mi.position = p
	add_child(mi)


func aller_a(nom: String) -> void:
	appels.append("aller_a " + nom)


func bloquer_marche(oui: bool) -> void:
	bloquee = oui
	appels.append("bloquer %s" % oui)


func montrer_pnj(nom: String, oui: bool) -> void:
	pnj[nom] = oui


func effacer_marques() -> void:
	marques.clear()


func marquer(repere: String, sorte: String, texte: String) -> void:
	marques[repere] = [sorte, texte]
