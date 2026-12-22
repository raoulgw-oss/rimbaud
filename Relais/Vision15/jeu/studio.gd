extends Node3D
var h=preload("res://humain_v3.gd").new()
var cam=Camera3D.new()
var arthur=preload("res://arthur.glb").instantiate()
var etat={}
var phase=0.
var tete:int
var fenetre
var actif=false
var timer=0.
func _ready():
 Engine.max_fps=60
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("eae4d7")
 cam.environment=env
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 add_child(cam)
 var sol=MeshInstance3D.new()
 sol.mesh=PlaneMesh.new()
 sol.mesh.size=Vector2(7,7)
 var ombre=ShaderMaterial.new()
 ombre.shader=Shader.new()
 ombre.shader.code="""shader_type spatial;
 render_mode unshaded;
 varying vec2 plan;
 void vertex(){plan=VERTEX.xz;}
 void fragment(){
 float r=length(plan);
 float t=exp(-dot(plan*vec2(2.8,4.7),plan*vec2(2.8,4.7)));
 float trait=1.-smoothstep(.001,.0035,abs(r-.568));
 ALBEDO=mix(vec3(.918,.894,.843),vec3(.43,.36,.25),.56*t+.29*trait+.06*(1.-smoothstep(.55,.565,r)));
 }"""
 sol.material_override=ombre
 add_child(sol)
 h.lecture=false
 add_child(h)
 tete=h.squelette.find_bone("head")
 h.add_child(arthur)
 var cou=MeshInstance3D.new()
 var forme=CylinderMesh.new()
 forme.top_radius=.058
 forme.bottom_radius=.064
 forme.height=.15
 cou.mesh=forme
 cou.position=Vector3(0,.01,-.018)
 var peau=ShaderMaterial.new()
 peau.shader=Shader.new()
 peau.shader.code="""shader_type spatial;
 render_mode unshaded;
 varying vec3 ton;
 void vertex(){
 float l=clamp(dot(MODEL_NORMAL_MATRIX*NORMAL,normalize(vec3(.8,.6,.54))),0.,1.);
 ton=vec3(.69,.406,.295)*(.65+.33*l)*(.97-.32*smoothstep(-.02,.05,VERTEX.y));
 }
 void fragment(){ ALBEDO=ton; }"""
 cou.material_override=peau
 arthur.add_child(cou)
 for obj in arthur.find_children("*","MeshInstance3D",true,false):
  if obj==cou:continue
  for i in obj.mesh.get_surface_count():
   var base=obj.mesh.surface_get_material(i)
   var mat=ShaderMaterial.new()
   mat.shader=preload("res://arthur.gdshader")
   mat.set_shader_parameter("chevelure",true)
   mat.set_shader_parameter("couleur",base.albedo_color)
   mat.set_shader_parameter("fibre",preload("res://t1.png"))
   if base.albedo_texture:
    mat.set_shader_parameter("peint",true)
    mat.set_shader_parameter("tete",true)
    mat.set_shader_parameter("toile",base.albedo_texture)
   obj.set_surface_override_material(i,mat)
 if OS.has_feature("web"):fenetre=JavaScriptBridge.get_interface("window")
 else:appliquer({"mode":2,"angle":20,"zoom":0.0,"tilt":7})
func appliquer(d):
 var mode=int(d.mode)
 actif=mode==2
 h.ajuster(0. if actif else d.get("volume",0.))
 h.visage_b(mode==1)
 h.choisir_peau(Color("bc876d") if actif else Color(d.get("skin","bc876d")))
 h.configurer_pilosite(not actif and d.get("hair",true),not actif and d.get("lip",false))
 for m in h.morceaux:
  if m.name.begins_with("Humain") or m.name=="Portrait":m.visible=not actif
  if m.name.begins_with("PeauArthur"):m.visible=actif
  if m.name=="Tunique":m.set_instance_shader_parameter("portrait_b",4. if actif else 0.)
 arthur.visible=actif
 if d.get("seek",0)!=etat.get("seek",0):phase=float(d.get("phase",0.))
 if d.get("clip","repos")!=etat.get("clip","repos"):phase=0.
 etat=d
func _process(dt):
 if fenetre:
  var s=JSON.parse_string(fenetre.atelierEtat)
  if etat.get("rev",-1)!=s.rev:appliquer(s)
  timer+=dt
  if timer>.12:
   fenetre.atelierInfo=JSON.stringify([Engine.get_frames_per_second(),phase])
   timer=0
 if etat.is_empty():return
 var clip=etat.get("clip","repos")
 var duree=h.lecteur.get_animation(clip).length
 if etat.get("play",true):phase=fposmod(phase+dt/duree,1.)
 h.echantillon(clip,phase*duree)
 if actif:
  var tr=h.squelette.get_bone_global_pose(tete)*h.squelette.get_bone_global_rest(tete).affine_inverse()
  arthur.transform=tr*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.86),Vector3(0,1.449,.04))
 h.rotation.y=deg_to_rad(etat.angle)
 var z=float(etat.zoom)
 var dim=lerpf(2.15,.42,z)
 cam.size=dim*maxf(1.,.62*get_viewport().size.y/get_viewport().size.x)
 var cible=Vector3(0,lerpf(.79,1.535,z),0)
 cam.position=cible+Vector3(0,5*sin(deg_to_rad(etat.tilt)),5*cos(deg_to_rad(etat.tilt)))
 cam.look_at(cible)
