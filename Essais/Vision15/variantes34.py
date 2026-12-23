"""Recréer les 15 essais du transfert latéral à partir de la foulée du 33."""
from pathlib import Path
import sys
src,d=map(Path,sys.argv[1:])
s=src.read_text()
assert 'if not pivot and k==0' not in s
repere=' # Recentrer progressivement'
assert s.count(repere)==1
d.mkdir()
(d/'temoin.gd').write_text(s)
for n in [2,3,4,5,6,7,*range(21,30)]:
    nom=f'a{n}' if n<10 else f'b{n}'
    puissance=n if n<10 else n/10
    x=f''' if not pivot and k==0 and not avec_canne and h.get_script().resource_path=="res://pas.gd":
  var amorce := 1.-(1.-u)**{puissance}
  tr.origin.x *= amorce*amorce
'''
    (d/f'{nom}.gd').write_text(s.replace(repere,x+repere))
