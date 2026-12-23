extends Node3D
const Objet=preload("res://art/bibliotheque/objets/objet.gd")
var registre: ShaderMaterial
var prise_plume:Array[ShaderMaterial]=[]
# Les deux personnages suivent le même paramètre que la silhouette lointaine.
const Personnage = preload("res://art/bibliotheque/personnages/personnage.gd")
const Detail = preload("res://art/bibliotheque/personnages/detail.gd")
var corps: Skeleton3D
var coude: int
var thorax: int
var clavicules: Array[int] = []
var niveaux: Array[MeshInstance3D] = []
var dernier_biais := -1.
const LUMIERE = preload("res://art/ports/aden/assis.gdshader")
var tete: Node3D
var bras: Node3D
var geste: ShaderMaterial
var silhouette: MeshInstance3D
var phase: float
var couches: int
var visage: ShaderMaterial
var ombre: ShaderMaterial
var flexibles: Array[ShaderMaterial] = []
var derniere_pose := Vector2.ZERO
var attention := 0.0
var premier_regard := true
var mimique=Vector3(.18,0.,0.)
var pupille=Vector2.ZERO
var souplesse=Vector2.ZERO
var poignets:Array[ShaderMaterial]=[]
var barbe:Array[ShaderMaterial]=[]

func installer(siege: MeshInstance3D, said: bool, commande: ShaderMaterial):
	silhouette = siege
	couches = siege.layers
	geste = commande
	phase = 2.4 if said else 0.0
	var modele = Personnage.au_comptoir(said)
	add_child(modele)
	corps = modele.find_children("*","Skeleton3D",true,false)[0]
	clavicules = [corps.find_bone("clavicle_l"),corps.find_bone("clavicle_r")]
	coude = corps.find_bone("lowerarm_r")
	thorax = corps.find_bone("spine_03")
	tete = modele.find_child("Tete", true, false)
	bras = modele.find_child("Bras", true, false)
	for partie in modele.find_children("*", "MeshInstance3D", true, false):
		if partie.name=="Ondulations":
			partie.visibility_range_end=5.
			partie.lod_bias=2.2
		if partie.name in ["Costume", "Manche"]:
			partie.lod_bias = 2.4
		if corps:
			niveaux.append(partie)
		partie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if partie.name == "Fibres":
			partie.visibility_range_end = 1.85
			partie.visibility_range_end_margin = 0.1
		var tissus = {}
		for i in partie.mesh.get_surface_count():
			var source = partie.mesh.surface_get_material(i)
			if not tissus.has(source):
				var mat = ShaderMaterial.new()
				mat.shader = LUMIERE
				if partie.name=="Ondulations":mat.set_shader_parameter("boucles",true)
				if source.resource_name=="Acier":mat.set_shader_parameter("acier",true)
				if said:
					mat.set_shader_parameter("said",true)
					mat.set_shader_parameter("turban",partie.name=="TurbanV5")
					mat.set_shader_parameter("peau_main", source.resource_name in ["Tissu995833","Tissub27961"])
					mat.set_shader_parameter("or_fin", source.resource_name in ["Tissuca9345","Tissud19551","Tissuc6954d","Tissue2ad62"])
				mat.set_shader_parameter("fibre", commande.get_shader_parameter("fibre"))
				mat.set_shader_parameter("teinte", source.albedo_color)
				if not said:
					mat.set_shader_parameter("peau_main", source.resource_name in ["Tissube815e","Tissuda9f86"])
					mat.set_shader_parameter("ongle",source.resource_name=="Tissuda9f86")
					mat.set_shader_parameter("or_fin", source.resource_name in ["Tissuca9345","Tissue5b866"])
				if partie.name == "Fibres":
					# Sur les mèches subpixel, éviter les éclats de lumière ponctuels.
					var moyen := Color("675145") if said else Color("794425")
					mat.set_shader_parameter("teinte", source.albedo_color.lerp(moyen, .49))
					mat.set_shader_parameter("meches", true)
					barbe.append(mat)
				if partie.name == "ChevelureV5":
					mat.set_shader_parameter("cheveux", true)
				if partie.name == "Visage":
					visage = mat
					mat.set_shader_parameter("yeux", .29295 if said else .319725)
				if partie.name == "Habit":
					mat.set_shader_parameter("habit", true)
				if partie.name in ["Costume", "Manche"]:
					mat.set_shader_parameter("fibre", commande.get_shader_parameter("fibre"))
					mat.set_shader_parameter("trame", true)
					mat.set_shader_parameter("marchand",said)
					if corps and partie.name == "Costume":
						mat.set_shader_parameter("articule",true)
					else:
						flexibles.append(mat)
					if said and partie.name=="Manche":poignets.append(mat)
					if not said and partie.name=="Manche" and source.resource_name in ["Acier","Tissu49251b","Tissuca9345","Tissube815e","Tissuda9f86"]:
						prise_plume.append(mat)
						mat.set_shader_parameter("porte_plume",true)
					mat.set_shader_parameter("poignet", .118 if partie.name == "Manche" else 0.)
				if source.albedo_texture:
					mat.set_shader_parameter("motif", source.albedo_texture)
					mat.set_shader_parameter("peint", true)
				tissus[source] = mat
			partie.set_surface_override_material(i, tissus[source])
	installer_ombre()
	siege.add_child(self)
	if not said:installer_ecritoire(siege)

