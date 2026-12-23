from pathlib import Path
import sys
a=Path('base').read_text()
i=a.index('  h.placer_pied(s,cible,rot)')
s=a[:i].replace('smoothstep(.55,.89,u)','smoothstep(.55,1.,u)')+'''   # Au retour, ramener la pointe au-dessus de son appui.
   # La progression horizontale et la hauteur s’annulent à 92 %.
   if u>.5:
    var bout := Vector3(0.,.003-repos.origin.y,.171637)
    var decalage := cible+rot*bout-inv*centre-Vector3(0.,0.,bout.z)
    var raccord := smoothstep(.5,.92,u)
    cible.z-=decalage.z*raccord
    cible.y+=smoothstep(.5,.75,u)*(.0VALEUR*lift-decalage.y)
'''.replace('VALEUR',sys.argv[1])+a[i:]
Path(sys.argv[2]).write_text(s)
