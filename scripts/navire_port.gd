extends Node2D
## Un navire vu de côté dans un port : houle, tangage, reflet, écume et sillage.
## L'origine du nœud est au milieu de la flottaison (comme le prévoit Codex).
## Le parent règle la position ; ce nœud mesure lui-même sa vitesse.

const MODELES := {
	"beden": ["res://art/navires/beden.png", Vector2(-94, 72), 2.45, 0.041],
	"sambouk": ["res://art/navires/sambouk.png", Vector2(-146, 97), 1.96, 0.026],
	"baghlah": ["res://art/navires/baghlah.png", Vector2(-261, 181), 1.45, 0.012],
}

var modele := "sambouk"
var houle := 1.0
var phase := 0.0
var flip := false:          # true : le navire va vers la gauche
	set(v):
		flip = v
		if corps:
			corps.flip_h = v
			reflet.flip_h = v
			_placer_ombre()
var teinte := Color.WHITE   # pour les navires lointains, un peu dans la brume

var corps: Sprite2D
var ombre: Sprite2D
var reflet: Sprite2D
var temps := 0.0
var vitesse := 0.0          # pixels par seconde, mesurée
var accel := 0.0
var _avant := Vector2.INF
var _tangage := 0.0
var _ecume: Array = []      # gouttes d'écume : [position locale, âge, côté]


func _ready() -> void:
	var m: Array = MODELES[modele]
	var tex: Texture2D = load(m[0])
	var taille := tex.get_size()
	corps = Sprite2D.new()
	corps.texture = tex
	corps.region_enabled = true
	corps.region_rect = Rect2(0, 0, taille.x, taille.y / 2)
	corps.offset.y = -taille.y / 4
	corps.modulate = teinte
	reflet = Sprite2D.new()
	reflet.texture = tex
	reflet.region_enabled = true
	reflet.region_rect = corps.region_rect
	reflet.offset = corps.offset
	reflet.scale.y = -0.42
	reflet.modulate = Color(0.45 * teinte.r, 0.55 * teinte.g, 0.65 * teinte.b, 0.22)
	reflet.show_behind_parent = true
	add_child(reflet)
	# Ombre peinte par Codex sous le sambouk (art/relief/ombre_sambouk.png), à taille native
	if modele == "sambouk" and ResourceLoader.exists("res://art/relief/ombre_sambouk.png"):
		ombre = Sprite2D.new()
		ombre.texture = load("res://art/relief/ombre_sambouk.png")
		ombre.centered = false
		ombre.show_behind_parent = true
		add_child(ombre)
	add_child(corps)
	corps.flip_h = flip
	reflet.flip_h = flip
	_placer_ombre()
	temps = phase


func _placer_ombre() -> void:
	if ombre:
		ombre.flip_h = flip
		ombre.position = Vector2(-139 if flip else -181, -8)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	temps += delta
	# Vitesse et accélération mesurées sur le déplacement réel
	var p := global_position
	if _avant != Vector2.INF:
		var v := (p.x - _avant.x) / delta
		accel = lerpf(accel, (absf(v) - vitesse) / delta, 1.0 - exp(-6.0 * delta))
		vitesse = lerpf(vitesse, absf(v), 1.0 - exp(-8.0 * delta))
	_avant = p
	var m: Array = MODELES[modele]
	var f: float = m[2]
	var vague := temps * f
	# La houle soulève et fait rouler le navire ; il pique du nez quand il freine
	corps.position.y = houle * (3.4 * sin(vague) + 1.15 * sin(1.71 * vague))
	var cible_tangage := clampf(-accel * 0.0009, -0.05, 0.05)
	_tangage = lerpf(_tangage, cible_tangage, 1.0 - exp(-3.0 * delta))
	var sens := -1.0 if flip else 1.0
	corps.rotation = houle * float(m[3]) * cos(vague + 0.23 * sin(temps)) + _tangage * sens
	reflet.position = Vector2(0, corps.position.y * 0.4 + 2.0)
	reflet.rotation = -corps.rotation
	# Écume qui part de l'étrave et file le long de la coque
	if vitesse > 8.0 and randf() < clampf(vitesse / 60.0, 0.0, 1.0):
		_ecume.append([_etrave(), 0.0, randf_range(-1.0, 1.0)])
	var vivants: Array = []
	for g in _ecume:
		g[1] += delta * 0.9
		if g[1] < 1.0:
			vivants.append(g)
	_ecume = vivants
	queue_redraw()