func _process(_delta):
	if not silhouette.is_visible_in_tree():
		return
	var camera = get_viewport().get_camera_3d()
	if camera == null:
		return
	var distance2 = camera.global_position.distance_squared_to(global_position)
	# Le marchand garde le même visage et le même habit tant que sa boutique est montrée en entier.
	var proche = distance2 < (529.0 if visible else 484.0)
	if proche != visible or (proche and silhouette.layers != 0):
		visible = proche
		silhouette.layers = 0 if proche else couches
	if not proche:
		premier_regard = true
		return
	var r: Vector4 = geste.get_shader_parameter("replique")
	var t = Time.get_ticks_msec() * 0.001 + phase
	actualiser_pose(camera,r,t,distance2,_delta)

func actualiser_pose(camera:Camera3D,r:Vector4,t:float,distance2:float,_delta:float):
	# Le marchand suit le client du regard, sans se retourner derrière lui.
	var cible := to_local(camera.global_position)
	var direction := clampf(atan2(cible.x, maxf(.2,cible.z)), -.42, .42)
	direction *= smoothstep(.1, .95, cible.z) * (1.0 - smoothstep(4., 7., sqrt(distance2)))
	attention = direction if premier_regard else lerpf(attention, direction, 1.0-exp(-4.2*_delta))
	premier_regard = false
	# Chaque réplique agit sur la mâchoire, les commissures et les sourcils.
	var intention := clampf(r.z * 1.65 + absf(r.x)*1.8, 0., 1.)
	var refus := smoothstep(.0,.032,-r.x)
	var sourire := (0.32 if phase > 0. else .055) + .58*intention - refus*1.22
	var syllabe := intention*(.44 + .34*sin(t*16.2) + .19*sin(t*25.1))
	var cycle := fposmod(t, 4.81 if phase > 0. else 5.29)
	var paupiere := 1. - smoothstep(.016,.117,absf(cycle-2.45))
	var levee := clampf(r.z + 2.4*absf(r.y),0.,1.) - .85*refus
	if phase>0.:
		# La tête accuse réception, les yeux rejoignent le client avant elle.
		var action=geste.get_meta("intention","repos")
		var offre=float(action=="propose")
		var salut=float(action=="salut")
		var accord=float(action=="accord")
		var salut_fin=float(action=="adieu")
		var intensite=clampf(r.z*1.35+absf(r.x)*2.1,0.,1.)
		var joie=.18+.042*sin(t*1.62)+intensite*(.56*salut+.20*offre+.66*accord+.37*salut_fin)-.79*refus
		var arcade=intensite*(.75*salut+.42*offre-.37*accord+.24*salut_fin)-.61*refus
		var voix=intensite*smoothstep(-.46,1.,sin(t*16.1)+.52*sin(t*27.3))*(.36+.44*offre+.17*salut)
		mimique=mimique.lerp(Vector3(joie,voix,arcade),1.-exp(-_delta*12.))
		var battement=fposmod(t,9.73)
		var ecart=minf(absf(battement-3.18),absf(battement-7.43))
		paupiere=1.-smoothstep(.012,.103,ecart)
		var coup_oeil=smoothstep(.02,.25,r.z)*(1.-smoothstep(.27,.49,r.z))*offre
		var yeux=Vector2(clampf(direction-attention+.52*r.y,-.32,.32),clampf((cible.y-1.6)*.18+.34*r.x,-.12,.13))
		yeux+=Vector2(-.18,-.34)*coup_oeil
		pupille=pupille.lerp(yeux,1.-exp(-_delta*21.))
		visage.set_shader_parameter("pupille",pupille*.009)
		var traits=Vector4(mimique.x,mimique.y,mimique.z,paupiere)
		visage.set_shader_parameter("expression",traits)
		for fil in barbe:fil.set_shader_parameter("expression",traits)
		var prise=Vector2(offre*2.35+salut*.49+salut_fin*.45+accord*.22+.26*refus,.57*offre+.13*salut+.17*salut_fin+.81*refus)
		var precedente=souplesse
		souplesse=souplesse.lerp(prise*intensite*smoothstep(.0,.11,r.z),1.-exp(-_delta*10.))
		if r==Vector4.ZERO and souplesse.length_squared()<.000001:souplesse=Vector2.ZERO
		if precedente!=souplesse:
			for mat in poignets:mat.set_shader_parameter("paume",souplesse)
	else:
		# Bardey jette un coup d’œil au registre avant de montrer une ligne.
		var action = geste.get_meta("intention","repos")
		var offre = float(action=="propose")
		var salut = float(action=="salut")
		var accord = float(action=="accord")
		var depart = float(action=="adieu")
		var force = clampf(r.z*2.15+absf(r.x)*3.25,0.,1.)
		var lecture = offre*smoothstep(.02,.14,r.z)*(1.-smoothstep(.17,.24,r.z))
		var sourire_b = .16+.041*sin(t*1.35)+force*(.48*salut+.15*offre+.68*accord+.29*depart)-.51*refus
		var sourcils = force*(.58*salut+.59*offre+.37*accord+.22*depart)-.51*refus+.085*sin(t*1.75)
		var parole = force*(.24+.49*offre+.21*salut)*smoothstep(-.4,.95,sin(t*16.8)+.53*sin(t*25.))
		mimique.x=lerpf(mimique.x,sourire_b,1.-exp(-_delta*7.7))
		mimique.y=lerpf(mimique.y,parole,1.-exp(-_delta*19.))
		mimique.z=lerpf(mimique.z,sourcils,1.-exp(-_delta*14.))
		var cycle_b=fposmod(t,11.31)
		# Une courte annotation durant la lecture, puis la plume se repose.
		var u=fposmod(t,8.0)
		var x=8.0*(smoothstep(.2,.82,u)-smoothstep(.82,3.8,u))
		var hauteur=3.0*sin(PI*clampf((u-.2)/.62,0.,1.))
		var deplacement=Vector3(x,hauteur,1.45*sin(x*1.52)+.62*sin(x*2.9))*(1.-smoothstep(.0,.08,absf(r.z)))
		for mat in prise_plume:mat.set_shader_parameter("trait_plume",deplacement*.001)
		if registre:registre.set_shader_parameter("avance",deplacement.x)
		var ecart=minf(absf(cycle_b-2.67),absf(cycle_b-7.03))
		paupiere=1.-smoothstep(.012,.098,ecart)
		var cible_oeil = Vector2(clampf(direction-attention+.5*r.y,-.32,.32),clampf((cible.y-1.6)*.105+.25*r.x,-.14,.16))
		cible_oeil+=lecture*Vector2(-.19,-.37)
		cible_oeil.x+=.052*tanh(5.*sin(t*1.7))+.024*sin(t*2.7)
		cible_oeil.y+=.023*sin(t*1.43)
		pupille=pupille.lerp(cible_oeil,1.-exp(-_delta*19.))
		visage.set_shader_parameter("pupille",pupille*.009)
		var traits=Vector4(mimique.x,mimique.y,mimique.z,paupiere)
		visage.set_shader_parameter("expression",traits)
		for fil in barbe:fil.set_shader_parameter("expression",traits)
	var ecoute := .038 if phase > 0. else -.031
	tete.rotation = Vector3(r.x + 0.042, attention - .74*r.y + .012*sin(t*1.38), ecoute+.012*sin(t*.71)-.085*r.x)
	if phase>0.:
		var souffle=sin(t*1.41)
		var vertical=clampf(atan2(cible.y-1.6,maxf(.54,cible.z)),-.24,.26)
		tete.rotation.x-=.056+.44*vertical-.012*souffle
		tete.rotation.z+=.016*sin(.89*t)+.028*mimique.z-.049*refus
		tete.rotation.y+=.24*r.y
		tete.rotation.x-=.21*r.x+.023*mimique.x
		tete.position.y=1.495+.0018*souffle
		tete.position.z=.105+.006*intention+.002*sin(t*1.41-.37)
	else:
		var elevation=clampf(atan2(cible.y-1.64,maxf(.53,cible.z)),-.25,.25)
		tete.rotation.x-=.016+.30*elevation+.37*r.x+.009*sin(t*1.5)
		tete.rotation.z+=.017*sin(t*.71)+.025*mimique.z+.035*refus
		tete.rotation.y+=.21*r.y
		tete.position.z=.112+.012*intention+.002*sin(t*1.5)
		tete.position.y=1.495+.0016*sin(t*1.5-.39)
	bras.rotation = Vector3(-r.z, -r.w, 0.0)
	if corps:
		# Le même coude anime la manche et le groupe main-poignet, y compris la plume V13.
		corps.set_bone_pose_rotation(coude,bras.quaternion)
		var respiration := .0018*sin(t*1.41) if phase>0. else .0016*sin(t*1.5-.39)
		corps.set_bone_pose_position(thorax,corps.get_bone_rest(thorax).origin+Vector3.UP*respiration)
		for os in clavicules:
			corps.set_bone_pose_position(os,corps.get_bone_rest(os).origin-Vector3.UP*respiration)
		actualiser_detail(camera)
	var angles := Vector2(r.z,r.w)
	if angles != derniere_pose:
		derniere_pose = angles
		ombre.set_shader_parameter("geste",angles)
		if registre:registre.set_shader_parameter("leve",angles.x)
		for mat in flexibles:
			mat.set_shader_parameter("geste",angles)

