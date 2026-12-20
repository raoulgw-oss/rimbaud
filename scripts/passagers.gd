extends Node2D
## Rimbaud et Righas debout sur le pont du sambouk, avec les cinq ballots de la maison Bardey.
## Ce nœud est un enfant de la coque (il suit la houle et le roulis).
## Si Codex a livré art/rimbaud/pont.png (et righas.png), on prend ses images ;
## sinon on dessine deux silhouettes simples.

const PONT := -26.0          # hauteur du pont sous la coque (repère de l'image du sambouk)
const X_RIMBAUD := 62.0
const X_RIGHAS := 84.0

var en_barque := false      # assis dans la barque de Zeila (enfant de la barque)
var alpha := 1.0
var cible_alpha := 1.0
var t := 0.0
var tex_rimbaud: Texture2D
var tex_righas: Texture2D


func _ready() -> void:
	tex_rimbaud = _charger("res://art/rimbaud/pont.png")
	tex_righas = _charger("res://art/rimbaud/righas_pont.png")   # righas.png est son portrait


func _charger(chemin: String) -> Texture2D:
	return load(chemin) if ResourceLoader.exists(chemin) else null


func _process(delta: float) -> void:
	t += delta
	alpha = move_toward(alpha, cible_alpha, delta * 1.6)
	visible = alpha > 0.01
	var corps := get_parent() as Sprite2D
	if corps and not en_barque:
		scale.x = -1.0 if corps.flip_h else 1.0
	queue_redraw()


func _draw() -> void:
	var a := alpha
	if en_barque:
		# Assis dans la barque : on ne voit que le haut du corps
		_personne(64.0, 30.0, null, false, a, 18.0 + 20.0 * 30.0 / 45.0)
		_personne(88.0, 34.0, null, true, a, 18.0 + 20.0 * 34.0 / 45.0)
		return
	# Les ballots sont rangés dans la cale : sur le pont, on ne voit que les deux passagers
	if tex_righas:
		_personne(80.0, 34.0, tex_righas, false, a, -30.0)
	else:
		_personne(X_RIGHAS, 38.0, null, false, a)
	if tex_rimbaud:
		# Repère donné par Codex (PR 29) : 16 × 37 px, pieds en (218, 210) sur l'image du sambouk
		_personne(58.0, 37.0, tex_rimbaud, true, a, -30.0)
	else:
		_personne(X_RIMBAUD, 45.0, null, true, a)


func _ballots(a: float) -> void:
	# Cinq ballots de cotonnades, ficelés, rangés au pied du mât
	var places := [Vector2(26, 0), Vector2(37, 0), Vector2(48, 0), Vector2(31, -8), Vector2(42, -8)]
	for p in places:
		# Ballot de toile écrue, bombé, serré par deux cordes
		var c := Vector2(p.x, PONT + p.y - 4.5)
		draw_set_transform(c, 0.0, Vector2(1.0, 0.72))
		draw_circle(Vector2.ZERO, 6.6, Color(0.30, 0.22, 0.14, 0.85 * a))
		draw_circle(Vector2.ZERO, 6.0, Color(0.60, 0.52, 0.40, a))
		draw_circle(Vector2(-1.2, -1.6), 4.0, Color(0.70, 0.62, 0.48, a))
		draw_set_transform(Vector2.ZERO)
		for dx in [-2.2, 2.2]:
			draw_line(c + Vector2(dx, -4.2), c + Vector2(dx, 4.2), Color(0.40, 0.27, 0.16, a), 1.0)


