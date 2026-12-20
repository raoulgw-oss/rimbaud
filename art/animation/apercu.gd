extends Node2D
const NAVIRE = preload("navire.gd")
var temps := 0.0

func _ready() -> void:
    var plans := {"ciel":Vector2.ZERO, "eau":Vector2(0,292), "cote":Vector2(245,49), "ville":Vector2(540,146), "quai":Vector2(656,318)}
    for nom in plans:
        if nom == "eau":
            ajouter_mer(plans[nom])
            continue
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

func ajouter_mer(origine: Vector2) -> void:
    var mer := MeshInstance2D.new()
    mer.texture = preload("../eau.png")
    var surface := PlaneMesh.new()
    surface.orientation = PlaneMesh.FACE_Z
    surface.size = mer.texture.get_size()
    surface.subdivide_width = 43
    surface.subdivide_depth = 37
    mer.mesh = surface
    # FACE_Z utilise un axe vertical opposé à celui de la scène 2D.
    mer.scale.y = -1.0
    mer.position = origine + surface.size * 0.5
    var mouvement := ShaderMaterial.new()
    mouvement.shader = preload("mer.gdshader")
    mer.material = mouvement
    add_child(mer)
