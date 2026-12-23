extends Node3D
const Navire=preload("res://art/bibliotheque/objets/navire.gd")
const Objet=preload("res://art/bibliotheque/objets/objet.gd")
const Personnage=preload("res://art/bibliotheque/personnages/personnage.gd")
const GRAIN="res://art/ports/zeila/grain.res"
# Valeurs du paramètre type dans matiere.gdshader. Partage limité à cette escale.
enum Finition { SABLE=0, RECIFS=1, BATI=2, BARQUE=3, BALLOTS=4, MOUILLAGE=5, ACCESSOIRES=6 }
var _surfaces:Dictionary[int,ShaderMaterial]={}
const DECOR=preload("res://art/ports/zeila/matiere.gdshader")
var position_sol=Vector2.ZERO
var angle=0.
var inclinaison=0.
var attente_rade=false
@onready var cam:Camera3D=$Camera3D

func materiau(source:Shader)->ShaderMaterial:
 return Objet.matiere(source,{"grain":load(GRAIN)})

func piece(parent:Node3D,modele:Mesh,genre:Finition,nom:String):
 if not _surfaces.has(genre):
  _surfaces[genre]=Objet.matiere(DECOR,{"grain":load(GRAIN),"type":genre})
 var surface=_surfaces[genre]
 var obj=Objet.forme(modele,surface,nom)
 parent.add_child(obj)
 # Un modèle long est coupé en secteurs (docs/atelier/memoire/secteurs.gd) : seuls ceux qu'on regarde
 # sont dessinés, et leur ombre calculée.
 for secteur in modele.get_meta("suite",[]):obj.add_child(Objet.forme(secteur,surface))
 if genre==Finition.BARQUE:
  Navire.reflet(parent,obj,materiau(preload("res://art/ports/zeila/reflet.gdshader")),26.)

func _ready():
 var monde=WorldEnvironment.new()
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.sky_material=materiau(preload("res://art/ports/zeila/ciel.gdshader"))
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color(.77,.85,1.)
 env.ambient_light_energy=.565
 monde.environment=env
 add_child(monde)
 var soleil=DirectionalLight3D.new()
 soleil.light_energy=.905
 soleil.light_color=Color(1.,.934,.817)
 soleil.shadow_enabled=true
 # Une seule carte pour le quartier, avec extinction progressive en limite.
 soleil.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
 soleil.directional_shadow_max_distance=29.
 add_child(soleil)
 soleil.look_at(Vector3(.74,-1.,-.46))
 piece(self,load("res://art/ports/zeila/sable.res"),Finition.SABLE,"Plage")
 piece(self,load("res://art/ports/zeila/recifs.res"),Finition.RECIFS,"Recifs")
 piece(self,load("res://art/ports/zeila/remparts.res"),Finition.BATI,"FrontDeMer")
 piece(self,load("res://art/ports/zeila/debarquement.res"),Finition.BALLOTS,"Ballots")
 piece(self,load("res://art/ports/zeila/mouillage.res"),Finition.MOUILLAGE,"Mouillage")
 $Mouillage.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 piece($Barque,load("res://art/ports/zeila/coque.res"),Finition.BARQUE,"Coque")
 piece($Barque,load("res://art/ports/zeila/rames.res"),Finition.BARQUE,"Rames")
 piece(self,load("res://art/ports/zeila/maisons.res"),Finition.BATI,"Maisons")
 piece(self,load("res://art/ports/zeila/etal.res"),Finition.ACCESSOIRES,"Etal")
 piece(self,load("res://art/ports/zeila/rue.res"),Finition.BATI,"Rue")
 piece(self,load("res://art/ports/zeila/cour.res"),Finition.BATI,"Cour")
 piece(self,load("res://art/ports/zeila/boiseries.res"),Finition.ACCESSOIRES,"Boiseries")
 piece(self,load("res://art/ports/zeila/enclos.res"),Finition.BATI,"Enclos")
 piece(self,load("res://art/ports/zeila/caravane.res"),Finition.ACCESSOIRES,"Caravane")
 piece(self,load("res://art/ports/zeila/plateau.res"),Finition.BATI,"Plateau")
 piece(self,load("res://art/ports/zeila/objets.res"),Finition.ACCESSOIRES,"Objets")
 piece(self,load("res://art/ports/zeila/laisse.res"),Finition.ACCESSOIRES,"Laisse")
 var plan=PlaneMesh.new()
 plan.size=Vector2(3500,3500)
 var eau=Objet.forme(plan,materiau(preload("res://art/ports/zeila/mer.gdshader")),"Mer")
 eau.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(eau)
 preload("res://art/ports/zeila/voyageurs.gd").installer(self)
 demarche.installer($Expedition.get_child(0))
 ombre_rimbaud()
 preload("res://art/ports/zeila/habitants.gd").installer(self)
 configurer()

