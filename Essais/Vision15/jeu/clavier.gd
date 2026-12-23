extends Node3D
## Pilote autonome. Les flèches indiquent une direction dans le plan de la caméra.
const Foulee = preload("res://foulee.gd")
const Pas = preload("res://pas.gd")
const ACCELERATION := .9
const BASE = Foulee.PAS_MAX / Foulee.TEMPS_PAS
@export var capitaine := false
var humain
var cible := BASE
var vitesse := BASE
var temps := 0.
var origine := 0.
var actif := false
var sortie_marche := false
var relache := -1.
var duree_courte := 0.
var temps_court := 0.
var longueur_courte := 0.
var cadence_depart := 0.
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
  _: return
 if not actif:vitesse=cible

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

# Au premier pas seulement, ramener le pied vers une cible plus proche
# tant que le talon n’a pas amorcé sa réception.
func preparer_arret():
 relache = temps/Foulee.TEMPS_PAS
 cadence_depart = vitesse/Foulee.PAS_MAX
 temps_court = 0.
 var fraction := smoothstep(.04,.45,relache)
 longueur_courte = lerpf(.07,Foulee.PAS_MAX,fraction)
 var normal := (2.-relache)/cadence_depart
 duree_courte = lerpf(minf(.65,normal),normal,smoothstep(.07,.29,longueur_courte))

func finir_pas(r,dt:float) -> float:
 temps_court = minf(duree_courte,temps_court+dt)
 var t := temps_court/duree_courte
 var p := relache + cadence_depart*temps_court + (2.-relache-cadence_depart*duree_courte)*t*t*(2.-t)
 # L’interpolation logarithmique évite de reculer le bassin en cours de pas.
 var u := log((p+.03)/(relache+.03))/log(.58/(relache+.03))
 r.amplitude = exp(lerpf(log(Foulee.PAS_MAX),log(longueur_courte),smoothstep(0.,1.,u)))
 r.longueur = r.amplitude
 return p*Foulee.TEMPS_PAS

func avancer(dt:float,dir:Vector2):
 # Conserver le temps résiduel quand une image chevauche deux actions.
 while dt > 1.e-9:
  var angle := angle_difference(cadre.rotation.y,atan2(dir.x,dir.y)) if dir != Vector2.ZERO else 0.
  # Éviter une subdivision de plus à 90° après conversion depuis la base 3D.
  var cran := snappedf(angle,PI*.25)
  if absf(angle-cran)<.00001:angle=cran
  if not actif:
   if dir == Vector2.ZERO:
    sortie_marche = false
    origine += dt
    humain.sequence(0.,origine)
    return
   humain.trajet = Foulee.new(0.,angle) if absf(angle)>.001 else Foulee.new(Foulee.PAS_MAX,0.)
   # Le pilote découpe la marche et le pivot en deux trajectoires.
   humain.trajet.apres_marche = sortie_marche
   actif = true
  var r = humain.trajet
  if r.pas>1 and (dir==Vector2.ZERO or absf(angle)>.001):
   r.rassembler(temps)
  var tranche := minf(dt,r.duree-temps)
  var delta_phase := tranche
  if r.pas==1 and relache<0. and temps<.45*Foulee.TEMPS_PAS and (dir==Vector2.ZERO or absf(angle)>.001):
   preparer_arret()
  if relache>=0.:
   tranche = minf(dt,duree_courte-temps_court)
   delta_phase = finir_pas(r,tranche)-temps
  elif r.pas:
   # Intégrer la rampe puis le palier pour éviter une avance dépendante des Hz.
   var rampe := minf(dt,absf(cible-vitesse)/ACCELERATION)
   var finale := move_toward(vitesse,cible,rampe*ACCELERATION)
   var distance := (vitesse+finale)*.5*rampe+finale*(dt-rampe)
   delta_phase = distance/BASE
   # Décider du prochain pas au contact. Un pied déjà lancé finit son pas.
   if temps <= r.debut_pivot-Foulee.TEMPS_PAS+1.e-8 and dir != Vector2.ZERO and absf(angle)<.001:
    while temps+delta_phase > r.debut_pivot-Foulee.TEMPS_PAS+1.e-8:
     r.pas += 1
     r.longueur = r.pas*r.amplitude
     r.debut_pivot = (r.pas+1)*Foulee.TEMPS_PAS
     r.duree = r.debut_pivot
   tranche = dt
   if temps+delta_phase > r.duree:
    # Retrouver le temps réel du dernier contact avant de passer au pivot.
    delta_phase = r.duree-temps
    var reste := delta_phase*BASE
    var pendant_rampe := (vitesse+finale)*.5*rampe
    if reste >= pendant_rampe:
     tranche = rampe+(reste-pendant_rampe)/finale
    else:
     var acceleration := signf(cible-vitesse)*ACCELERATION
     var sortie := sqrt(maxf(0.,vitesse*vitesse+2.*acceleration*reste))
     tranche = 2.*reste/(vitesse+sortie)
   vitesse = move_toward(vitesse,cible,tranche*ACCELERATION)
  temps += delta_phase
  dt -= tranche
  humain.sequence(temps,origine)
  if temps >= r.duree-1.e-8:
   cadre.transform *= humain.transform
   origine += r.duree
   temps = 0.
   sortie_marche = r.pas>0
   relache = -1.
   actif = false
   humain.trajet = Foulee.new(0.,0.)
   humain.sequence(0.,origine)
