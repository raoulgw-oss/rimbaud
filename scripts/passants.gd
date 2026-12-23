extends Node2D
## Les gens du port, vus de loin : ils marchent, s'arrêtent, portent des sacs.
## Dessinés à la main en quelques traits (tout tient dans un seul dessin, très léger).

var chemins: Array = []      # chaque chemin : [départ, arrivée]
var nombre: Array = []       # nombre de personnes par chemin
var taille := 15.0           # hauteur d'une personne en pixels, à la ligne d'horizon y0
var y0 := 340.0
var perspective := 0.004     # grandissement par pixel quand on descend dans l'image
var pieds_dans_l_eau := false
var lumiere := Color(1.0, 0.85, 0.6)   # couleur du soleil sur les habits
var ombre_longue := 0.0      # > 0 : soleil bas, l'ombre s'allonge sur le sol (vers la droite)
var acteur := Callable()     # quelqu'un d'autre à dessiner à sa place dans la foule (le capitaine)
var acteur_y := 0.0

const HABITS := [
	Color(0.93, 0.90, 0.82), Color(0.90, 0.86, 0.76), Color(0.22, 0.28, 0.45),
	Color(0.62, 0.45, 0.30), Color(0.80, 0.78, 0.72), Color(0.50, 0.22, 0.18),
]
const PEAUX := [Color(0.36, 0.22, 0.14), Color(0.45, 0.29, 0.18), Color(0.28, 0.17, 0.11)]

var gens: Array = []
var bandes: Array = []   # bandes de marche peintes par Codex (art/personnages), si elles existent


static func ombre_portee(n: CanvasItem, tex: Texture2D, rect: Rect2, region: Rect2, pieds: Vector2, h: float, k: float) -> void:
	## L'ombre de la silhouette couchée sur le sol, à l'opposé d'un soleil bas
	var m := Transform2D(Vector2(1.25, 0), Vector2(-k, 0.40), pieds)
	n.draw_set_transform_matrix(m)
	var r := Rect2(rect.position - pieds, rect.size)
	n.draw_texture_rect_region(tex, r, region, Color(0.08, 0.03, 0.01, 0.5))
	n.draw_set_transform(Vector2.ZERO)


const UTILISER_QUAI := true   # #47 repris (d6813be) : tissus peints, visages, même échelle que le capitaine

func _charger_bandes() -> void:
	# De près (quai), les grandes bandes de Codex « quai_* » (8 cases de 64 × 128) ; au loin, les petites
	# Désactivé le 2026-12-21 : les rendus Blender quai_* (#47) font mannequins à côté du décor peint (avis à Codex)
	var prefixe := "quai_" if UTILISER_QUAI and taille > 40.0 and ResourceLoader.exists("res://art/personnages/quai_porteur.png") else ""
	for nom in ["porteur", "marcheur", "femme"]:
		var chemin := "res://art/personnages/%s%s.png" % [prefixe, nom]
		if ResourceLoader.exists(chemin):
			bandes.append({"tex": load(chemin), "sac": nom == "porteur", "nom": nom})


func _ready() -> void:
	_charger_bandes()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + chemins.size()
	for c in chemins.size():
		for i in int(nombre[c]):
			gens.append({
				"chemin": c,
				"u": rng.randf(),
				"sens": 1.0 if rng.randf() < 0.5 else -1.0,
				"vitesse": rng.randf_range(0.7, 1.2),
				"pas": rng.randf() * TAU,
				"pause": 0.0 if rng.randf() < 0.7 else rng.randf_range(0.5, 4.0),
				"habit": HABITS[rng.randi() % HABITS.size()],
				"peau": PEAUX[rng.randi() % PEAUX.size()],
				"sac": rng.randf() < 0.45,
				"echelle": rng.randf_range(0.88, 1.08),
				"silhouette": rng.randi() % 2,   # sans sac : 0 = homme qui marche, 1 = femme
			})


func _process(delta: float) -> void:
	for g in gens:
		var ch: Array = chemins[g.chemin]
		var longueur: float = (ch[0] as Vector2).distance_to(ch[1])
		if g.pause > 0.0:
			g.pause -= delta
			continue
		var v: float = taille * 1.1 * g.vitesse
		g.u += g.sens * v * delta / longueur
		g.pas += delta * 7.0 * g.vitesse
		if g.u > 1.0 or g.u < 0.0:
			# Au bout du chemin : on pose (ou on prend) son sac, on souffle, on repart
			g.u = clampf(g.u, 0.0, 1.0)
			g.sens = -g.sens
			g.pause = randf_range(1.0, 3.5)
			if pieds_dans_l_eau or randf() < 0.5:
				g.sac = not g.sac
		elif randf() < delta * 0.04:
			g.pause = randf_range(1.0, 3.0)   # on s'arrête pour causer
	queue_redraw()


func _draw() -> void:
	# Du plus loin au plus proche pour que les plus proches passent devant
	var ordre := gens.duplicate()
	ordre.sort_custom(func(a, b): return _pos(a).y < _pos(b).y)
	var acteur_fait := not acteur.is_valid()
	for g in ordre:
		if not acteur_fait and _pos(g).y > acteur_y:
			acteur.call()
			acteur_fait = true
		_personne(g)
	if not acteur_fait:
		acteur.call()


func _pos(g: Dictionary) -> Vector2:
	var ch: Array = chemins[g.chemin]
	return (ch[0] as Vector2).lerp(ch[1], g.u)


