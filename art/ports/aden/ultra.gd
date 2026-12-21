extends RefCounted
# Paramètres locaux à Aden. Le lanceur du jeu choisit le moteur.
static func installer(env:Environment, soleil:DirectionalLight3D, salles:Array):
 env.ssao_enabled=true
 env.ssao_radius=.47
 env.ssao_intensity=2.1
 env.ssao_power=1.38
 env.ssao_detail=.68
 env.ssao_light_affect=.26
 env.ssil_enabled=true
 env.ssil_radius=2.3
 env.ssil_intensity=.85
 env.ssil_sharpness=.9
 env.ssr_enabled=true
 env.ssr_max_steps=64
 env.ssr_fade_in=.14
 env.ambient_light_color=Color("f1e4dc")
 env.ambient_light_energy=.55
 env.fog_density=.00044
 env.volumetric_fog_enabled=true
 env.volumetric_fog_length=125.
 env.volumetric_fog_density=.00145
 env.volumetric_fog_albedo=Color("ffdfbe")
 env.volumetric_fog_sky_affect=.075
 env.volumetric_fog_anisotropy=.53
 env.volumetric_fog_temporal_reprojection_enabled=false
 env.glow_enabled=true
 env.glow_intensity=.34
 env.glow_strength=.8
 env.glow_hdr_threshold=1.12
 soleil.shadow_enabled=true
 soleil.light_angular_distance=1.15
 soleil.directional_shadow_max_distance=58.
 soleil.directional_shadow_blend_splits=true
 soleil.shadow_normal_bias=.55
 soleil.shadow_bias=.027
 soleil.light_cull_mask=1
 soleil.light_energy=2.4
 for i in 2:
  var salle=salles[i]
  var couche=2<<i
  for mesh in salle.find_children("*","MeshInstance3D",true,false):
   if mesh.layers==0:continue
   mesh.layers=couche
   if mesh.name!="Fibres" and mesh.material_override==null:
    mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
  for l in salle.get_children():
   if l is OmniLight3D:
    l.light_cull_mask=couche
    l.light_energy=.78
    l.light_volumetric_fog_energy=0.
  var x=-5.+10.*i
  # Entrée de lumière latérale, puis deux petits foyers chez Bardey.
  var cle=SpotLight3D.new()
  salle.add_child(cle)
  cle.position=Vector3(x-2.1,2.95,-3.04)
  cle.look_at(Vector3(x+.42,1.05,-5.45),Vector3.UP)
  cle.light_cull_mask=couche
  cle.light_color=Color("ffe1bb")
  cle.light_energy=3.45
  cle.spot_range=8.
  cle.spot_angle=53.
  cle.spot_angle_attenuation=.66
  cle.shadow_enabled=true
  cle.shadow_bias=.022
  cle.shadow_normal_bias=.46
  cle.light_size=.19
  cle.light_volumetric_fog_energy=.12
  if i==1:
   for cote in [-1,1]:
    var lampe=OmniLight3D.new()
    salle.add_child(lampe)
    lampe.position=Vector3(5.+cote*1.54,1.37,-4.58)
    lampe.light_cull_mask=couche
    lampe.omni_range=1.98
    lampe.light_color=Color("ffb55c")
    lampe.light_energy=.39
    lampe.light_volumetric_fog_energy=.06
