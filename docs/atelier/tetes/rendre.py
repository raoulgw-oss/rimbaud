"""Rendu Cycles d'une tête : V,F, couleurs par point, caméra. Une seule scène, réutilisée."""
from chemins import *
import bpy, numpy as np, math
from mathutils import Matrix
S=bpy.context.scene
def init(taille=(700,760),ech=12,fond=(.35,.34,.32),clarte=1.0):
    bpy.ops.wm.read_factory_settings(use_empty=True); S=bpy.context.scene
    S.render.engine='CYCLES'; S.cycles.device='CPU'; S.cycles.samples=ech; S.cycles.use_denoising=True; S.render.resolution_x,S.render.resolution_y=taille; S.view_settings.view_transform='Standard'
    S.render.use_persistent_data=True; S.cycles.max_bounces=3
    w=bpy.data.worlds.new('w'); S.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(*fond,1); w.node_tree.nodes['Background'].inputs[1].default_value=clarte
    return S
def lampe(nom,pos,cible,energie,taille,couleur=(1,1,1)):
    l=bpy.data.lights.new(nom,'AREA'); l.energy=energie; l.size=taille; l.color=couleur; o=bpy.data.objects.new(nom,l); bpy.context.scene.collection.objects.link(o)
    d=np.array(cible,float)-np.array(pos,float); from mathutils import Vector; o.rotation_mode='QUATERNION'; o.rotation_quaternion=Vector(d).to_track_quat('-Z','Y'); o.location=pos; return o
def matiere(nom='peau',rugosite=.55,sss=.0,couleur=None,spec=.35):
    m=bpy.data.materials.new(nom); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs['Roughness'].default_value=rugosite; b.inputs['Specular IOR Level'].default_value=spec
    if couleur is None:
        a=m.node_tree.nodes.new('ShaderNodeVertexColor'); a.layer_name='c'; m.node_tree.links.new(a.outputs[0],b.inputs['Base Color'])
    else: b.inputs['Base Color'].default_value=(*couleur,1)
    if sss: b.inputs['Subsurface Weight'].default_value=sss; b.inputs['Subsurface Radius'].default_value=(.012,.006,.004); b.inputs['Subsurface Scale'].default_value=1.
    return m
def maille(nom,V,F,C=None,mat=None,niveau=0):
    o=bpy.data.objects.get(nom)
    if o: bpy.data.objects.remove(o)
    me=bpy.data.meshes.new(nom); me.from_pydata(np.asarray(V).tolist(),[],np.asarray(F).tolist()); me.update()
    if C is not None:
        a=me.color_attributes.new('c','FLOAT_COLOR','POINT'); a.data.foreach_set('color',np.c_[np.asarray(C)**2.2,np.ones(len(V))].astype('f4').ravel())
    me.polygons.foreach_set('use_smooth',np.ones(len(me.polygons),bool)); o=bpy.data.objects.new(nom,me); bpy.context.scene.collection.objects.link(o)
    if mat: me.materials.append(mat)
    if niveau: m=o.modifiers.new('s','SUBSURF'); m.levels=m.render_levels=niveau
    return o
def camera(R,t,f,cx,cy,W,H):
    """x_cam = R X + t (x droite, y bas, z avant) ; f en pixels."""
    S=bpy.context.scene; o=bpy.data.objects.get('cam')
    if not o: c=bpy.data.cameras.new('cam'); o=bpy.data.objects.new('cam',c); S.collection.objects.link(o); S.camera=o
    c=o.data; c.sensor_fit='HORIZONTAL'; c.sensor_width=36; c.lens=f*36/W; c.shift_x=(W/2-cx)/W; c.shift_y=(cy-H/2)/W; c.clip_start=.01
    G=np.diag([1,-1,-1.])@R; M=np.eye(4); M[:3,:3]=G.T; M[:3,3]=-R.T@t; o.matrix_world=Matrix(M.tolist()); S.render.resolution_x,S.render.resolution_y=W,H
def image(f):
    bpy.context.scene.render.filepath=f; bpy.context.scene.render.image_settings.file_format='PNG' if f.endswith('png') else 'JPEG'; bpy.ops.render.render(write_still=True)
