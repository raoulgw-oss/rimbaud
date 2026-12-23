extends SceneTree
func _initialize():go.call_deferred()
func go():
 var pilote=load("res://clavier.tscn").instantiate()
 root.add_child(pilote)
 pilote.set_physics_process(false)
 var vues=OS.get_cmdline_user_args().has("--vues")
 var c=pilote.camera
 pilote.info.hide()
 root.size=Vector2i(560,680)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=1.25
 var sk=pilote.humain.squelette
 var ids=[]
 for nom in ["pelvis","head","hand_l","hand_r","foot_l","foot_r"]:ids.append(sk.find_bone(nom))
 var sortie=FileAccess.open(OS.get_environment("DEST")+"/virages.csv",FileAccess.WRITE)
 sortie.store_line("volume,hz,i,cap,pivot,phase,erreur_mm,erreur_deg,bassin_dy_mm,tete_dy_mm,tete_dx_mm,tete_deg")
 var pire=0.
 for q in [0.,1.]:
  var ref=[]
  for hz in [120,60,30]:
   pilote.humain.ajuster(q)
   pilote.cadre.transform=Transform3D.IDENTITY
   pilote.origine=0.
   pilote.vitesse=pilote.BASE
   pilote.cible=.65
   var ancien=[]
   var erreur=0.
   for i in range(17*hz):
    var t=i/float(hz)
    if i==hz:pilote.cible=1.25
    if i==3*hz:pilote.cible=.45
    if i==5*hz:pilote.cible=.95
    if i==9*hz:pilote.cible=1.15
    if i==13*hz:pilote.cible=.55
    var dir=Vector2.DOWN
    if t>=2.8:dir=Vector2.RIGHT
    if t>=6.5:dir=Vector2.DOWN
    if t>=10.:dir=Vector2.UP
    if t>=15.:dir=Vector2.ZERO
    pilote.avancer(1./hz,dir)
    if (i+1)%(hz/30)!=0:continue
    var k=(i+1)/(hz/30)-1
    var poses=[]
    var ecart=0.
    var rotation=0.
    for j in ids.size():
     var p=sk.global_transform*sk.get_bone_global_pose(ids[j])
     poses.append(p)
     if hz<120:
      ecart=maxf(ecart,p.origin.distance_to(ref[k][j].origin)*1000)
      var delta=(p.basis*ref[k][j].basis.inverse()).get_rotation_quaternion()
      rotation=maxf(rotation,rad_to_deg(2.*atan2(Vector3(delta.x,delta.y,delta.z).length(),absf(delta.w))))
    if hz==120:ref.append(poses)
    erreur=maxf(erreur,ecart)
    pire=maxf(pire,maxf(ecart,rotation))
    if ancien.is_empty():ancien=poses
    var b=poses[0].origin-ancien[0].origin
    var h=poses[1].origin-ancien[1].origin
    var dq=(poses[1].basis*ancien[1].basis.inverse()).get_rotation_quaternion()
    var angle=rad_to_deg(2.*atan2(Vector3(dq.x,dq.y,dq.z).length(),absf(dq.w)))
    sortie.store_line("%d,%d,%d,%.3f,%d,%.3f,%.6f,%.6f,%.5f,%.5f,%.5f,%.5f"%[q,hz,k,pilote.cadre.rotation_degrees.y,int(pilote.humain.trajet.tours>0),pilote.temps,ecart,rotation,b.y*1000,h.y*1000,h.x*1000,angle])
    ancien=poses
    if vues and k==438 and hz!=60:
     var centre=Vector3(1.84,.54,3.9)
     c.position=centre+Vector3(4,0,0)
     c.look_at(centre)
     await process_frame
     await RenderingServer.frame_post_draw
     root.get_texture().get_image().save_png(OS.get_environment("DEST")+"/%d-%d.png"%[q,hz])
   print("volume ",q," Hz ",hz," actif ",pilote.actif," fin ",pilote.humain.global_position," ecart mm ",erreur)
   if pilote.actif:quit(1);return
 sortie.close()
 quit(1 if pire>.01 else 0)
