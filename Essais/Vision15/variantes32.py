"""Reconstituer les trajectoires expérimentales du 32 depuis le témoin du 31."""
import csv,sys
from pathlib import Path
src,table,out=map(Path,sys.argv[1:])
temoin=src.read_text()
assert 'func progression_pivot' not in temoin
modele=(Path(__file__).parent/'jeu/foulee.gd').read_text()
debut=modele.index('# Accélération progressive, palier')
fin=modele.find('\nfunc ',modele.index('func progression_pivot')+1)
fonction=modele[debut:fin if fin>=0 else None]
for r in csv.DictReader(table.open()):
    d=out/r['version']
    assert d.parent==out
    d.mkdir(exist_ok=False,parents=True)
    s=temoin
    if r['version']!='base':
        suite=fonction
        for nom in ['rampe','attente','arrondi']:
            ligne=next(l for l in suite.splitlines() if l.startswith(' var '+nom+':='))
            suite=suite.replace(ligne,' var '+nom+':='+r[nom])
        test='pivot and not avec_canne and h.get_script().resource_path=="res://pas.gd"'
        ajout='  if '+test+':w=progression_pivot(u)\n'
        s=s.replace('  var lift :=',ajout+'  var lift :=',1)
        if r['exposant']:
            attente=r['attente_vol']
            duree=format(1.-2.*float(attente),'.2f').lstrip('0')
            facteur='' if r['gain']=='1' else '*'+r['gain']
            ajout='  if pivot and s==actif and not avec_canne and h.get_script().resource_path=="res://pas.gd":'
            ajout+=f'lift=pow(maxf(0.,sin(PI*clampf((u-{attente})/{duree},0.,1.))),{r["exposant"]})*force{facteur}\n'
            s=s.replace('  var repos :=',ajout+'  var repos :=',1)
        s+='\n'+suite
    (d/'foulee.gd').write_text(s)
