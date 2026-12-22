import bpy,importlib,math,sys
bpy.ops.preferences.addon_enable(module="bl_ext.user_default.mpfb")
P="bl_ext.user_default.mpfb."
HS=importlib.import_module(P+"services.humanservice").HumanService
TS=importlib.import_module(P+"services.targetservice").TargetService
ES=importlib.import_module(P+"services.exportservice").ExportService
OS_=importlib.import_module(P+"services.objectservice").ObjectService
HOP=importlib.import_module(P+"entities.objectproperties").HumanObjectProperties

def humain(macros,avec_rig=False):
    h=HS.create_human()
    for k,v in macros.items():HOP.set_value(k,v,entity_reference=h)
    TS.reapply_macro_details(h)
    rig=HS.add_builtin_rig(h,"game_engine") if avec_rig else None
    racine=ES.create_character_copy(h,name_suffix="_x")
    m=OS_.find_object_of_type_amongst_nearest_relatives(racine,"Basemesh")
    ES.bake_modifiers_remove_helpers(m,bake_masks=True,bake_subdiv=False,remove_helpers=True,also_proxy=False)
    bpy.context.view_layer.objects.active=m
    for o in bpy.context.selected_objects:o.select_set(False)
    m.select_set(True)
    if m.data.shape_keys:bpy.ops.object.shape_key_remove(all=True,apply_mix=True)
    return h,rig,racine,m

NEUTRE={"gender":.5,"age":.5,"muscle":.5,"weight":.5,"height":.5,"proportions":.5}
h0,rig0,racine0,m0=humain(NEUTRE,True)
print("BASE",m0.name,len(m0.data.vertices),racine0.name,racine0.type)
VARIANTES={"homme":{"gender":1.},"femme":{"gender":0.},"corpulent":{"weight":1.},"mince":{"weight":0.},"muscle":{"muscle":1.},"age":{"age":1.},"grand":{"height":1.},"petit":{"height":0.}}
m0.shape_key_add(name="Basis")
autres=[]
for nom,mac in VARIANTES.items():
    d=dict(NEUTRE);d.update(mac)
    h,_,r,m=humain(d)
    assert len(m.data.vertices)==len(m0.data.vertices),(nom,len(m.data.vertices))
    k=m0.shape_key_add(name=nom,from_mix=False)
    for i,v in enumerate(m.data.vertices):k.data[i].co=v.co
    autres+= [h,r,m]
    print("VAR",nom)
garder={racine0.name,m0.name}
for nom in [o.name for o in bpy.data.objects]:
    if nom not in garder:bpy.data.objects.remove(bpy.data.objects[nom],do_unlink=True)
racine0.name="Humain";m0.name="Corps"
racine0.data.name="Squelette"
# lisse + matière peau neutre
for p in m0.data.polygons:p.use_smooth=True
for i in range(len(m0.material_slots)):
    bpy.context.view_layer.objects.active=m0
m0.data.materials.clear()
mat=bpy.data.materials.new("Peau");mat.use_nodes=True
b=mat.node_tree.nodes["Principled BSDF"];b.inputs["Base Color"].default_value=(.62,.45,.36,1);b.inputs["Roughness"].default_value=.6
m0.data.materials.append(mat)
print("OBJETS",[(o.name,o.type,o.parent.name if o.parent else None) for o in bpy.data.objects])
bpy.ops.wm.save_as_mainfile(filepath="/tmp/mh/sortie/humain_base.blend")
