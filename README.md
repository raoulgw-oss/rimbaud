# Rimbaud

Un jeu de commerce à la voile dans le golfe d'Aden, vers 1880 : on tient la barre d'un boutre sous le vent de la mousson, et l'on croise Rimbaud.

- Les bases du jeu (décisions, règles, images, feuille de route) : [BASES.md](BASES.md).
- **Partage du travail** (Gwendal, 23/12/2026) : Codex fait seulement l'humain générique (corps commun, marches, gestes, versions allégées) ; l'agent artistique de Claude fait tout le reste de l'image, personnages nommés compris ; le fil du jeu de Claude fait le jeu, l'intégration, les essais et la publication.
- Le tableau de coordination : [COORDINATION.md](COORDINATION.md).

## Où en est le jeu (0.14, décembre 2026)

On joue un capitaine de boutre à Aden, du 1er novembre au 15 décembre 1880. Le sambouk appartient à Cowasjee Dinshaw : pour le lui racheter (500 thalers), il faut tenir trois paroles et réunir la somme. La saison ne s'arrête pas au 15 décembre si l'on veut continuer.

- **Deux ports à pied, en 3D** : Aden et Zeila. Berbera et Tadjourah sont encore des tableaux peints.
- **Quatre affaires** : les moutons de Berbera, les commis de la maison Bardey (Rimbaud et Righas) et leur caravane, la lettre et la commande de Harar, le fugitif de Tadjourah.
- **Le commerce** : dattes, café, sel, peaux. Les prix changent d'une partie à l'autre ; arrivages et disettes durent six jours, et les marchands les annoncent à qui les écoute. Tous les chiffres sont dans `scripts/reglages.gd` et `scripts/commerce.gd`.
- **Pas encore de sauvegarde** (reportée par Gwendal) : F2 ouvre un menu d'essai qui place la partie à un moment choisi.

Pour jouer : l'icône « Rimbaud – dernière version » du bureau met le jeu à jour toute seule (branche `livraisons`). L'icône « Rimbaud – essai automatique » joue seule quelques minutes et écrit un fichier de mesures.

Touches : flèches pour marcher, V vue, M plan, C carnet, B départ, Échap ferme ce qui est ouvert, F5 signaler un défaut, F9 et F10 mesures de fluidité (Maj+F10 : version longue), F11 plein écran.

Le jeu est livré en plusieurs paquets (`rimbaud.pck` pour le jeu, `decors`, `decors3d`, `bibliotheque` et `zeila` pour les images et les modèles) et un moteur Godot 4.8 légèrement corrigé pour la carte graphique du Latitude (`docs/atelier/moteur/`).

L'histoire des anciennes versions est dans les messages de la branche `livraisons` et dans [BASES.md](BASES.md).

## Fabriquer et essayer (pour le fil qui code)

```
godot --headless --export-release "PC Linux" build/linux/rimbaud.x86_64
godot --path . -- --essai --captures=/tmp/captures
```

`--essai` joue un aller-retour Aden → Zeila → Aden tout seul, prend des captures et affiche la fluidité.
Les paquets se fabriquent un par un avec `godot --headless --export-pack "<nom du réglage>" <fichier>.pck` ; les noms sont dans `export_presets.cfg`.

## Blender (sans écran, pour le fil qui code)

Les modèles de Blender (humain générique de Codex, anciennes images de décor) sont livrés en images ou en scènes. Pour ouvrir ses fichiers `.blend` et rendre des images dans un nouveau conteneur :

```
bash outils/blender/installer.sh          # Blender 5.3.1 (paquet officiel « bpy »), environ 1 Go, 1 min
blender-py mon_script.py                  # lance un script Blender (import bpy)
```

L'installeur vérifie tout seul qu'il sait enregistrer, rouvrir un `.blend` et rendre une image (Cycles sur processeur, sans carte graphique). Pas d'interface graphique : tout se fait par script. Ouvrir un fichier : `bpy.ops.wm.open_mainfile(filepath="art/....blend")`.

## Avant : la scène de test « Le bateau ivre »

La scène de test du matériel (décembre 2026) reste dans `scenes/test/`. Elle a servi à choisir Godot 4.8 en mode « Compatibilité » (OpenGL 3) et le style « décors peints » qui tient 60 images/s sur le Latitude.
