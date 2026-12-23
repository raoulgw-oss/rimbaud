"""Range dans aden.tscn et zeila.tscn la liste des images, modèles et sons de chaque port.

Les scripts prennent ces fichiers avec load(), jamais preload() : un script reste chargé jusqu'à
la fin du jeu et garderait tout en mémoire. La liste rangée dans la scène les charge en
arrière-plan avec elle, et les libère avec elle. À relancer quand un port prend un nouveau fichier.
"""
import re, subprocess
from pathlib import Path

EXT = r'(?:png|jpg|webp|glb|scn|res|ogg|wav)'
TYPES = {'png': 'Texture2D', 'jpg': 'Texture2D', 'webp': 'Texture2D', 'glb': 'PackedScene', 'scn': 'PackedScene', 'ogg': 'AudioStream', 'wav': 'AudioStream', 'res': 'Resource'}
PORTS = {'aden': 'art/ports/aden/aden.gd', 'zeila': 'art/ports/zeila/zeila.gd'}
EMPRUNTS = {'arthur_aden.scn', 'righas.scn', 'dromadaire.glb', 't1.png', 't3.png', 'chevre_mawri.res', 'zeila_ambiance.ogg',
            'humain_v2.glb', 'capitaine.res', 'capitaine_dos.res', 'repos_v3.res', 'allures.res'}

def suivre(script, vus):
    """Le script et tous ceux qu'il précharge."""
    if script in vus:
        return
    vus.add(script)
    for autre in re.findall(r'load\("res://([^"]+\.gd)"\)', Path(script).read_text()):
        suivre(autre, vus)

for port, script in PORTS.items():
    vus = set()
    suivre(script, vus)
    stock = set()
    for f in vus:
        for chemin in re.findall(r'"res://([^"%]+\.' + EXT + r')"', Path(f).read_text()):
            if Path(chemin).exists():
                stock.add(chemin)
    if port == 'aden':
        stock |= {f'art/ports/aden/t{k}.png' for k in range(4)}
    else:
        # Zeila n'emprunte à Aden que le capitaine, Rimbaud, Righas, le dromadaire et deux matières.
        stock = {c for c in stock if c.startswith('art/ports/zeila/') or Path(c).name in EMPRUNTS}
    scene = Path(script).with_suffix('.tscn')
    texte = scene.read_text()
    texte = re.sub(r'\[ext_resource [^\n]*id="stock\d+"\]\n', '', texte)
    texte = re.sub(r'metadata/stock = [^\n]*\n', '', texte)
    lignes = [f'[ext_resource type="{TYPES[c.rsplit(".", 1)[1]]}" path="res://{c}" id="stock{i}"]\n' for i, c in enumerate(sorted(stock))]
    premier = re.search(r'\[ext_resource [^\n]*\n', texte)
    texte = texte[:premier.end()] + ''.join(lignes) + texte[premier.end():]
    racine = re.search(r'\[node name="[^"]+" type="[^"]+"\]\nscript = [^\n]*\n', texte)
    liste = ', '.join(f'ExtResource("stock{i}")' for i in range(len(lignes)))
    texte = texte[:racine.end()] + f'metadata/stock = [{liste}]\n' + texte[racine.end():]
    scene.write_text(texte)
    print(port, len(vus), 'scripts', len(lignes), 'fichiers')