func _etrave() -> Vector2:
	var l: Vector2 = MODELES[modele][1]
	var x := l.y * (-1.0 if flip else 1.0)
	return corps.transform * Vector2(x, 0)


func _poupe() -> Vector2:
	var l: Vector2 = MODELES[modele][1]
	var x := l.x * (-1.0 if flip else 1.0)
	return corps.transform * Vector2(x, 0)


func _draw() -> void:
	var a := _poupe()
	var b := _etrave()
	if flip:
		var c := a
		a = b
		b = c
	# a : bout gauche de la coque, b : bout droit
	var largeur := b.x - a.x
	var echelle := absf(scale.x)
	var e := 1.0 / maxf(echelle, 0.2)
	# Ombre de contact sous la coque
	for i in range(1, (5 if echelle >= 0.5 else 2) if ombre == null else 1):
		var dec := Vector2.DOWN * i * 1.6
		draw_line(a.lerp(b, i * 0.03) + dec, b.lerp(a, i * 0.03) + dec, Color(0.02, 0.06, 0.1, 0.10 * teinte.a), (5.0 + i) * minf(e, 2.0))
	draw_line(a + Vector2.DOWN, b + Vector2.DOWN, Color(0.02, 0.10, 0.16, 0.5 * teinte.a), 4.0)
	if echelle < 0.5:
		return   # au loin, l'ombre de la coque suffit
	# Clapot le long de la flottaison
	var t := temps
	var v := clampf(vitesse / (60.0 * echelle + 1.0), 0.0, 1.0)
	for i in 18:
		var u := fposmod(i * 0.618 + t * (0.03 + v * 0.25) * (-1.0 if flip else 1.0), 1.0)
		var q := a.lerp(b, u) + Vector2(0, 2 + sin(5.0 * t + i))
		draw_line(q, q + Vector2(largeur * 0.035, 0), Color(0.87, 0.96, 1, (0.18 + v * 0.3) * teinte.a), 1.4)
	# Gouttes d'écume : elles naissent à l'étrave et glissent vers l'arrière
	var etrave := _etrave()
	var arriere := -1.0 if not flip else 1.0
	for g in _ecume:
		var age: float = g[1]
		var cote: float = g[2]
		var q: Vector2 = g[0] + Vector2(arriere * age * largeur * 0.9, 2.0 + cote * 3.0 + sin(age * PI) * 3.0)
		var alpha := (1.0 - age) * 0.7 * teinte.a
		draw_line(q, q + Vector2(arriere * (5.0 + 10.0 * age), 0), Color(0.9, 0.97, 1, alpha), 1.5)
	# Moustache d'étrave et sillage quand on avance
	if v > 0.05:
		for k in 3:
			var h := 3.0 + k * 3.0 + sin(t * 9.0 + k) * 1.2
			draw_line(etrave + Vector2(0, 1), etrave + Vector2(arriere * (14.0 + k * 9.0), h), Color(1, 1, 1, v * (0.6 - k * 0.15) * teinte.a), 2.0)
		var queue := _poupe()
		for k in 6:
			var u := fposmod(t * 0.8 + k / 6.0, 1.0)
			var q := queue + Vector2(arriere * u * largeur * 0.9 * v, 3.0 + u * 6.0)
			draw_line(q, q + Vector2(arriere * 20.0 * (1.0 - u), 0), Color(0.9, 0.97, 1, (1.0 - u) * v * 0.5 * teinte.a), 2.0)
