import bpy,shutil,os
d=bpy.utils.user_resource('EXTENSIONS',path="user_default",create=True)
cible=os.path.join(d,"mpfb")
if not os.path.exists(cible):shutil.copytree('/tmp/mh/mpfb2/src/mpfb',cible)
print("EXT",cible)
