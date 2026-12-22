# Humain générique (MakeHuman)

Objet réutilisable : un corps humain nu et neutre avec son squelette de jeu, fait avec MakeHuman (module Blender MPFB2, éléments CC0). Demandé par Gwendal le 22 décembre 2026 : « juste le squelette pour le moment » (pas de peau détaillée, de cheveux ni de vêtements).

## Utiliser

Instancier `humain.tscn` dans une scène, puis régler dans l'inspecteur ou par code :

| Réglage | Valeurs |
|---|---|
| `sexe` | -1 femme · 0 neutre · 1 homme |
| `corpulence` | -1 mince · 1 corpulent |
| `muscles` | 0 à 1 |
| `age` | 0 (25 ans) à 1 (90 ans) |
| `taille` | -1 petit · 1 grand |
| `peau` | couleur |
| `animation` | `repos`, `marche` (en boucle, sur place) ou `aucune` (pose de base) |
| `vitesse_animation` | 0,2 à 3 |

`accrocher(objet, "hand_r")` met un objet dans la main (il suit l'animation). `position_os("head")` donne la position d'un os. `demo.tscn` montre cinq personnes faites avec le même objet.

## Fichiers

- `humain.glb` : corps (13 380 sommets), squelette de 53 os aux noms standards (pelvis, spine_01…03, thigh_l, calf_l, upperarm_r, hand_r, doigts…), 8 formes de corps, 2 animations. 2 Mo.
- `humain.gd` / `humain.tscn` : l'objet Godot. `demo.gd` / `demo.tscn` : la démo.
- Refaire le modèle : `outils/makehuman/` (Blender 5.3.1 + MPFB2, voir les scripts dans l'ordre 0, 1, 2).

Les noms d'os suivent le squelette « game engine » de MakeHuman, compatible avec les animations Mixamo et Unreal par reciblage.