signal repere_atteint(nom:String)
signal accoste
signal parti
signal sortie_demandee
const MARCHE=preload("res://art/ports/zeila/marche.gd")
# Pièces couvertes, vues du ciel : l'échoppe d'Abdi, la maison du gouverneur.
const PIECES:Array[Rect2]=[Rect2(4.3,-37.5,6.6,7.),Rect2(-6.2,-78.2,12.4,10.4)]

## À appeler quand on a quitté Zeila : rien ne doit rester dans la carte graphique.
static func vider():
 Personnage.vider()

const VISIBLES={"rimbaud":"Expedition","righas":"Righas","pacha":"Gouverneur","agent_bardey":"Agent","abban":"Abban","tolosa":"Tolosa","houmed":"Houmed","abdi":"Abdi"}
var cible=Vector2.INF
var arrive=true
var en_depart=false
var bloque=false
var temps=0.
var zones={}
var actives={}
var obstacles=[]
var original=1.
var qualite="auto":
 set(val):
  qualite=val
  if is_inside_tree():regler()

func regler():
 var carte=RenderingServer.get_video_adapter_name().to_lower()
 var faible=qualite=="leger" or (qualite=="auto" and ("llvmpipe" in carte or "nva8" in carte or "nouveau" in carte))
 get_viewport().scaling_3d_scale=.33334 if faible else 1.

func _exit_tree():
 for son in sons:
  son.stop()
  son.stream=null
 sons.clear()
 get_viewport().scaling_3d_scale=original

func configurer():
 installer_voyage()
 original=get_viewport().scaling_3d_scale
 regler()
 for rep in $Reperes.get_children():
  var cle=String(rep.name)
  if not (cle.begins_with("pnj_") or cle.begins_with("porte_") or cle in ["comptoir_abdi","embarquer","marchandise_abdi"]):continue
  var zone=Area3D.new()
  zone.name="zone_"+cle
  zone.collision_layer=0
  zone.collision_mask=0
  zone.position=rep.position
  add_child(zone)
  var forme=CollisionShape3D.new()
  forme.shape=SphereShape3D.new()
  forme.shape.radius=1.5 if cle.begins_with("pnj_") else .82
  forme.position.y=.83
  zone.add_child(forme)
  zones[cle]=forme.shape.radius
 for nom in VISIBLES.values()+["Indigo","Jarreiere","Enfant","Chevre","Garde","Chamelier"]:
  if has_node(nom):obstacles.append(get_node(nom))
 aller_a("arrivee_bateau")

func montrer_pnj(nom:String,oui:bool):
 var cle=nom.trim_prefix("pnj_")
 if VISIBLES.has(cle) and has_node(VISIBLES[cle]):
  get_node(VISIBLES[cle]).visible=oui
  actives.erase("pnj_"+cle)

# Rimbaud quitte la plage à pied par la porte de l'ouest et la rue des caravanes,
# jusqu'à la cour où l'expédition se prépare.
const CHEMIN_VILLE=[Vector2(.2,-7.4),Vector2(-7,-9.9),Vector2(-16,-9.9),Vector2(-25.4,-10.7),
 Vector2(-28.3,-15.6),Vector2(-28.5,-24),Vector2(-28.5,-44),Vector2(-28.5,-62),Vector2(-28.4,-68),Vector2(-27.1,-72.2)]
const COUR=Vector2(-24.2,-74.1)
const CAP_COUR=-1.05
## Rimbaud est arrivé à la place d'où part la caravane.
signal arrive_en_ville(nom:String)
var demarche=preload("res://art/ports/aden/marche.gd").new()
var trajet:Curve3D
var parcouru=0.
var vitesse_pas=0.
var elan=0.
var cap_depart=0.

