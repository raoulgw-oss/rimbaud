extends Node2D
const VERSION := "Aden 0.3.6"
var rapport := ""
var fichier := ""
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
    add_child(preload("rade.gd").new())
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
    get_window().title = "Rimbaud — " + VERSION
    compteur.text = "… images/s"
    prochaine_mesure = Time.get_ticks_msec() + 1000
    add_child(compteur)
    choisir_mode(2)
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
    if event is InputEventKey and event.keycode == KEY_C and event.pressed and not event.echo and not rapport.is_empty():
        DisplayServer.clipboard_set(rapport)
        afficher_bilan("Bilan copié" if DisplayServer.clipboard_get() == rapport else "Copie indisponible")
        compteur.show()
        get_viewport().set_input_as_handled()
    if event is InputEventKey and event.keycode == KEY_T and event.pressed and not event.echo:
        comparaison = true
        duree_test = 10
        bilan = ""
        rapport = ""
        compteur.show()
        choisir_mode(0)
        get_viewport().set_input_as_handled()
    if event is InputEventKey and event.keycode in [KEY_F3, KEY_I] and event.pressed and not event.echo:
        compteur.visible = not compteur.visible
        prochaine_mesure = 0
        get_viewport().set_input_as_handled()

var comparaison := false
var duree_test := 30
const MODES = ["Complet", "Sans reflets des coques", "Léger"]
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
    for bateau in [$Voilier0, $Voilier1, $Voilier2]:
        bateau.reflet.visible = mode == 0
        bateau.animer_toile = mode != 2
        bateau.corps.modulate = Color(0.76, 0.67, 0.64) if mode == 2 else Color.WHITE
        bateau.temps = 0.0
    temps = 0.0
    debut = 0
    dernier = Time.get_ticks_usec() + 2000000
    minimum = INF
    cumul = 0
    echantillons = 0
    etat = MODES[mode] + " · Mesure en cours"
    prochaine_mesure = 0

func mesurer() -> void:
    if mode >= MODES.size():
        return
    var maintenant := Time.get_ticks_usec()
    if maintenant < dernier:
        return
    if debut == 0:
        debut = maintenant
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
    etat = "%s · %d/%d s" % [MODES[mode], echantillons, duree_test]
    if echantillons < duree_test:
        return
    var moyenne := cumul * 1000000.0 / (maintenant - debut)
    bilan += "\n%s   %.1f   /   %.1f" % [MODES[mode], moyenne, minimum]
    if mode < MODES.size()-1:
        choisir_mode(mode+1)
    else:
        if comparaison:
            choisir_mode(2)
        mode = MODES.size()
        rapport = "%s · %s · %d × %d\n%d s par mode · moyenne / minimum sur 1 s (images/s)%s\n" % [
            VERSION, Time.get_datetime_string_from_system(false, true),
            get_window().size.x, get_window().size.y, duree_test, bilan]
        print(rapport)
        fichier = enregistrer_bilan()
        afficher_bilan("C pour copier")

func enregistrer_bilan() -> String:
    var nom := "Bilan-Aden-" + Time.get_datetime_string_from_system().replace(":", "-") + ".txt"
    for dossier in [OS.get_executable_path().get_base_dir(), "user://"]:
        var chemin: String = dossier.path_join(nom)
        var sortie := FileAccess.open(chemin, FileAccess.WRITE)
        if sortie != null:
            var ok := sortie.store_string(rapport)
            sortie.flush()
            ok = ok and sortie.get_error() == OK
            sortie.close()
            if ok:
                return nom if dossier != "user://" else ProjectSettings.globalize_path(chemin)
    return "Enregistrement impossible"

func afficher_bilan(message: String) -> void:
    etat = "Léger · Bilan · moyenne / minimum sur 1 s (i/s)" + bilan
    etat += "\n" + message + "   ·   " + fichier
    prochaine_mesure = 0