# Le plateau des deux comptoirs est à 1,084 m. L'ombre reste sur le bois.
func installer_ombre():
	var plaque := Objet.forme()
	var surface := PlaneMesh.new()
	surface.size = Vector2(.76,.284)
	plaque.mesh = surface
	plaque.position = Vector3(0,1.087,.462)
	plaque.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ombre = ShaderMaterial.new()
	ombre.shader = preload("res://art/ports/aden/appui.gdshader")
	ombre.set_shader_parameter("said",phase>0.)
	plaque.material_override = ombre
	add_child(plaque)
	if phase<=0.:
		var trace := Objet.forme()
		var page := PlaneMesh.new()
		page.size=Vector2(.7596,.3712)
		trace.mesh=page
		trace.position=Vector3(0,1.10372,.7974)
		trace.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var encre=ShaderMaterial.new()
		encre.shader=preload("res://art/ports/aden/encre.gdshader")
		encre.set_shader_parameter("feuille",preload("res://art/ports/aden/registre_bardey.png"))
		trace.material_override=encre
		add_child(trace)
		trace.set_meta("registre",true)
		registre=encre

func installer_ecritoire(siege:MeshInstance3D):
	var pot=Objet.scene(preload("res://art/ports/aden/encrier.glb"))
	pot.position=Vector3(.3185,1.10372,.809)
	var email=ShaderMaterial.new()
	email.shader=preload("res://art/ports/aden/encrier.gdshader")
	email.set_shader_parameter("fibre",preload("res://art/ports/aden/t1.png"))
	for piece in pot.find_children("*","MeshInstance3D",true,false):
		piece.material_override=email
		piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.visibility_range_end=20.
	siege.add_child(pot)

func actualiser_detail(camera:Camera3D):
	# Le buste occupe un tiers de la hauteur depuis la place du client.
	var biais := Detail.biais(camera,tete.global_position,.22,1.55,2.86)
	if absf(biais-dernier_biais)>.005 or (biais==1. and dernier_biais!=1.):
		dernier_biais=biais
		for partie in niveaux:
			var base := 2.4 if partie.name in ["Manche","Costume"] else (2.2 if partie.name=="Ondulations" else 1.)
			if phase>0. and partie.name=="Costume":
				base=1.75
			partie.lod_bias=base*biais
