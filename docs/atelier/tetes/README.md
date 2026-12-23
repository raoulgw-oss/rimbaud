# Têtes des personnages nommés

Chaque visage part de **l'humain commun** (Codex) et d'une **photo**. La photo sert à mesurer. Elle n'est jamais posée sur la peau.

Premier personnage : Rimbaud, d'après le portrait de Carjat, un peu vieilli (26 ans en 1880).

## La méthode, dans l'ordre

1. **Réglages.** `reglages.npz` : 152 réglages de forme (nez, mâchoire, front, lèvres...) ajoutés à la tête commune par `reglages.py`. Ils manquent dans l'humain de Codex.
2. **Calage.** `caler.py` règle la tête et la caméra jusqu'à ce que 478 repères tombent sur ceux de la photo. Les réglages d'âge et de profondeur sont tenus serrés : une seule photo de face ne dit presque rien du profil.
3. **Sculpture.** `rimbaud.py` : paupières et lèvres redessinées anneau par anneau d'après des courbes relevées sur la photo, puis nez, joues, mâchoire, oreilles, cou.
4. **Poil.** `chevelure.py` : environ 2 900 racines réparties sur tout le crâne. Le sens et la hauteur viennent de lignes relevées sur la photo devant, et de lignes simples derrière. Les mèches voisines se rejoignent vers la pointe, en grandes et petites touffes. Quelques touffes très visibles sont tracées à la main (`TOUFFES`). `cheveux.py` garde les relevés de la photo et les sourcils.
5. **Contrôle.** `buste.py` : photo, superposition, même angle, face, trois quarts, profil. `contour.py` : contour de la tête dessiné sur la photo.

## Lancer

```
export TRAVAIL=/tmp/tetes            # images et fichiers de passage
blender-py cheveux.py                # sculpte la tête et pose les cheveux (30 s)
KP=2 ECH=32 blender-py buste.py      # planche complète (3 min) ; sans KP ni ECH : aperçu en 40 s
```

`caler.py` ne sert que pour une nouvelle photo. Il demande un détecteur de repères : `PYTHON_REPERES` (un Python avec mediapipe) et `MODELE_REPERES` (face_landmarker.task).

## Pour le personnage suivant

- Faire un dossier `donnees-<nom>/` : photo, repères, calage.
- Copier `rimbaud.py` et reprendre les chiffres un par un. Les gestes restent, les mesures changent. **Ne jamais garder les traits de Rimbaud.**
- Portrait de trois quarts : laisser le calage tourner la tête. Prendre les mesures sans redresser donne un visage tordu.
- Ne pas juger une tête chauve. Sans sourcils ni cheveux, même une tête juste paraît anonyme : quatre regards neufs ont donné 5 sur 10 à la tête nue, et la note monte dès que le poil est posé.

## Style commun

Il vient du portrait de Carjat, que Gwendal a choisi pour tout le jeu. Il s'agit de s'inspirer de ce style, pas de copier Rimbaud.

| Quoi | Règle |
|---|---|
| Lumière | Une seule grande source, haute, sur le côté. Un côté clair, un côté dans l'ombre douce. Un filet de lumière derrière. |
| Modelé | Grands plans doux, peu de détails. Pas de pores ni de rides dessinées. L'âge se lit dans les volumes. |
| Traits nets | Trois seulement : bord des paupières, fente de la bouche, narines. Tout le reste est fondu. |
| Regard | Paupière du haut lourde, qui couvre le tiers de l'iris. Le regard passe un peu au-dessus de celui qui regarde. |
| Sourcils | Légers, en brins couchés. Leur dessin change à chaque personnage. |
| Cheveux, barbes | De grosses masses d'abord, quelques mèches libres ensuite. Jamais de paquets réguliers. |
| Asymétrie | Un sourcil, un coin de bouche, une paupière. Un ou deux millimètres. |
| Teintes | Sourdes, tirées du bistre et de l'ocre. À fixer à l'étape de la peau, après l'avis de Gwendal. |