func _personne(g: Dictionary) -> void:
	if not bandes.is_empty():
		_personne_peinte(g)
		return
	var p := _pos(g)
	# Un peu plus grand quand on est plus près (plus bas dans l'image)
	var h: float = taille * g.echelle * maxf(0.6, 1.0 + (p.y - y0) * perspective)
	var marche: bool = g.pause <= 0.0
	var s: float = sin(g.pas) if marche else 0.0
	var dir: float = g.sens
	var habit: Color = g.habit
	var peau: Color = g.peau
	var clair := habit.lerp(lumiere, 0.25)
	var sombre := habit.darkened(0.35)
	var rebond := absf(s) * h * 0.03 if marche else 0.0
	var hanche := p + Vector2(0, -h * 0.45 - rebond)
	var epaule := p + Vector2(0, -h * 0.80 - rebond)
	var tete := p + Vector2(0, -h * 0.90 - rebond)
	var w := maxf(1.2, h * 0.11)
	# Ombre au sol, ou reflet dans l'eau peu profonde
	if pieds_dans_l_eau and p.y > 318.0:
		draw_line(p, p + Vector2(0, h * 0.5), Color(habit.r, habit.g, habit.b, 0.18), w * 1.6)
	draw_line(p + Vector2(-h * 0.18, 0.5), p + Vector2(h * 0.25, 0.5), Color(0, 0, 0, 0.22), maxf(1.0, h * 0.07))
	# Jambes qui se croisent
	draw_line(hanche, p + Vector2(s * h * 0.16, 0), peau.darkened(0.1), w * 0.8)
	draw_line(hanche, p + Vector2(-s * h * 0.16, 0), peau, w * 0.8)
	# Pagne ou robe : un trapèze qui s'évase vers le bas
	var bas := p.lerp(hanche, 0.45)
	var robe := PackedVector2Array([
		epaule + Vector2(-w * 1.0, 0), epaule + Vector2(w * 1.0, 0),
		bas + Vector2(w * 1.5 + s * w * 0.3, 0), bas + Vector2(-w * 1.5 + s * w * 0.3, 0)])
	draw_colored_polygon(robe, clair)
	draw_line(epaule + Vector2(-w * dir, 0), bas + Vector2(-w * 1.4 * dir, 0), sombre, maxf(1.0, w * 0.6))
	# Bras : ils balancent, ou tiennent le sac sur la tête
	if g.sac:
		var sac := tete + Vector2(0, -h * 0.13)
		draw_line(epaule + Vector2(w * 0.8, 0), sac + Vector2(w * 0.9, 0), peau, w * 0.6)
		draw_circle(sac, h * 0.12, Color(0.72, 0.62, 0.45).lerp(lumiere, 0.15))
		draw_circle(sac + Vector2(-h * 0.03, -h * 0.03), h * 0.06, Color(0.82, 0.73, 0.55))
	else:
		draw_line(epaule + Vector2(w * 0.6 * dir, 0), epaule + Vector2((w * 0.6 - s * h * 0.12) * dir, h * 0.30), peau, w * 0.6)
	# Tête et turban
	draw_circle(tete, h * 0.075, peau)
	draw_circle(tete + Vector2(0, -h * 0.05), h * 0.07, Color(0.95, 0.93, 0.86) if habit.v > 0.5 else Color(0.85, 0.80, 0.70))


func _personne_peinte(g: Dictionary) -> void:
	# Une image de la bande de marche : 8 images de 32×64, pieds en bas au milieu
	var p := _pos(g)
	var h: float = taille * g.echelle * maxf(0.6, 1.0 + (p.y - y0) * perspective)
	# Avec un sac : le porteur. Sans sac : toujours la même silhouette pour cette personne.
	var voulu: String = "porteur" if g.sac else ("femme" if g.silhouette == 1 else "marcheur")
	var choix: Dictionary = bandes[0]
	for b in bandes:
		if b.nom == voulu:
			choix = b
			break
	if choix.nom != voulu and not g.sac:
		for b in bandes:
			if not b.sac:
				choix = b
				break
	var tex: Texture2D = choix.tex
	var n := 8
	var cw := tex.get_width() / 8.0          # largeur d'une case : 32 (rades) ou 64 (quai)
	var ch := float(tex.get_height())
	var image := int(fposmod(g.pas, TAU) / TAU * n) % n if g.pause <= 0.0 else 0
	var l := h * cw / ch
	var rect := Rect2(p.x - l * 0.5, p.y - h, l, h)
	if g.sens < 0.0:
		rect = Rect2(p.x + l * 0.5, p.y - h, -l, h)
	if ombre_longue > 0.0 and h > 40.0:
		ombre_portee(self, tex, rect, Rect2(image * cw, 0, cw, ch), p, h, ombre_longue)
	if h > 40.0:
		# De près : une ombre ronde et douce sous les pieds
		draw_set_transform(p, 0.0, Vector2(1.0, 0.25))
		draw_circle(Vector2.ZERO, h * 0.17, Color(0, 0, 0, 0.18))
		draw_circle(Vector2.ZERO, h * 0.11, Color(0, 0, 0, 0.12))
		draw_set_transform(Vector2.ZERO)
	else:
		draw_line(p + Vector2(-h * 0.18, 0.5), p + Vector2(h * 0.25, 0.5), Color(0, 0, 0, 0.22), maxf(1.0, h * 0.07))
	draw_texture_rect_region(tex, rect, Rect2(image * cw, 0, cw, ch))
