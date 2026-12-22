import bpy,importlib,json
bpy.ops.preferences.addon_enable(module="bl_ext.user_default.mpfb")
P="bl_ext.user_default.mpfb."
HS=importlib.import_module(P+"services.humanservice").HumanService
TS=importlib.import_module(P+"services.targetservice").TargetService
HOP=importlib.import_module(P+"entities.objectproperties").HumanObjectProperties
NEUTRE={"gender":.5,"age":.5,"muscle":.5,"weight":.5,"height":.5,"proportions":.5}
V={"neutre":{},"homme":{"gender":1.},"femme":{"gender":0.},"corpulent":{"weight":1.},"mince":{"weight":0.},"muscle":{"muscle":1.},"age":{"age":1.},"grand":{"height":1.},"petit":{"height":0.}}
out={}
for nom,mac in V.items():
    d=dict(NEUTRE);d.update(mac)
    h=HS.create_human()
    for k,v in d.items():HOP.set_value(k,v,entity_reference=h)
    TS.reapply_macro_details(h)
    rig=HS.add_builtin_rig(h,"game_engine")
    out[nom]={b.name:list(b.head_local) for b in rig.data.bones}
n=out["neutre"]
res={}
for nom in V:
    if nom=="neutre":continue
    res[nom]={b:[out[nom][b][i]-n[b][i] for i in range(3)] for b in n}
    mx=max(sum(x*x for x in v)**.5 for v in res[nom].values())
    print("DELTA",nom,round(mx,3))
json.dump(res,open("/tmp/mh/sortie/os_formes.json","w"))
