# Aden · ombre des deux dromadaires

[Captures Godot en Compatibilité, avant à gauche, après à droite](Dromadaires.jpg)

Le réglage précédent ajoutait six mètres dans chaque direction à la boîte de visibilité des ombres. Une caméra placée près de cette boîte pouvait conserver le niveau maximal de détail à distance. La nouvelle limite englobe la projection au sol suivant le soleil du marché, avec une marge pour le cou et la queue. Elle est calculée une fois pour chaque orientation de l’animal. Si le soleil ou l’orientation devient mobile, recalculer cette limite.

Le corps et l’ombre réutilisent le même GLB. Aucune modification du shader, des gestes, des passants ou du squelette. Le profil expérimental de la passe précédente reste hors du jeu.

## Comparaison à cadrage fixe

Godot 4.8, 1280 × 720, qualité détail, Mesa llvmpipe. La comparaison porte sur les octets des images brutes avant réduction des vignettes. Le changement se voit sur le contour des ombres au sol. En vue rapprochée, la seconde bête reste visible derrière la première.

| Caméra | Primitives visibles avant | Après | Appels inchangés | Image identique |
|---|---:|---:|---:|---|
| Marché | 465 562 | 367 578 | 74 | Non |
| Trois quarts | 404 620 | 322 199 | 48 | Non |
| Profil proche | 343 656 | 291 061 | 40 | Non |
| Zoom 10° | 588 503 | 588 503 | 41 | Oui |
| Étal | 369 165 | 369 165 | 56 | Oui |

## Parcours complet isolé

Deux exécutions successives du même script `scripts/test/mesure_aden.gd` de la révision acffed8 en Compatibilité. Les deux scripts graphiques passent de 116 646 à 117 433 octets (+787). Aucun maillage ou matériau ajouté.

| Repère | i/s témoin | i/s essai | Primitives témoin → essai |
|---|---:|---:|---:|
| Arrivée | 1,5 | 2,3 | 242 k → 242 k |
| Porte Saïd | 1,2 | 2,4 | 491 k → 488 k |
| Marché | 2,2 | 1,8 | 428 k → 329 k |
| Comptoir Saïd | 2,0 | 2,3 | 429 k → 429 k |
| Bureau Bardey | 1,5 | 2,5 | 402 k → 403 k |

Au marché, la baisse de charge ne s’accompagne pas d’un gain de cadence dans ce parcours. Le chronométrage fluctue aussi dans les deux intérieurs. Chaque fermeture signale un CanvasItem et 76 instances ObjectDB non libérés. La cible de 11 i/s reste à mesurer chez Claude.

## Test alterné du marché uniquement

Dans une seule instance de la scène du port, les deux ombres reprennent tour à tour leur marge initiale (A) et la boîte projetée (B). Après cinq images de chauffe, chaque bloc rejoue les mêmes 14 instants de la foule. Les deux premières images du bloc sont exclues du chronométrage. Les passants et le biais de détail restent identiques.

| Ordre | A en i/s | B en i/s |
|---|---:|---:|
| A puis B | 1,09 | 1,46 |
| B puis A | 1,64 | 1,76 |
| B puis A | 2,09 | 2,24 |
| A puis B | 1,67 | 2,38 |

Sur les 48 images mesurées par réglage, la cadence cumulée passe de 1,54 à 1,89 i/s (+23 %), avec 464 034 puis 366 050 primitives visibles en moyenne. Les quatre paires favorisent B dans la scène isolée. Le résultat contraire dans le parcours complet justifie une contre-mesure avant activation.

## Reproduction sur copie isolée

Cette variante remplace l’essai avec profil binaire. Partir du moteur inchangé de 836ea6c, sans appliquer l’autre patch. Les fichiers [du correctif](projection.patch.gz) et [du test alterné](alternance.gd.txt) accompagnent cette note. Depuis la racine de la copie contenant ce dossier, après import Godot 4.8, exécuter séparément les mesures en 1280 × 720.

```sh
d=docs/avis/projection-aden
godot --audio-driver Dummy --rendering-method gl_compatibility --resolution 1280x720 --disable-vsync -s res://scripts/test/mesure_aden.gd
gzip -dc "$d/projection.patch.gz" | git apply --check
gzip -dc "$d/projection.patch.gz" | git apply
godot --audio-driver Dummy --rendering-method gl_compatibility --resolution 1280x720 --disable-vsync -s res://scripts/test/mesure_aden.gd
cp "$d/alternance.gd.txt" /tmp/alternance-aden.gd
godot --audio-driver Dummy --rendering-method gl_compatibility --resolution 1280x720 --disable-vsync -s /tmp/alternance-aden.gd
```

## Contrôle Forward+

[Les cinq paires sous Vulkan logiciel](Forward.jpg)

Les nombres de primitives sont les mêmes qu’en Compatibilité. Les cinq paires d’images brutes diffèrent sous Forward+. Sur les JPEG réduits à 640 × 360, les écarts maximaux par canal sont de 1/255 au zoom et de 3/255 à l’étal. Au marché, de trois quarts et de profil, respectivement 19, 93 et 126 pixels sur 230 400 dépassent un écart de dix niveaux sur au moins un canal. Ces images fixes ne permettent pas de juger les transitions en mouvement ou la cadence sur matériel physique.