func faire_partir(nom:String,destination:String):
 var corps=get_node_or_null("Expedition") as Node3D
 if nom!="rimbaud" or destination!="ville" or corps==null or not corps.visible:
  montrer_pnj(nom,false)
  return
 if trajet!=null:return
 var points=[Vector2(corps.position.x,corps.position.z)]+CHEMIN_VILLE+[COUR]
 trajet=Curve3D.new()
 trajet.bake_interval=.04
 for i in points.size():
  var p:Vector2=points[i]
  var avant=Vector2.ZERO
  var apres=Vector2.ZERO
  if i>0 and i<points.size()-1:
   var sens=(points[i+1]-points[i-1]).normalized()
   avant=-sens*.33*p.distance_to(points[i-1])
   apres=sens*.33*p.distance_to(points[i+1])
  trajet.add_point(Vector3(p.x,0.,p.y),Vector3(avant.x,0.,avant.y),Vector3(apres.x,0.,apres.y))
 parcouru=0.
 vitesse_pas=0.
 elan=0.
 cap_depart=corps.rotation.y
 actives.erase("pnj_rimbaud")
 # Visible tant qu'on peut le suivre des yeux. Le détail s'allège avec la distance.
 portee_rimbaud(70.)

## Ombre au sol prise sur les niveaux de détail lointains : elle suit la marche
## et coûte une fraction du modèle complet.
func ombre_rimbaud():
 for obj:MeshInstance3D in $Expedition.find_children("*","MeshInstance3D",true,false):
  if not obj.is_visible_in_tree():continue
  var ombre=Objet.forme(obj.mesh)
  ombre.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
  ombre.lod_bias=.002
  ombre.visibility_range_end=29.
  for i in obj.mesh.get_surface_count():ombre.set_surface_override_material(i,obj.get_surface_override_material(i))
  obj.add_child(ombre)
  if obj in demarche.membres:
   ombre.extra_cull_margin=.75
   demarche.membres.append(ombre)

func portee_rimbaud(metres:float):
 for obj in $Expedition.find_children("*","MeshInstance3D",true,false):
  if obj.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:obj.visibility_range_end=metres

## Au rechargement ou si la scène doit conclure : il est déjà rendu.
func fin_trajet():
 if trajet==null:return
 trajet=null
 var corps=$Expedition
 corps.position=Vector3(COUR.x,MARCHE.hauteur(COUR),COUR.y)
 corps.rotation.y=CAP_COUR
 demarche.pose(0.,0.,0.,temps_marche)
 portee_rimbaud(20.)
 var rep=$Reperes/pnj_rimbaud
 rep.position=corps.position
 rep.rotation=Vector3(-.08,CAP_COUR,0.)
 arrive_en_ville.emit("rimbaud")

var temps_marche=0.
func avancer_rimbaud(dt:float):
 if trajet==null:return
 temps_marche+=dt
 var corps=$Expedition
 var longueur=trajet.get_baked_length()
 var pas=minf(.12,dt)
 var voulue=minf(1.31,sqrt(3.2*(longueur-parcouru)))
 # Il s'arrête si le capitaine lui barre le chemin, puis repart.
 var ici=trajet.sample_baked(parcouru,false)
 var devant=trajet.sample_baked(minf(longueur,parcouru+.12),false)-ici
 var ecart=position_sol-Vector2(ici.x,ici.z)
 if ecart.length()<1.15 and ecart.dot(Vector2(devant.x,devant.z).normalized())>.45*ecart.length():voulue=0.
 vitesse_pas=move_toward(vitesse_pas,voulue,pas*2.35)
 parcouru=minf(longueur,parcouru+pas*vitesse_pas)
 if parcouru>=longueur-.004:
  fin_trajet()
  return
 ici=trajet.sample_baked(parcouru,false)
 var direction=trajet.sample_baked(minf(longueur,parcouru+.12),false)-ici
 ici.y=MARCHE.hauteur(Vector2(ici.x,ici.z))
 corps.position=ici
 var cap=lerp_angle(cap_depart,atan2(direction.x,direction.z),smoothstep(0.,.7,parcouru))
 corps.rotation.y=lerp_angle(cap,CAP_COUR,smoothstep(longueur-.94,longueur,parcouru))
 elan=move_toward(elan,smoothstep(0.,.55,vitesse_pas),pas*3.)
 demarche.pose(parcouru,elan*smoothstep(0.,.47,longueur-parcouru),0.,temps_marche)

func bloquer_marche(oui:bool):
 bloque=oui
 if oui:
  capitaine.hide()
  recul=0.
  if arrive:
   cam.position=regard()
   cam.rotation=Vector3(inclinaison,angle,0.)
 cible=Vector2.INF

func verifier_zones():
 for nom in zones:
  var p=$Reperes.get_node(nom).position
  if nom=="embarquer" and not a_marche:continue
  if nom=="pnj_rimbaud" and trajet!=null:continue
  if nom.begins_with("pnj_"):
   var acteur=get_node_or_null(VISIBLES[nom.trim_prefix("pnj_")])
   if acteur!=null and not acteur.visible:continue
  if position_sol.distance_to(Vector2(p.x,p.z))>zones[nom]:
   actives.erase(nom)
  elif not actives.has(nom):
   actives[nom]=true
   repere_atteint.emit(nom)
   return

