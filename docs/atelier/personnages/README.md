# Atelier des personnages nommés

Chaque personnage part de l'humain générique de Codex (squelette à 53 os, essai 38) et prend le visage, la coiffure et la tenue de son portrait peint.

1. `visages.py` : les repères du visage peint (yeux, nez, bouche, mâchoire). `tete.py` donne à la tête les mêmes proportions.
   **Plus de photo sur les visages** (Gwendal, 23/12) : la référence est Cowasjee. `face.py` tire de l'humain de Codex les traits, les yeux, les sourcils et la peinture de la peau (`face.npz`). Dans `galerie.py`, `modele=` règle chaque visage : `TRAITS` (arcade, pommette, joue, mâchoire, nez, lèvres), `RIDES`, sourcils, paupières, teint. Le portrait ne donne que les proportions et le teint.
2. `tenues.py` : drap, futa, tunique de Codex reteinte, turban, calotte, cheveux crépus, barbe, sandales, lance, bouclier, registre.
3. `galerie.py` : une fonction par personnage. Pose, corpulence, étoffes.
4. `cuire.gd` : un seul maillage posé, une matière partagée, des niveaux de détail.
5. `atlas.gd` : ancienne méthode, avec le visage peint (`modele=None`). Les deux femmes et l'enfant de Zeila s'en servent encore.

Garder moins de 65 000 points par personnage : au-delà, le modèle pèse le double.

```
python3 galerie.py ../humain/sources/generique_v38.glb corps.npz /tmp/gens abdi abban commis tolosa interprete
python3 fils.py /tmp/gens
godot --headless -s cuire.gd -- /tmp/gens /tmp/gens abdi abban commis tolosa interprete
godot --headless -s atlas.gd -- /tmp/gens
```
`fils.py` fond les visages des deux fils ; les copies utilisées sont dans `visages/`. Le pacha est assis : `tenues.robe_assise` tend le bas de sa robe d'un genou à l'autre.

Puis copier `pacha.res` (nommé `gouverneur.res`), `aine.res`, `cadet.res`, `houmed.res`, `garde.res`, `chamelier.res`, `abdi.res`, `abban.res` et `commis.res` (nommé `agent.res`) dans `art/ports/zeila/`, `tolosa.res` et `interprete.res` dans `art/bibliotheque/personnages/quai_residence/`.

| | triangles de près | mémoire vidéo |
|---|---|---|
| Abdi | 97 900 | 2,2 Mo |
| L'abban | 114 800 | 2,6 Mo |
| Le commis banian | 58 600 | 1,3 Mo |
| Le pacha (assis) | 100 300 | 2,3 Mo |
| Son fils aîné | 106 500 | 2,3 Mo |
| Son fils cadet | 81 800 | 2,0 Mo |
| Houmed | 114 000 | 2,5 Mo |
| Le garde du pacha | 90 300 | 2,2 Mo |
| Le chamelier | 104 400 | 2,4 Mo |
| Tolosa | 81 300 | 1,8 Mo |
| L'interprète somali | 120 400 | 2,8 Mo |

Ils n'ont pas de squelette dans le jeu : la tête qui tourne et le souffle sont calculés par la carte (`vivant.gd`). Ils ne marchent donc pas.

**Portrait.** `portrait.gd` photographie un personnage de l'atelier devant un décor, `peindre.py` en fait un portrait peint de 240 × 300 points, au format des autres. Utilisé pour le berger de l'Ogaden. `portrait_cowasjee.gd` puis `peindre_decor.py` font de même avec un personnage du jeu photographié sur le quai.
