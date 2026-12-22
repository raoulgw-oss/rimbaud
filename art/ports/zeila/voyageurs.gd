extends RefCounted

static func installer(port:Node3D):
 var pose=Node3D.new()
 pose.name="Expedition"
 port.add_child(pose)
 pose.position=Vector3(-24.2,1.34,-74.1)
 pose.rotation.y=-1.05
 preload("res://art/ports/aden/atelier.gd").new().installer(pose,preload("res://art/ports/aden/arthur_aden.glb"),"quai")
 var r=preload("res://art/ports/aden/righas.glb").instantiate()
 r.name="Righas"
 port.add_child(r)
 r.position=Vector3(-24.37,1.34,-72.01)
 r.rotation.y=-1.62
 for figure in r.find_children("*","MeshInstance3D",true,false):
  for k in figure.mesh.get_surface_count():
   var mat=ShaderMaterial.new()
   mat.shader=preload("res://art/ports/aden/righas.gdshader")
   var pigment=figure.mesh.surface_get_material(k).resource_name
   mat.set_shader_parameter("peau",pigment=="b87854")
   mat.set_shader_parameter("cheveux",pigment=="35231e")
   mat.set_shader_parameter("metal",pigment=="bd8545")
   mat.set_shader_parameter("fibre",preload("res://art/ports/aden/t1.png"))
   figure.set_surface_override_material(k,mat)
 var modele=preload("res://art/ports/aden/dromadaire.glb").instantiate()
 var mesh=modele.find_children("*","MeshInstance3D",true,false)[0].mesh
 modele.free()
 for i in 2:
  var bete=MeshInstance3D.new()
  bete.mesh=preload("res://art/ports/zeila/repos.res") if i==0 else mesh
  bete.position=[Vector3(-33.44,1.34,-69.17),Vector3(-34.63,1.34,-76.15)][i]
  bete.rotation.y=[-.64,1.44][i]
  var m=ShaderMaterial.new()
  m.shader=preload("res://art/ports/aden/dromadaire.gdshader")
  m.set_shader_parameter("nuance",float(i))
  m.set_shader_parameter("trame_lin",preload("res://art/ports/aden/t1.png"))
  bete.material_override=m
  port.add_child(bete)