var a_marche=false
func aller_a(nom:String)->bool:
 if not nom.is_valid_identifier():return false
 var rep=$Reperes.get_node_or_null(NodePath(nom)) as Marker3D
 if not rep:return false
 var p=Vector2(rep.position.x,rep.position.z)
 var cap=rep.rotation.y
 if nom.begins_with("pnj_") or nom=="marchand_abdi":
  p+=Vector2(sin(cap),cos(cap))*1.46
 if nom=="marchandise_abdi":p=Vector2(2.76,-35.92)
 if nom=="accostage" or nom=="boutre_joueur":return false
 position_sol=p
 recul=0.
 capitaine.hide()
 cible=Vector2.INF
 angle=cap
 inclinaison=rep.rotation.x
 arrive=true
 en_depart=false
 a_marche=nom!="arrivee_bateau"
 cam.fov=61.
 cam.position=rep.position+Vector3.UP*1.7 if nom.begins_with("vue_") else regard()
 cam.rotation=Vector3(inclinaison,angle,0.)
 return true

func libre(p:Vector2)->bool:
 if not MARCHE.libre(p):return false
 for n in obstacles:
  if not n.visible:continue
  # S'éloigner de quelqu'un reste toujours possible.
  var lui=Vector2(n.position.x,n.position.z)
  var d=p.distance_squared_to(lui)
  if d<.32 and d<position_sol.distance_squared_to(lui):return false
 return true

const Esquive=preload("res://art/bibliotheque/personnages/esquive.gd")
func avancer(v:Vector2)->float:
 var avant=position_sol
 if libre(avant+v):position_sol+=v
 elif libre(avant+Vector2(v.x,0)) and absf(v.x)>.0001:position_sol.x+=v.x
 elif libre(avant+Vector2(0,v.y)):position_sol.y+=v.y
 # Face à quelqu'un, on passe à côté au lieu de rester collé.
 if avant.distance_squared_to(position_sol)<.09*v.length_squared():
  var gens=PackedVector2Array()
  for n in obstacles:
   if n.visible:gens.append(Vector2(n.position.x,n.position.z))
  position_sol=Esquive.contourner(position_sol,v,gens,libre)
 if position_sol.length()>2.:a_marche=true
 return avant.distance_to(position_sol)

func regard()->Vector3:
 return Vector3(position_sol.x,MARCHE.hauteur(position_sol)+1.7,position_sol.y)

func arriver():
 capitaine.hide()
 attente_rade=false
 actives.clear()
 arrive=false
 en_depart=false
 temps=0.
 cam.fov=61.
 cam.transform=$Reperes/vue_panorama.transform
 $Barque.position.z=31.
 $Mer.material_override.set_shader_parameter("barque_z",31.)

func accoster():
 if arrive:return
 attente_rade=false
 $Barque.position.z=7.6
 $Mer.material_override.set_shader_parameter("barque_z",7.6)
 aller_a("arrivee_bateau")
 accoste.emit()

func partir():
 capitaine.hide()
 if en_depart:return
 en_depart=true
 temps=0.

func finir_depart():
 if not en_depart:return
 en_depart=false
 parti.emit()

func _unhandled_input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_V and not bloque:epaule=not epaule
  if e.keycode==KEY_F6:qualite="leger"
  if e.keycode==KEY_F7:qualite="detail"
  if e.keycode==KEY_SPACE:
   if en_depart:finir_depart()
   elif not arrive and not attente_rade:accoster()
 if bloque or not arrive or en_depart:return
 if e is InputEventMouseMotion and (e.button_mask&MOUSE_BUTTON_MASK_LEFT or Input.mouse_mode==Input.MOUSE_MODE_CAPTURED):
  angle-=e.relative.x*.004
  inclinaison=clampf(inclinaison-e.relative.y*.004,-1.2,1.2)
 if e is InputEventPanGesture:
  angle-=e.delta.x*.055
  inclinaison=clampf(inclinaison-e.delta.y*.055,-1.2,1.2)

func touche(a,b):
 return float(Input.is_key_pressed(a))-float(Input.is_key_pressed(b))

