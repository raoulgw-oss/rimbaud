from pathlib import Path
import sys
txt=Path('base').read_text()
a=txt.index('   var relache :=')
b=txt.index('  h.placer_pied',a)
s='''   var relache := smoothstep(.20,.55,u)*(1.-smoothstep(.55,.995,u))
   rot=Basis(Vector3.RIGHT,deg_to_rad(18.)*relache*force)*rot
   # Poser l’avant de la semelle, puis abaisser le talon autour de ce point fixe.
   if u>.55:
    var bout := Vector3(0.,.003-repos.origin.y,.171637)
    var ancre := inv*point(b,s,largeur,false)+Vector3(0.,0.,.171637)
    var ecart := ancre-(cible+rot*bout)
    var verrou := smoothstep(.55,FIN,u)
    cible.y += ecart.y*verrou
    cible.z += ecart.z*smoothstep(.72,FIN,u)
    cible.x += ecart.x*smoothstep(.72,FIN,u)
'''.replace('FIN',sys.argv[1])
Path(sys.argv[2]).write_text(txt[:a]+s+txt[b:])
