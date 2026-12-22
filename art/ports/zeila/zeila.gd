extends Node3D
const GRAIN=preload("res://art/ports/zeila/grain.res")
const BOIS=preload("res://art/ports/zeila/matiere.gdshader")
var position_sol=Vector2.ZERO
var angle=0.
var inclinaison=0.
var attente_rade=false
@onready var cam:Camera3D=$Camera3D

func materiau(source:Shader)->ShaderMaterial:
 var m=ShaderMaterial.new()
 m.shader=source
 m.set_shader_parameter("grain",GRAIN)
 return m

func piece(parent:Node3D,modele:Mesh,genre:int,nom:String):
 var obj=MeshInstance3D.new()
 obj.name=nom
 obj.mesh=modele
 obj.material_override=materiau(BOIS)
 obj.material_override.set_shader_parameter("type",genre)
 parent.add_child(obj)
 if genre==3:
  var reflet=MeshInstance3D.new()
  reflet.name=nom+"Reflet"
  reflet.mesh=modele
  reflet.material_override=materiau(preload("res://art/ports/zeila/reflet.gdshader"))
  reflet.extra_cull_margin=2.
  reflet.visibility_range_end=26.
  reflet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  parent.add_child(reflet)

func _ready():
 var monde=WorldEnvironment.new()
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.sky_material=materiau(preload("res://art/ports/zeila/ciel.gdshader"))
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color(.77,.85,1.)
 env.ambient_light_energy=.565
 monde.environment=env
 add_child(monde)
 var soleil=DirectionalLight3D.new()
 soleil.light_energy=.905
 soleil.light_color=Color(1.,.934,.817)
 soleil.shadow_enabled=true
 soleil.directional_shadow_max_distance=67.
 add_child(soleil)
 soleil.look_at(Vector3(-.72,-1.,-.51))
 piece(self,preload("res://art/ports/zeila/sable.res"),0,"Plage")
 piece(self,preload("res://art/ports/zeila/recifs.res"),1,"Recifs")
 piece(self,preload("res://art/ports/zeila/remparts.res"),2,"FrontDeMer")
 piece(self,preload("res://art/ports/zeila/debarquement.res"),4,"Ballots")
 piece(self,preload("res://art/ports/zeila/mouillage.res"),5,"Mouillage")
 $Mouillage.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 piece($Barque,preload("res://art/ports/zeila/coque.res"),3,"Coque")
 piece($Barque,preload("res://art/ports/zeila/rames.res"),3,"Rames")
 var eau=MeshInstance3D.new()
 eau.name="Mer"
 var plan=PlaneMesh.new()
 plan.size=Vector2(3500,3500)
 eau.mesh=plan
 eau.material_override=materiau(preload("res://art/ports/zeila/mer.gdshader"))
 eau.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(eau)
 aller_a("vue_plage")

func aller_a(nom:String)->bool:
 if not nom.is_valid_identifier():return false
 var rep=$Reperes.get_node_or_null(NodePath(nom)) as Marker3D
 if not rep:return false
 position_sol=Vector2(rep.position.x,rep.position.z)
 angle=rep.rotation.y
 inclinaison=rep.rotation.x
 cam.position=rep.position+Vector3.UP*1.7
 cam.rotation=Vector3(inclinaison,angle,0.)
 return true

func arriver():
 attente_rade=false
 aller_a("vue_panorama")