## Ce qui manque dans l'humain de Codex

- Des réglages de forme du visage.
- Des paupières et des lèvres plus fines : leurs mailles sont trop larges pour un gros plan, elles sont redessinées ici.

## Sources

- Portrait de Rimbaud : Étienne Carjat, vers 1871, domaine public, Wikimedia Commons (`donnees-rimbaud/carjat.png`).
- Réglages de forme : MakeHuman 1.3.2, licence CC0.
- Repères du visage : MediaPipe Face Landmarker, licence Apache 2.0 (outil seulement, rien n'est livré dans le jeu).

## Étape 2 : la tête du jeu (peau, yeux, poil)

1. `blender-py jeu.py` (25 s) : peint les teintes sans aucune lumière, allège la peau à 20 000 triangles en gardant serrés les yeux et la bouche, transforme les mèches en rubans, puis calcule ce que chaque point voit autour de lui (16 nombres, 640 directions).
2. `godot --headless -s docs/atelier/tetes/poser.gd` (1 s) : range le tout dans `art/bibliotheque/personnages/<nom>/tete.res`.
3. `banc.gd` (2 s) : vues fixes sous les lumières `aden`, `atelier`, `soir`, `photo` ; le cadre `carjat` reprend la place exacte de l'appareil du portrait.

Les matières communes sont dans `art/bibliotheque/personnages/visage/` (peau, œil, cheveux, `lumiere.gdshaderinc`). Aucune ombre n'est peinte : la direction du soleil, sa couleur, le ciel et le sol sont des réglages de la matière. Une pièce ou un autre port change ces réglages, pas la tête. `regard` déplace l'iris.

Poids de Rimbaud au onzième tour, tête seule : 9,98 Mo de mémoire vidéo, 123 500 triangles de près (peau 20 900, yeux 2 500, poil 100 200). Trop lourd pour le Latitude en gros plan : réduire l'empilement des mèches avant l'entrée dans le jeu. La version de loin est faite par `loin.gd` (branche du jeu).

### Ce que onze tours ont appris

- **Les cheveux plantés** remplacent les mèches qui partaient toutes de la raie : elles dessinaient une étoile et un casque.
- **La lumière des cheveux va par grandes masses** (deux moyennes, serrée puis large, dans `jeu.py`). Calculée mèche par mèche, elle fait des tuiles.
- **Les poils fins sont dessinés dans la peau** (`duvet.png`, 1024 points) : sourcils, duvet de la lèvre, barbe rasée. Quelques brins en relief par-dessus suffisent.
- **La teinte tirée de la photo** (`lumiere_photo.py`) : on retrouve la lumière du portrait, on l'enlève, on garde seulement le clair et le foncé. Bien dosée, elle bat la peau peinte. Poussée au maximum, elle fait des taches. Une plaque de 1871 ne voit que le bleu : ce qui y est sombre est surtout roux. Ce qui y est clair doit rester neutre, sinon la peau verdit.
- **Les yeux** : pas de trait sous l'œil, le bord du bas reste clair ; de vrais cils en haut ; le haut du globe est à l'ombre ; de loin, l'œil se lit comme une tache sombre.
- **Comparer photo et moteur en noir et blanc** avec vert × 0,3 + bleu × 0,7, au même cadrage, et regarder les yeux et la bouche de très près. Un chiffre par zone ne remplace pas ce regard.
- **Juger sous la vraie lumière du port** (réglages `aden` et `zeila` de `banc.gd`), pas sous une lumière de studio.
- `MOUSTACHE=0` enlève la moustache.

Leçons sur les valeurs : elles font la ressemblance autant que la forme (côté à l'ombre sombre, lèvre du haut sombre, lèvre du bas presque peau, orbites denses). Superposer la vue `photo:0:carjat` au portrait avant de toucher à la forme.
