extends Node2D
# Petites crêtes dans le reflet du soleil et trois sternes à distance.
var temps := 0.0
var reflets: Array[Vector3] = []

func _ready() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 1880
    for i in 145:
        var profondeur := rng.randf()
        var x := 177.0 + rng.randfn() * (9 + profondeur * 68)
        reflets.append(Vector3(x, profondeur, rng.randf() * TAU))

func _process(delta: float) -> void:
    temps += delta
    queue_redraw()

func _draw() -> void:
    for r in reflets:
        var cycle := r.z + temps * (1.4 + r.y) + r.y * 64.0
        var lumiere := maxf(0.0, sin(cycle))
        if lumiere < 0.25:
            continue
        var p := Vector2(r.x + 3*sin(cycle), 295 + r.y*425 - (1+3*r.y)*cos(cycle))
        var d := Vector2(1 + 8*r.y, sin(r.z)*r.y) * lumiere
        draw_line(p-d, p+d, Color(1.0,0.89,0.62,0.56*lumiere*lumiere), 0.8+r.y,true)
    for i in 3:
        var t := temps + 1.77*i
        var x := fposmod(90 + temps*Vector3(88,80,74)[i] + 175*i, 1680) - 60
        var y := 123 + 35*i + 19*sin(t*0.68) + 6*sin(t*1.41)
        sterne(Vector2(x,y),t,1.0-0.18*i)

func sterne(p: Vector2, t: float, taille: float) -> void:
    # Vol de trois quarts. Battements en séries, puis plané, poignet en retard.
    var actif := smoothstep(-0.2,0.5,sin(t*1.67))
    var phase := t * TAU * 3.65
    var roulis := 0.36 + 0.26*sin(t*0.68)
    draw_set_transform(p,0.1*cos(t*0.68),Vector2.ONE*taille)
    var ombre := Color("493f43")
    for s in [-1,1]:
        var bras := Vector2(1.5+s*2.7,-2.0 + 5.2*actif*sin(phase) + s*roulis*6)
        var bout := bras + Vector2(-5.4+s*4.6,1.2 + 6.8*actif*sin(phase-0.75) + s*roulis*10)
        var base := Vector2(1,0)
        draw_colored_polygon(PackedVector2Array([base,bras+Vector2(1,0),bras-Vector2(2,0)]),ombre)
        draw_colored_polygon(PackedVector2Array([bras+Vector2(1,0),bout,bras-Vector2(2,0)]),ombre)
    draw_colored_polygon(PackedVector2Array([Vector2(-8,-2),Vector2(-3,-0.8),Vector2(3,-1.4),Vector2(8,0),Vector2(2,1.3),Vector2(-3,0.7),Vector2(-8,2),Vector2(-5,0)]),ombre)
    draw_line(Vector2(-2,0.8),Vector2(3,0.45),Color("eac6a0"),1,true)
    draw_set_transform(Vector2.ZERO)
