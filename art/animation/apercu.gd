extends Node2D
const NAVIRE = preload("navire.gd")
var temps := 0.0

func _ready() -> void:
    var plans := {"ciel":Vector2.ZERO, "eau":Vector2(0,292), "cote":Vector2(245,49), "ville":Vector2(540,146), "quai":Vector2(656,318)}
    for nom in plans:
        var plan := Sprite2D.new()
        plan.texture = load("res://art/" + nom + ".png")
        plan.centered = false
        plan.position = plans[nom]
        add_child(plan)
    add_child(preload("rade.gd").new())
    for i in [2,0,1]:
        var bateau := NAVIRE.new()
        bateau.modele = i
        bateau.phase = i * 2.3
        bateau.scale = Vector2.ONE * Vector3(0.84,1.15,0.49)[i]
        bateau.vitesse = Vector3(0.32,0.86,0.56)[i]
        bateau.name = "Voilier%d" % i
        add_child(bateau)
    _process(0.0)

func _process(delta: float) -> void:
    temps += delta
    $Voilier2.position = Vector2(fmod(400 + temps*21, 1850) - 200, 373)
    $Voilier0.position = Vector2(fmod(919 + temps*14, 1620) - 110, 541)
    $Voilier1.position = Vector2(fmod(446 + temps*51, 1960) - 200, 656)
