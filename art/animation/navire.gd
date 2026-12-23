extends Node2D
## Le parent gère le cap et la position. Origine au milieu de la flottaison.
enum Modele { BEDEN, SAMBOUK, BAGHLAH }
const IMAGES = [preload("../navires/beden.png"), preload("../navires/sambouk.png"), preload("../navires/baghlah.png")]
const TOILE = preload("toile.gdshader")
# Extrémités de la coque au contact de l'eau, en pixels autour du pivot.
const LIGNES = [Vector2(-94, 72), Vector2(-146, 97), Vector2(-261, 181)]
@export var modele: Modele = Modele.SAMBOUK
@export_range(0, 1) var vitesse := 0.0
@export_range(0, 1) var vent := 0.8
@export_range(0, 1) var houle := 0.7
@export var phase := 0.0
@export var animer_toile := true
var temps := 0.0
var corps := Sprite2D.new()
var reflet := Sprite2D.new()
var tissu := ShaderMaterial.new()

func _ready() -> void:
    corps.texture = IMAGES[modele]
    var taille := corps.texture.get_size()
    corps.region_enabled = true
    corps.region_rect = Rect2(0, 0, taille.x, taille.y / 2)
    corps.offset.y = -taille.y / 4
    tissu.shader = TOILE
    tissu.set_shader_parameter("modele", modele)
    reflet.texture = corps.texture
    reflet.region_enabled = true
    reflet.region_rect = corps.region_rect
    reflet.offset = corps.offset
    reflet.scale.y = -0.43
    reflet.show_behind_parent = true
    var eau := ShaderMaterial.new()
    eau.shader = preload("reflet.gdshader")
    reflet.material = eau
    add_child(reflet)
    add_child(corps)
    _process(0.0)

func _process(delta: float) -> void:
    temps += delta
    var t := temps + phase
    var vague := t * Vector3(2.45, 1.96, 1.45)[modele]
    corps.position.y = houle * (3.4 * sin(vague) + 1.15 * sin(1.71 * vague))
    corps.rotation = houle * Vector3(0.041, 0.026, 0.012)[modele] * cos(vague + 0.23 * sin(t))
    reflet.position = corps.position
    reflet.rotation = corps.rotation
    corps.material = tissu if animer_toile else null
    if animer_toile:
        tissu.set_shader_parameter("temps", t)
        tissu.set_shader_parameter("vent", vent)
    queue_redraw()

func _draw() -> void:
    var limites: Vector2 = LIGNES[modele]
    var arriere := corps.transform * Vector2(limites.x, 0)
    var avant := corps.transform * Vector2(limites.y, 0)
    var largeur := avant.x - arriere.x
    # Ombre de contact et crêtes discontinues, sans texture plein écran.
    for i in range(1, 6):
        var decalage := Vector2.DOWN * i * 1.8
        draw_line(arriere.lerp(avant, i*0.026) + decalage, avant.lerp(arriere, i*0.026) + decalage, Color(0.035,0.07,0.1,0.095), 6.0+i, true)
    draw_line(arriere + Vector2.DOWN, avant + Vector2.DOWN, Color(0.02,0.10,0.16,0.55), 5.0, true)
    var t := temps + phase
    for i in 28:
        var u := fposmod(i * 0.618 + t * (0.03 + vitesse * 0.23), 1.0)
        var point := avant.lerp(arriere, u) + Vector2(0, 2 + sin(5*t + i))
        draw_line(point, point + Vector2.LEFT * largeur * 0.037, Color(0.87,0.96,1,0.23 + vitesse*0.26), 1.4, true)
    if vitesse <= 0.001:
        return
    for i in 82:
        var age := fposmod(t * (0.38 + vitesse * 0.4) + i * 0.618, 1.0)
        var cote := 1.0 if i % 2 else -1.0
        var distance := age * largeur * 0.86 * vitesse
        var p := arriere + Vector2(-distance, cote * distance * (0.045 + 0.07 * sin(i*8.2)) + 2*sin(i*3.7))
        p.y = lerpf(p.y, p.y - arriere.y, age)
        if i < 21:
            p = avant + Vector2(3.0 - age*39.0, 2.0 - sin(age*PI)*(4.0 + 5.0*sin(i))*vitesse)
        var mousse := Color(0.85,0.96,1.0, vitesse * (1.0-age) * 0.88)
        draw_line(p, p + Vector2(-4.0 - 12.0*age, cote*0.85), mousse, 1.1 + (i%3)*0.45, true)
