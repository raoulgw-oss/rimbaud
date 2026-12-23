extends SceneTree
# Événements clavier et référence à phase égale sur le premier pas.
func _initialize():go.call_deferred()
func touche(code,etat=true):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=etat
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func go():
 var f=FileAccess.open(OS.get_environment("DEST")+"/clavier.csv",FileAccess.WRITE)
 f.store_line("volume,vitesse,hz,version,vitesse_tete_mm_s,course_tete_mm,deport_bassin_mm,ecart_os_mm")
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var tete=sk.find_bone("head")
 var bassin=sk.find_bone("pelvis")
 var errors=0
 for q in 2:
  h.ajuster(float(q))
  for code in [KEY_MINUS,0,KEY_PLUS]:
   for hz in [30,60,120]:
    var p=load("res://clavier.tscn").instantiate()
    root.add_child(p)
    p.set_physics_process(false)
    p.humain.ajuster(float(q))
    if code:
     for i in 6:
      touche(code)
      touche(code,false)
    if absf(p.vitesse-(.45 if code==KEY_MINUS else 1.25 if code else p.BASE))>.00001:errors+=1
    var dt=1./hz
    p._physics_process(.4)
    var vitesse=p.vitesse
    var actuel=p.humain.squelette
    var avant=[actuel.get_bone_global_pose(tete).origin.x,actuel.get_bone_global_pose(tete).origin.x]
    var pic=[0.,0.]
    var amplitude=[0.,0.]
    var trajet=[0.,0.]
    var erreur=0.
    h.trajet=load(OS.get_cmdline_user_args()[0]).new(1.84,0.)
    touche(KEY_DOWN)
    for i in range(1,floori(.46*hz/vitesse)+1):
     p._physics_process(dt)
     h.sequence(dt*i*vitesse/p.BASE,.4)
     for j in 2:
      var os=sk if not j else actuel
      var x=os.get_bone_global_pose(tete).origin.x
      var dl=absf(x-avant[j])*1000.
      pic[j]=maxf(pic[j],dl*hz)
      trajet[j]+=dl
      amplitude[j]=maxf(amplitude[j],absf(os.get_bone_global_pose(bassin).origin.x)*1000.)
      avant[j]=x
     if p.humain.trajet.pas!=1 and p.humain.trajet.pas!=2:errors+=1
     if absf(p.temps-dt*i*vitesse/p.BASE)>.000001:errors+=1
     for id in sk.get_bone_count():
      var nom=String(sk.get_bone_name(id))
      if nom not in ["foot_l","foot_r"]:continue
      var a=sk.global_transform*sk.get_bone_global_pose(id)
      var b=actuel.global_transform*actuel.get_bone_global_pose(id)
      erreur=maxf(erreur,a.origin.distance_to(b.origin)*1000.)
    touche(KEY_DOWN,false)
    if erreur>.001 or pic[1]>pic[0]:errors+=1
    for j in 2:f.store_line("%d,%.5f,%d,%d,%.4f,%.4f,%.4f,%.7f"%[q,vitesse,hz,33+j,pic[j],trajet[j],amplitude[j],erreur])
    p.free()
 f.close()
 print("écarts hors limites ",errors)
 quit(int(errors>0))
