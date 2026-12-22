extends Node3D
## Démo : cinq personnes différentes faites avec le même objet humain.tscn.
const HUMAIN := preload("res://modeles/humain/humain.tscn")
const GENS := [
	{"sexe": 1.0, "corpulence": 0.0, "muscles": 0.6, "age": 0.1, "taille": 0.4, "peau": "8d5a3b", "animation": "marche"},
	{"sexe": -1.0, "corpulence": -0.3, "muscles": 0.0, "age": 0.0, "taille": -0.2, "peau": "f1c9a8", "animation": "repos"},
	{"sexe": 0.8, "corpulence": 0.9, "muscles": 0.0, "age": 0.7, "taille": -0.3, "peau": "d9a07c", "animation": "repos"},
	{"sexe": -0.9, "corpulence": 0.3, "muscles": 0.0, "age": 0.9, "taille": -0.6, "peau": "b87a55", "animation": "marche"},
	{"sexe": 0.0, "corpulence": 0.0, "muscles": 0.0, "age": 0.0, "taille": 0.0, "peau": "5e3a26", "animation": "aucune"},
]
func _ready() -> void:
	for i in GENS.size():
		var h: Humain = HUMAIN.instantiate()
		add_child(h)
		h.position = Vector3((i - 2) * 0.9, 0, 0)
		for k in GENS[i]:
			h.set(k, Color(GENS[i][k]) if k == "peau" else GENS[i][k])
