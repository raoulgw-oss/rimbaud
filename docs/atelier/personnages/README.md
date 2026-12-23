# Atelier des personnages nommés

Chaque personnage part de l'humain générique de Codex (squelette à 53 os, essai 38) et prend le visage, la coiffure et la tenue de son portrait peint.

1. `visages.py` : les repères du visage peint (yeux, nez, bouche, mâchoire). `tete.py` donne à la tête les mêmes proportions et pose la peinture dessus.
2. `tenues.py` : drap, futa, tunique de Codex reteinte, turban, calotte, cheveux crépus, barbe, sandales, lance, bouclier, registre.
3. `galerie.py` : une fonction par personnage. Pose, corpulence, étoffes.
4. `cuire.gd` : un seul maillage posé, une matière partagée, des niveaux de détail.
5. `atlas.gd` : range les visages de Zeila dans les cases libres de `portraits.res`. Aucune image en plus.

```
python3 galerie.py ../humain/sources/generique_v38.glb corps.npz /tmp/gens abdi abban commis tolosa interprete
python3 fils.py /tmp/gens
godot --headless -s cuire.gd -- /tmp/gens /tmp/gens abdi abban commis tolosa interprete
godot --headless -s atlas.gd -- /tmp/gens
```
`fils.py` fond les visages des deux fils ; les copies utilisées sont dans `visages/`. Le pacha est assis : `tenues.robe_assise` tend le bas de sa robe d'un genou à l'autre.

Puis copier `pacha.res` (nommé `gouverneur.res`), `aine.res`, `cadet.res`, `houmed.res`, `garde.res`, `chamelier.res`, `abdi.res`, `abban.res` et `commis.res` (nommé `agent.res`) dans `art/ports/zeila/`, `tolosa.res` et `interprete.res` dans `art/bibliotheque/personnages/quai_residence/`. L'image `visages.png` de ce dossier réunit Tolosa puis l'interprète, teintes × 0,72 et 0,74.

| | triangles de près | mémoire vidéo |
|---|---|---|
| Abdi | 75 500 | 1,7 Mo |
| L'abban | 83 400 | 1,9 Mo |
| Le commis banian | 45 200 | 1,1 Mo |
| Le pacha (assis) | 85 200 | 2,0 Mo |
| Son fils aîné | 80 200 | 1,8 Mo |
| Son fils cadet | 66 900 | 1,7 Mo |
| Houmed | 94 400 | 2,4 Mo |
| Le garde du pacha | 59 100 | 1,5 Mo |
| Le chamelier | 77 900 | 1,8 Mo |
| Tolosa | 70 000 | 1,6 Mo |
| L'interprète somali | 87 500 | 2,1 Mo |
| Image Tolosa + interprète | | 0,7 Mo |

Ils n'ont pas de squelette dans le jeu : la tête qui tourne et le souffle sont calculés par la carte (`vivant.gd`). Ils ne marchent donc pas.

**Portrait.** `portrait.gd` photographie un personnage de l'atelier devant un décor, `peindre.py` en fait un portrait peint de 240 × 300 points, au format des autres. Utilisé pour le berger de l'Ogaden. `portrait_cowasjee.gd` puis `peindre_decor.py` font de même avec un personnage du jeu photographié sur le quai.
