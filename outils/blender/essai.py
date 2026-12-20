## Essai de Blender sans écran : crée une scène, l enregistre en .blend, la rouvre et la rend (Cycles, processeur).
import os; os.makedirs("/tmp/blender-essai", exist_ok=True)
import bpy, time, sys
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
bpy.ops.mesh.primitive_uv_sphere_add(radius=1, location=(0,0,1))
bpy.ops.mesh.primitive_plane_add(size=10)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam)
cam.location=(0,-6,3); cam.rotation_euler=(1.2,0,0); sc.camera=cam
sun = bpy.data.objects.new("soleil", bpy.data.lights.new("soleil","SUN")); sc.collection.objects.link(sun)
sun.rotation_euler=(0.9,0.3,0.5); sun.data.color=(1,0.7,0.45); sun.data.energy=4
bpy.ops.wm.save_as_mainfile(filepath="/tmp/blender-essai/essai.blend")
bpy.ops.wm.open_mainfile(filepath="/tmp/blender-essai/essai.blend")
sc = bpy.context.scene
sc.render.engine="CYCLES"; sc.cycles.device="CPU"; sc.cycles.samples=32
sc.render.resolution_x=240; sc.render.resolution_y=300; sc.render.film_transparent=True
sc.render.filepath="/tmp/blender-essai/rendu.png"
t=time.time(); bpy.ops.render.render(write_still=True)
print("Blender", bpy.app.version_string, "rendu en %.1f s" % (time.time()-t))
