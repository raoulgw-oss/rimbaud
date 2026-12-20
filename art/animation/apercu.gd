extends Node2D
const NAVIRE = preload("navire.gd")
var temps := 0.0
var compteur := Label.new()
var prochaine_mesure := 0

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
    add_child(rade)
    for i in [2,0,1]:
        var bateau := NAVIRE.new()
        bateau.modele = i
        bateau.phase = i * 2.3
        bateau.scale = Vector2.ONE * Vector3(0.84,1.15,0.49)[i]
        bateau.vitesse = Vector3(0.32,0.86,0.56)[i]
        bateau.name = "Voilier%d" % i
        add_child(bateau)
    compteur.position = Vector2(16, 12)
    compteur.add_theme_font_size_override("font_size", 22)
    compteur.add_theme_color_override("font_outline_color", Color("101820"))
    compteur.add_theme_constant_override("outline_size", 7)
    get_window().content_scale_size = Vector2i(1280, 720)
    get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
    get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
    get_window().title = "Rimbaud — Aden 0.3.8"
    compteur.text = "… images/s"
    prochaine_mesure = Time.get_ticks_msec() + 1000
    add_child(compteur)
    choisir_mode(0)
    _process(0.0)

func _process(delta: float) -> void:
    temps += delta
    mesurer()
    if compteur.visible and Time.get_ticks_msec() >= prochaine_mesure:
        compteur.text = "%d images/s   ·   %s" % [Engine.get_frames_per_second(), etat]
        prochaine_mesure = Time.get_ticks_msec() + 500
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

func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.keycode == KEY_T and event.pressed and not event.echo:
        bilan = ""
        compteur.show()
        choisir_mode(0)
        get_viewport().set_input_as_handled()
    if event is InputEventKey and event.keycode in [KEY_F3, KEY_I] and event.pressed and not event.echo:
        compteur.visible = not compteur.visible
        prochaine_mesure = 0
        get_viewport().set_input_as_handled()

var rade := preload("rade.gd").new()
const DUREE_TEST := 10
const MODES = ["1280 × 720", "Direct", "960 × 540", "640 × 360"]
const TAILLES = [Vector2i(1280, 720), Vector2i(1280, 720), Vector2i(960, 540), Vector2i(640, 360)]
var mode := 0
var etat := ""
var bilan := ""
var debut := 0
var dernier := 0
var images := 0
var echantillons := 0
var cumul := 0
var minimum := INF

func choisir_mode(index: int) -> void:
    mode = index
    # Même scène en mode léger pour chaque mesure. Seul le rendu change.
    var taille: Vector2i = TAILLES[index]
    get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if index == 1 else Window.CONTENT_SCALE_MODE_VIEWPORT
    get_window().content_scale_size = taille
    scale = Vector2(taille) / Vector2(1280, 720)
    rade.temps = 0.0
    for bateau in [$Voilier0, $Voilier1, $Voilier2]:
        bateau.reflet.visible = false
        bateau.animer_toile = false
        bateau.corps.modulate = Color(0.76, 0.67, 0.64)
        bateau.temps = 0.0
    temps = 0.0
    debut = 0
    dernier = Time.get_ticks_usec() + 2000000
    minimum = INF
    cumul = 0
    echantillons = 0
    actualiser_progression()
    prochaine_mesure = 0

func mesurer() -> void:
    if mode >= MODES.size():
        return
    var maintenant := Time.get_ticks_usec()
    if maintenant < dernier:
        return
    if debut == 0:
        debut = maintenant
        actualiser_progression()
        dernier = maintenant
        images = Engine.get_frames_drawn()
        return
    var duree := maintenant - dernier
    if duree < 1000000:
        return
    var total := Engine.get_frames_drawn()
    var nombre := total - images
    minimum = minf(minimum, nombre * 1000000.0 / duree)
    cumul += nombre
    dernier = maintenant
    images = total
    echantillons += 1
    actualiser_progression()
    if echantillons < DUREE_TEST:
        return
    var moyenne := cumul * 1000000.0 / (maintenant - debut)
    var nom: String = MODES[mode]
    if mode == 1:
        nom += " %d × %d" % [get_window().size.x, get_window().size.y]
    bilan += "\n%s   %.1f   /   %.1f" % [nom, moyenne, minimum]
    if mode < MODES.size()-1:
        choisir_mode(mode+1)
    else:
        choisir_mode(0)
        mode = MODES.size()
        etat = "100 % · Bilan · moyenne / minimum sur 1 s (i/s)" + bilan

func actualiser_progression() -> void:
    # Le test T cumule les mesures des trois modes, sans remise à zéro entre eux.
    var etape := mode
    var total := DUREE_TEST * MODES.size()
    var pourcentage := floori(100.0 * (etape * DUREE_TEST + echantillons) / total)
    var titre := "Test %d/%d · " % [mode + 1, MODES.size()]
    etat = "%d %% · %s%s" % [pourcentage, titre, MODES[mode]]
    if echantillons == 0:
        etat += " · Préparation" if debut == 0 else " · Mesure"
