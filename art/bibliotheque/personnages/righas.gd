extends Node3D
const Detail=preload("res://art/bibliotheque/personnages/detail.gd")
var os:Skeleton3D
var figure:MeshInstance3D
var tete:int
var poitrine:int
var repos:Vector3
var clavicules:Array[int]=[]
var temps:=0.
var compat:=false

func _ready():
 # Retrouver les références aussi sur la copie embarquée.
 os=find_children("*","Skeleton3D",true,false)[0]
 figure=os.find_children("*","MeshInstance3D",true,false)[0]
 tete=os.find_bone("head")
 poitrine=os.find_bone("spine_03")
 clavicules=[os.find_bone("clavicle_l"),os.find_bone("clavicle_r")]
 repos=os.get_bone_rest(poitrine).origin
 compat=RenderingServer.get_current_rendering_method()=="gl_compatibility"
 preload("res://art/bibliotheque/personnages/souple.gd").poser(figure,os)
 _process(0.)

func _process(delta):
 if not is_visible_in_tree():return
 var biais=Detail.biais(get_viewport().get_camera_3d(),global_position+Vector3.UP*1.3,.30 if compat else .63)
 if absf(figure.lod_bias-biais)>.005 or (biais==1. and figure.lod_bias!=1.):figure.lod_bias=biais
 temps=fposmod(temps+delta,TAU*100.)
 var angle=-.09+.055*sin(.65*temps)
 var levee=.0029*sin(1.82*temps)
 os.set_bone_pose_rotation(tete,Quaternion(Vector3.UP,-angle))
 os.set_bone_pose_position(poitrine,repos+Vector3.UP*levee)
 # Les coudes et les mains restent en appui pendant la respiration.
 for id in clavicules:
  os.set_bone_pose_position(id,os.get_bone_rest(id).origin-Vector3.UP*levee)
 figure.set_instance_shader_parameter("pose_assise",Vector2(angle,levee))
