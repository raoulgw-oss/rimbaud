import bpy,math
from mathutils import Matrix,Vector
bpy.ops.wm.open_mainfile(filepath="/tmp/mh/sortie/humain_base.blend")
rig=bpy.data.objects["Humain"];corps=bpy.data.objects["Corps"]
bpy.context.view_layer.objects.active=rig
for pb in rig.pose.bones:pb.rotation_mode="QUATERNION"
ORDRE=[b.name for b in rig.data.bones]  # parents d'abord
def rot(axe,deg):
    return Matrix.Rotation(math.radians(deg),4,axe)
def poser(rots,bas=0.):
    for pb in rig.pose.bones:
        pb.rotation_quaternion=(1,0,0,0);pb.location=(0,0,0)
    bpy.context.view_layer.update()
    for n in ORDRE:
        if n not in rots:continue
        pb=rig.pose.bones[n];h=pb.head.copy()
        R=Matrix.Identity(4)
        for axe,deg in rots[n]:R=rot(axe,deg)@R
        pb.matrix=Matrix.Translation(h)@R@Matrix.Translation(-h)@pb.matrix
        bpy.context.view_layer.update()
    if bas:
        pb=rig.pose.bones["pelvis"];pb.matrix=Matrix.Translation((0,0,bas))@pb.matrix;bpy.context.view_layer.update()
def cle(f):
    for n in ORDRE:
        pb=rig.pose.bones[n]
        pb.keyframe_insert("rotation_quaternion",frame=f)
        if n=="pelvis":pb.keyframe_insert("location",frame=f)
BRAS=lambda g,d:{"upperarm_l":[("Y",38),("X",g)],"upperarm_r":[("Y",-38),("X",d)],
 "lowerarm_l":[("X",-6-max(0,-g)*.5)],"lowerarm_r":[("X",-6-max(0,-d)*.5)],
 "hand_l":[("Y",-6)],"hand_r":[("Y",6)]}
def action(nom,n,fn,fps=30):
    a=bpy.data.actions.new(nom);rig.animation_data_create();rig.animation_data.action=a
    for f in range(n+1):
        rots,bas=fn(f/n);poser(rots,bas);cle(f+1)
    a.use_fake_user=True
    tr=rig.animation_data.nla_tracks.new();tr.name=nom;tr.strips.new(nom,1,a);rig.animation_data.action=None
    return a
def repos(u):
    s=math.sin(2*math.pi*u)
    r=BRAS(2+1.5*s,2-1.5*s);r["spine_02"]=[("X",-1.5*s)];r["neck_01"]=[("X",1.0*s)]
    r["pelvis"]=[("Y",1.2*math.sin(2*math.pi*u))]
    return r,0.004*s
def marche(u):
    p=2*math.pi*u;s=math.sin(p);c=math.cos(p)
    cuisse=21*s
    def genou(ph):return 4+38*max(0,math.sin(ph-1.1))**1.3
    def pied(ph):return -10*math.sin(ph+0.4)
    r=BRAS(-13*s,13*s)
    r.update({"thigh_l":[("X",-cuisse)],"thigh_r":[("X",cuisse)],
      "calf_l":[("X",genou(p+math.pi))],"calf_r":[("X",genou(p))],
      "foot_l":[("X",pied(p+math.pi))],"foot_r":[("X",pied(p))],
      "pelvis":[("Z",-5*s)],"spine_02":[("Z",7*s),("X",-3)],"head":[("Z",-3*s)]})
    return r,-0.025+0.02*abs(c)
action("repos",90,repos)
action("marche",34,marche)
# pose de repos (sans animation) remise à zéro
for pb in rig.pose.bones:pb.rotation_quaternion=(1,0,0,0);pb.location=(0,0,0)
bpy.context.scene.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath="/tmp/mh/sortie/humain.blend")
bpy.ops.object.select_all(action="DESELECT");rig.select_set(True);corps.select_set(True)
bpy.ops.export_scene.gltf(filepath="/tmp/mh/sortie/humain.glb",export_format="GLB",use_selection=True,
  export_animations=True,export_animation_mode="NLA_TRACKS",export_morph=True,export_morph_normal=False,
  export_skins=True,export_yup=True,export_apply=False)
print("EXPORT OK")
