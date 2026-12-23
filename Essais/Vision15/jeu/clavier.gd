extends Node3D
## Pilote autonome. Les flèches indiquent une direction dans le plan de la caméra.
const Foulee = preload("res://foulee.gd")
const Pas = preload("res://pas.gd")
const BASE = Foulee.PAS_MAX / Foulee.TEMPS_PAS
@export var capitaine := false
var humain
var cible := BASE
var vitesse := BASE
var temps := 0.
var origine := 0.
var actif := false
var cadre := Node3D.new()
var camera := Camera3D.new()
var info := Label.new()

func _ready():
 humain = load("res://identites/capitaine.gd").new() if capitaine else Pas.new()
 add_child(cadre)
 humain.lecture = false
 humain.trajet = Foulee.new(0.,0.)
 cadre.add_child(humain)
 humain.sequence(0.)
 add_child(camera)
 camera.fov = 45.
 camera.environment = Environment.new()
 camera.environment.background_mode = Environment.BG_COLOR
 camera.environment.background_color = Color("dfd2bd")
 info.position = Vector2(16,12)
 info.add_theme_color_override("font_color",Color("39291c"))
 add_child(info)
 suivre()

func _unhandled_key_input(e:InputEvent):
 if not e.pressed or e.echo:return
 match e.keycode:
  KEY_PLUS, KEY_EQUAL, KEY_KP_ADD: cible = minf(1.25,cible+.1)
  KEY_MINUS, KEY_KP_SUBTRACT: cible = maxf(.45,cible-.1)

func direction() -> Vector2:
 var x := int(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D))
 x -= int(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A))
 var z := int(Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S))
 z -= int(Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_W))
 return Vector2(x,z)

func _physics_process(dt):
 avancer(dt,direction())
 suivre()

func suivre():
 # La caméra ne suit ni le balancement du bassin ni la hauteur de la tête.
 var centre:Vector3 = humain.global_position + Vector3.UP*.88
 camera.position = centre + Vector3(0,.48,2.85)
 camera.look_at(centre)
 info.text = "Flèches ou ZQSD     − / +     Allure cible %.2f m/s" % cible

func avancer(dt:float,dir:Vector2):
 # Conserver le temps résiduel quand une image chevauche deux actions.
 while dt > 1.e-9:
  var angle := angle_difference(cadre.rotation.y,atan2(dir.x,dir.y)) if dir != Vector2.ZERO else 0.
  if not actif:
   if dir == Vector2.ZERO:
    origine += dt
    humain.sequence(0.,origine)
    return
   humain.trajet = Foulee.new(0.,angle) if absf(angle)>.001 else Foulee.new(Foulee.PAS_MAX,0.)
   actif = true
  var r = humain.trajet
  var taux := 1.
  if r.pas:
   vitesse = move_toward(vitesse,cible,dt*.9)
   taux = vitesse/BASE
   # Décider du prochain pas au contact. Un pied déjà lancé finit son pas.
   if temps <= r.debut_pivot-Foulee.TEMPS_PAS+1.e-8 and dir != Vector2.ZERO and absf(angle)<.001:
    if temps+dt*taux > r.debut_pivot-Foulee.TEMPS_PAS+1.e-8:
     r.pas += 1
     r.longueur = r.pas*r.amplitude
     r.debut_pivot = (r.pas+1)*Foulee.TEMPS_PAS
     r.duree = r.debut_pivot
  var tranche := minf(dt,(r.duree-temps)/taux)
  temps += tranche*taux
  dt -= tranche
  humain.sequence(temps,origine)
  if temps >= r.duree-1.e-8:
   cadre.transform *= humain.transform
   origine += r.duree
   temps = 0.
   actif = false
   humain.trajet = Foulee.new(0.,0.)
   humain.sequence(0.,origine)
