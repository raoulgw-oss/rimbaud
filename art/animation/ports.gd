extends Node2D
# Préversion graphique isolée. Les dessins et les sons sont communs au jeu.
var boutique := false
var marchand: Sprite2D
var vue := Node2D.new()
var plans := {}
var temps := 0.0
var zeila := false
var muet := false
var info := Label.new()
var prochain := 0
var barque: Sprite2D
var ombre: Sprite2D
var bateau: Sprite2D
var contact: Sprite2D
var ambiances: Array[AudioStreamPlayer] = []
var sons := {}
var coup := 0.0
var vague := 0.0
var son_actif := 0
var nom := ""

func _ready() -> void:
    get_tree().auto_accept_quit = false
    get_window().title = "Rimbaud — Aden et Zeila 0.3.11"
    get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
    get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
    get_window().content_scale_size = Vector2i(960,540)
    scale = Vector2.ONE * 0.75
    add_child(vue)
    for cle in ["aden_ambiance","zeila_ambiance","vagues_coque","rames","voile","pieces"]:
        var p := AudioStreamPlayer.new()
        var flux := load("res://art/sons/" + cle + ".ogg") as AudioStreamOggVorbis
        flux.loop = cle.ends_with("_ambiance")
        p.stream = flux
        add_child(p)
        sons[cle] = p
        if flux.loop:
            p.volume_db = -60
            ambiances.append(p)
        else:
            p.volume_db = -10
    info.position = Vector2(18,13)
    info.add_theme_font_size_override("font_size",22)
    info.add_theme_color_override("font_outline_color",Color("12202b"))
    info.add_theme_constant_override("outline_size",7)
    add_child(info)
    escale("--zeila" in OS.get_cmdline_user_args())

func plan(image: String, x: float, y: float, profondeur := 0.0) -> Sprite2D:
    var s := Sprite2D.new()
    s.texture = load("res://art/" + image + ".png")
    s.centered = false
    s.position = Vector2(x,y)
    vue.add_child(s)
    if profondeur > 0:
        plans[s] = Vector2(x,profondeur)
    return s

func escale(z: bool) -> void:
    zeila = z
    son_actif = int(z)
    nom = "Zeila" if z else "Aden"
    temps = 0
    prochain = 0
    coup = 0.65
    vague = 2.4
    plans.clear()
    for enfant in vue.get_children():
        enfant.queue_free()
    sons["rames"].stop()
    if not ambiances[son_actif].playing:
        ambiances[son_actif].play()
    sons["vagues_coque"].stop()
    if boutique:
        var dossier := "etals/" + nom.to_lower() + "/"
        plan(dossier + "fond",0,0)
        marchand = plan(dossier + "marchand",120,480)
        marchand.offset.y = -440
        plan(dossier + "marchandise",150,470)
        for pos in [Vector2(958,492),Vector2(1045,497),Vector2(905,554),Vector2(993,561),Vector2(1081,557)]:
            plan("etals/sac",pos.x,pos.y)
        return
    if z:
        plan("zeila/ciel",0,0)
        plan("zeila/eau",0,287)
        plan("zeila/ville",306,177,0.16)
        plan("relief/zeila_brume",0,210).scale.x = 2.5
        plan("zeila/banc",0,266)
        ombre = plan("relief/ombre_barque",780,457)
        barque = plan("zeila/barque",790,412)
        barque.centered = true
    else:
        plan("ciel",0,0)
        plan("eau",0,292)
        plan("cote",245,49,0.10)
        plan("relief/aden_brume",0,210).scale.x = 2.5
        plan("ville",540,146,0.30)
        plan("relief/aden_ombre_quai",668,346,0.54)
        plan("quai",656,318,0.54)
    var oiseaux := preload("rade.gd").new()
    vue.add_child(oiseaux)
    if z:
        oiseaux.reflets.clear()
        oiseaux.modulate = Color(0.65,0.75,0.85,0.82)
    contact = plan("relief/ombre_sambouk",0,0)
    bateau = plan("navires/sambouk",0,0)
    bateau.centered = true
    bateau.region_enabled = true
    bateau.region_rect = Rect2(0,0,320,240)
    bateau.offset.y = -120
    bateau.modulate = Color.WHITE if z else Color(0.81,0.69,0.64)
    if z:
        plan("relief/zeila_corail",925,610,1.0)
    else:
        plan("relief/aden_basalte",940,596,1.0)

func _process(delta: float) -> void:
    temps += delta
    for i in 2:
        var p := ambiances[i]
        var cible := -7.0 if i == son_actif else -60.0
        if p.playing and p.volume_db != cible:
            p.volume_db = move_toward(p.volume_db,cible,delta*58)
            if p.volume_db <= -60:
                p.stop()
    if info.visible and Time.get_ticks_msec() >= prochain:
        var lieu := nom
        if boutique:
            lieu += " · " + ("Abdi" if zeila else "Saïd")
        info.text = "%s   %d i/s    E  %s    Espace  changer de port    M  son    I  masquer" % [lieu,Engine.get_frames_per_second(),"quai" if boutique else "échoppe"]
        prochain = Time.get_ticks_msec()+500
    if boutique:
        marchand.scale.y = 1.0 + 0.006*sin(temps*1.6)
        return
    # L'arrivée ralentit, puis l'observateur dérive doucement.
    var approche := smoothstep(0.0,7.5,temps)
    var decalage := 52.0*(1.0-approche) + 10*sin(temps*.34)
    for s in plans:
        var ancre: Vector2 = plans[s]
        s.position.x = ancre.x + decalage*ancre.y
    bateau.position = Vector2(lerpf(175,395 if zeila else 504,approche)+7*sin(temps*.55),
        (579 if zeila else 576)+2.5*sin(temps*1.7))
    bateau.rotation = .017*cos(temps*1.7)
    contact.position = bateau.position + Vector2(-21,-9).rotated(bateau.rotation)
    contact.centered = true
    contact.position.y += 21
    contact.rotation = bateau.rotation
    if temps >= vague:
        sons["vagues_coque"].pitch_scale = randf_range(.85,1.08)
        sons["vagues_coque"].play()
        vague = temps + randf_range(3.2,6.1)
    if zeila:
        var rame := (temps-.65)*TAU/3.3
        barque.position = Vector2(854+decalage*.58+13*sin(temps*.3)+2.4*sin(rame),437+1.6*sin(rame))
        barque.rotation = -.023*cos(rame)
        ombre.position = barque.position + Vector2(-85,18)
        if temps >= coup:
            sons["rames"].pitch_scale = randf_range(.94,1.05)
            sons["rames"].play()
            coup += 3.3
func _unhandled_key_input(e: InputEvent) -> void:
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_E:
                boutique = not boutique
                escale(zeila)
            KEY_SPACE: escale(not zeila)
            KEY_M:
                muet = not muet
                AudioServer.set_bus_mute(0,muet)
            KEY_I, KEY_F3: info.visible = not info.visible
            KEY_V: sons["voile"].play()
            KEY_P: sons["pieces"].play()
        prochain = 0

# Laisser au mixeur le temps de libérer les flux Vorbis avant la fermeture.
func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and is_processing():
        set_process(false)
        set_process_unhandled_key_input(false)
        for lecteur in sons.values():
            lecteur.stop()
            lecteur.stream = null
        await get_tree().create_timer(0.25).timeout
        get_tree().quit()
