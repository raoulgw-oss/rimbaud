extends RefCounted

# Taille apparente ramenée à 720p et 45°. Respecte le zoom et les bords.
static func biais(camera:Camera3D, point:Vector3, minimum:float, debut:=3., fin:=5.) -> float:
 if not camera or camera.projection!=Camera3D.PROJECTION_PERSPECTIVE:return 1.
 var vue=camera.get_camera_transform()
 var profondeur=vue.basis.z.dot(vue.origin-point)
 var hauteur=camera.get_viewport().get_visible_rect().size.y
 var focale=camera.get_camera_projection()[1].y
 var distance=profondeur*720.0/(maxf(1.,hauteur*focale)*tan(PI/8.))
 return lerpf(1.,minimum,smoothstep(debut,fin,distance))
