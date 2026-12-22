import bpy,os
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath('jeu/Cowasjee.glb'))
arm=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
print('BONES',len(arm.data.bones))
bpy.context.scene.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('Cowasjee.blend'),compress=True)