func _process(dt):
 avancer_rimbaud(dt)
 if attente_rade or (bloque and not en_depart):return
 if not arrive or en_depart:
  if sons.size()==2:sons[1].volume_db=-18.
  temps+=dt
  var t=smoothstep(0.,1.,temps/(3. if en_depart else 7.))
  if en_depart:t=1.-t
  $Barque.position.z=lerpf(31.,7.6,t)
  $Mer.material_override.set_shader_parameter("barque_z",$Barque.position.z)
  cam.position=Vector3(-4.*(1.-t),lerpf(3.2,1.7,t),lerpf(34.,-.5,t))
  cam.rotation=Vector3(-.055*sin(t*PI),0.,0.)
  if en_depart and t<=0.:finir_depart()
  elif not en_depart and t>=1.:accoster()
  return
 var avant=position_sol
 var d=minf(dt,.10)
 var tour=touche(KEY_LEFT,KEY_RIGHT)
 angle+=tour*d*1.56
 inclinaison=clampf(inclinaison+touche(KEY_PAGEUP,KEY_PAGEDOWN)*d,-1.2,1.2)
 var v=Vector2(touche(KEY_D,KEY_Q),touche(KEY_DOWN,KEY_UP)+touche(KEY_S,KEY_Z)).limit_length().rotated(-angle)
 if v.length_squared()>.001 or tour!=0:cible=Vector2.INF
 var pas=d*2.85
 if cible!=Vector2.INF:
  var diff=cible-position_sol
  if diff.length()<.05 or avancer(diff.limit_length(pas))<.001:cible=Vector2.INF
 elif v.length_squared()>.001:avancer(v*pas)
 if MARCHE.libre(position_sol):cam.position=regard()
 cam.rotation=Vector3(inclinaison,angle,0.)
 if MARCHE.libre(position_sol):suivre(d,avant)
 verifier_zones()

var epaule=true
var capitaine:Node3D
var recul=0.
var conversation=0.
var sons=[]
func installer_voyage():
 capitaine=Personnage.capitaine(self)
 capitaine.corps.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 capitaine.hide()
 for chemin in ["res://art/sons/zeila_ambiance.ogg","res://art/ports/aden/rames.ogg"]:
  if not ResourceLoader.exists(chemin):continue
  var son=AudioStreamPlayer.new()
  son.stream=load(chemin).duplicate()
  son.stream.loop=true
  son.volume_db=-65.
  add_child(son)
  if AudioServer.get_driver_name()!="Dummy":son.play()
  sons.append(son)

func suivre(dt:float,avant:Vector2):
 if sons.size()==2:
  sons[0].volume_db=-14.-9.*smoothstep(8.,40.,-position_sol.y)
  sons[1].volume_db=-65.
 capitaine.hide()
 var deplacement=position_sol-avant
 var distance=3.7
 for nom in VISIBLES.values():
  var personne=get_node_or_null(nom)
  if personne==null or not personne.visible:continue
  var v=Vector2(personne.position.x,personne.position.z)-position_sol
  if v.dot(Vector2.UP.rotated(-angle))>.77*v.length():
   distance=minf(distance,v.length())
 conversation=lerpf(conversation,1.-smoothstep(1.59,3.32,distance),1.-exp(-7.*dt))
 var axe=Vector2(.59+conversation*.67,3.04-conversation*1.72).rotated(-angle)
 var possible=0.
 if epaule and not bloque:
  for i in range(1,21):
   var test=position_sol+axe*(i*.05)
   if not libre(test) and not (test.y<4. and test.y>0. and absf(test.x)<17.):break
   possible=i*.05
 recul=minf(possible,lerpf(recul,possible,1.-exp(-5.4*dt)))
 if recul<.29+conversation*.2:return
 var pos=position_sol+axe*recul
 cam.position=Vector3(pos.x,regard().y+.52*recul,pos.y)
 cam.rotation.y=angle+atan2((.59+conversation*.67)*recul,distance+(3.04-conversation*1.72)*recul)
 cam.rotation.x=clampf(inclinaison*(1.-.33*conversation*recul)-.128*recul,-1.23,1.22)
 capitaine.show()
 capitaine.position=Vector3(position_sol.x,MARCHE.hauteur(position_sol),position_sol.y)
 var arriere=deplacement.dot(Vector2.UP.rotated(-angle))<0.
 var direction=angle
 if deplacement.length()>.001 and not arriere:direction=atan2(-deplacement.x,-deplacement.y)
 capitaine.rotation.y=lerp_angle(capitaine.rotation.y,direction,1.-exp(-12.*dt))
 var chemin=deplacement.length()
 capitaine.marcher(dt,chemin if chemin<1. else 0.,arriere,cam)
 capitaine.ombrer(1. if PIECES.any(func(r):return r.has_point(position_sol)) else 0.,dt)