func _personne(x: float, h: float, tex: Texture2D, est_rimbaud: bool, a: float, pont := PONT) -> void:
	# Ils gardent l'équilibre : le corps reste presque droit quand le navire roule
	var corps := get_parent() as Node2D
	var penche := -(corps.rotation if corps else 0.0) * 0.7
	if en_barque:
		penche = 0.0
	var souffle := sin(t * (1.7 if est_rimbaud else 2.1)) * 0.4
	draw_set_transform(Vector2(x, pont), penche, Vector2.ONE)
	# Ombre au pied
	if not en_barque:
		draw_set_transform(Vector2(x, pont), penche, Vector2(1.0, 0.3))
		draw_circle(Vector2.ZERO, 6.0, Color(0.1, 0.06, 0.03, 0.35 * a))
		draw_set_transform(Vector2(x, pont), penche, Vector2.ONE)
	if tex:
		var k := h / tex.get_height()
		var taille := tex.get_size() * k
		draw_texture_rect(tex, Rect2(Vector2(-taille.x * 0.5, -taille.y + souffle), taille), false, Color(1, 1, 1, a))
		draw_set_transform(Vector2.ZERO)
		return
	var u := h / 45.0
	var filet := Color(0.18, 0.11, 0.06, a)
	var peau := Color(0.86, 0.66, 0.50, a) if est_rimbaud else Color(0.72, 0.52, 0.38, a)
	var habit := Color(0.90, 0.86, 0.76, a) if est_rimbaud else Color(0.26, 0.24, 0.24, a)
	var habit_ombre := Color(0.70, 0.66, 0.58, a) if est_rimbaud else Color(0.24, 0.16, 0.10, a)
	var pantalon := Color(0.82, 0.78, 0.68, a) if est_rimbaud else Color(0.20, 0.17, 0.15, a)
	# Jambes (cachées par le bordé quand ils sont assis dans la barque)
	for dx in ([] if en_barque else [-2.6, 2.6]):
		draw_rect(Rect2(Vector2(dx * u - 1.6 * u, -20 * u), Vector2(3.2 * u, 20 * u)), pantalon)
	if not en_barque:
		draw_rect(Rect2(Vector2(-4.6 * u, -1.4 * u), Vector2(4 * u, 1.6 * u)), filet)
		draw_rect(Rect2(Vector2(1.0 * u, -1.4 * u), Vector2(4 * u, 1.6 * u)), filet)
	# Veste
	var veste := PackedVector2Array([
		Vector2(-5.2 * u, -20 * u), Vector2(5.2 * u, -20 * u),
		Vector2(4.6 * u, -34 * u + souffle), Vector2(-4.6 * u, -34 * u + souffle)])
	draw_colored_polygon(veste, habit)
	draw_colored_polygon(PackedVector2Array([veste[1], veste[2], Vector2(1.5 * u, -34 * u + souffle), Vector2(2.0 * u, -20 * u)]), habit_ombre)
	draw_polyline(PackedVector2Array([veste[0], veste[1], veste[2], veste[3], veste[0]]), filet, 1.0)
	# Bras : Rimbaud a les mains dans le dos, Righas tient la rambarde
	if est_rimbaud:
		draw_line(Vector2(-4.6 * u, -33 * u), Vector2(-5.6 * u, -24 * u), habit_ombre, 2.6 * u)
	else:
		draw_line(Vector2(4.4 * u, -33 * u), Vector2(8.5 * u, -22 * u), Color(0.86, 0.80, 0.70, a), 2.6 * u)
		draw_circle(Vector2(8.8 * u, -21.5 * u), 1.4 * u, peau)
	# Tête
	var tete := Vector2(0, -38.5 * u + souffle)
	draw_rect(Rect2(Vector2(-1.2 * u, -35.5 * u + souffle), Vector2(2.4 * u, 2 * u)), peau)
	draw_circle(tete, 3.6 * u, peau)
	if est_rimbaud:
		# Cheveux courts et chapeau de toile clair à large bord
		draw_circle(tete + Vector2(-0.8 * u, -0.6 * u), 3.4 * u, Color(0.36, 0.24, 0.14, a))
		draw_circle(tete + Vector2(0.9 * u, 0.4 * u), 3.0 * u, peau)
		draw_rect(Rect2(tete + Vector2(-7.0 * u, -3.4 * u), Vector2(14 * u, 1.6 * u)), Color(0.92, 0.88, 0.78, a))
		draw_rect(Rect2(tete + Vector2(-3.4 * u, -7.0 * u), Vector2(6.8 * u, 3.8 * u)), Color(0.94, 0.90, 0.80, a))
		draw_rect(Rect2(tete + Vector2(-3.4 * u, -4.4 * u), Vector2(6.8 * u, 1.0 * u)), Color(0.40, 0.28, 0.18, a))
	else:
		# Cheveux noirs ondulés et moustache, comme le portrait de Codex
		draw_circle(tete + Vector2(0, -1.6 * u), 3.5 * u, Color(0.10, 0.07, 0.05, a))
		draw_circle(tete + Vector2(0.6 * u, 0.6 * u), 3.0 * u, peau)
		draw_line(tete + Vector2(-0.6 * u, 1.6 * u), tete + Vector2(2.6 * u, 1.6 * u), Color(0.18, 0.12, 0.08, a), 1.2)
	draw_set_transform(Vector2.ZERO)
