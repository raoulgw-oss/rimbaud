extends RefCounted
const Personnage=preload("res://art/bibliotheque/personnages/personnage.gd")
const Dromadaire=preload("res://art/bibliotheque/animaux/dromadaire/dromadaire.gd")

static func installer(port:Node3D):
 var pose=Node3D.new()
 pose.name="Expedition"
 port.add_child(pose)
 pose.position=Vector3(-24.2,1.34,-74.1)
 pose.rotation.y=-1.05
 Personnage.rimbaud(pose)
 var r=Personnage.righas(port,true,"Righas")
 r.position=Vector3(-24.37,1.34,-72.01)
 r.rotation.y=-1.62
 var mesh=Dromadaire.modele()
 for i in 2:
  var bete=MeshInstance3D.new()
  bete.mesh=preload("res://art/ports/zeila/repos.res") if i==0 else mesh
  bete.position=[Vector3(-33.44,1.34,-69.17),Vector3(-34.63,1.34,-76.15)][i]
  bete.rotation.y=[-.64,1.44][i]
  bete.material_override=Dromadaire.matiere(float(i))
  port.add_child(bete)
