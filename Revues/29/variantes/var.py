from pathlib import Path
import sys
txt=Path('base').read_text()
a=txt.index('   var relache :=')
b=txt.index('  h.placer_pied',a)
s='''   var fin := clampf((u-.55)/.45,0.,1.)
   var relache := smoothstep(.20,.55,u)*((1.-smoothstep(0.,1.,fin))+KOEF*fin*fin*(1.-fin)*(1.-fin))
   rot=Basis(Vector3.RIGHT,deg_to_rad(18.)*relache*force)*rot
   # Raccorder la pointe en milieu de vol à son appui définitif.
   if u>.5:
    var fenetre := FIN-.5
    var part := clampf((u-.5)/fenetre,0.,1.)
    var pente := 1.5/.84
    var fraction := (.5-.20)/.35
    var angle_depart := force*(deg_to_rad(18.)*smoothstep(.20,.55,.5)-.01)
    var vitesse := force*(deg_to_rad(18.)*6.*fraction*(1.-fraction)/.35-.60*pente)
    var bout := Vector3(0.,.003-repos.origin.y,.171637)
    var bras := Basis(Vector3.RIGHT,angle_depart)*bout
    var trajet := point(b,s,largeur,false)-point(a,s,largeur,false)
    var cible_bout := inv*point(b,s,largeur,false)+Vector3(0.,0.,bout.z)
    var cheville := Basis(Vector3.RIGHT,-.01*force)*Vector3.UP*(repos.origin.y-.003)
    var ecart := -.5*trajet+bras+cheville+Vector3.UP*.078*force-Vector3(0.,0.,bout.z)
    var tangent := trajet*pente+Vector3.RIGHT.cross(bras*vitesse-cheville*.60*pente*force)
    cible=cible_bout+ecart*(1.-smoothstep(0.,1.,part))+tangent*fenetre*part*(1.-part)*(1.-part)-rot*bout
'''.replace('FIN',sys.argv[1]).replace("KOEF",sys.argv[3])
Path(sys.argv[2]).write_text(txt[:a]+s+txt[b:])
