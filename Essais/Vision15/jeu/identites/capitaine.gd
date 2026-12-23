extends "res://pas.gd"
## Copie du capitaine du joueur. Le portrait fait partie du maillage complet.
const FACE = preload("res://identites/capitaine.res")
const DOS = preload("res://identites/capitaine_dos.res")
var costume := MeshInstance3D.new()

func _ready():
 super._ready()
 # Les semelles du capitaine descendent 1,832 mm sous celles du modèle commun.
 squelette.position.y += .001832
 for m in morceaux:m.hide()
 costume.mesh = FACE
 costume.skin = morceaux[0].skin
 costume.skeleton = NodePath("..")
 costume.extra_cull_margin = .4
 var mat := ShaderMaterial.new()
 mat.shader = preload("res://identites/capitaine.gdshader")
 costume.material_override = mat
 squelette.add_child(costume)

func sequence(t:float,origine_repos:float=0.):
 super.sequence(t,origine_repos)
 var p = trajet.phase(t)
 var poids = minf(1.,trajet.amplitude/.32)*smoothstep(0.,1.,p)*(1.-smoothstep(trajet.pas,trajet.pas+1.,p))
 var phase = p*PI
 costume.set_instance_shader_parameter("geste",Vector4(sin(phase-.7),sin(2.*phase-.4),cos(.25*phase),sin(.5*phase))*poids)

func regler_detail(camera:Camera3D):
 var dos := false
 if camera and camera.projection==Camera3D.PROJECTION_PERSPECTIVE:
  var v := camera.global_position-global_position
  var arriere := -global_basis.z
  var alignement := Vector2(v.x,v.z).normalized().dot(Vector2(arriere.x,arriere.z).normalized())
  var loin := v.length()*720./maxf(1.,camera.get_viewport().get_visible_rect().size.y*camera.get_camera_projection()[1].y*tan(PI/8.))
  dos = alignement > (.72 if costume.mesh==DOS else .82) and loin > (4. if costume.mesh==DOS else 4.5)
 var cible = DOS if dos else FACE
 if costume.mesh!=cible:costume.mesh=cible
