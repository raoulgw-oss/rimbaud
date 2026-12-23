# Rimbaud

Un jeu de commerce à la voile dans le golfe d'Aden, vers 1880 : on tient la barre d'un boutre sous le vent de la mousson, et l'on croise Rimbaud.

- Les bases du jeu (décisions, règles, images, feuille de route) : [BASES.md](BASES.md).
- **Partage du travail** (Gwendal, 23/12/2026) : Codex fait seulement l'humain générique (corps commun, marches, gestes, versions allégées) ; l'agent artistique de Claude fait tout le reste de l'image, personnages nommés compris ; le fil du jeu de Claude fait le jeu, l'intégration, les essais et la publication.
- Le tableau de coordination : [COORDINATION.md](COORDINATION.md).

## Version 0.7 « Le commis de Bardey » (PC Linux) — d'après les impressions de Gwendal sur la 0.6

- La saison commence le 1er novembre 1880 ; le propriétaire reprend son sambouk le 1er décembre.
- Quête historique : à partir du 10 novembre (contrat de Rimbaud chez Bardey), l'agence Bardey d'Aden confie Rimbaud, Righas et 5 ballots à mener à Zeila (40 thalers, avant le 22 novembre). On les voit sur le pont ; à Zeila, la barque les mène à la plage.
- Échoppe : boutons « 1 sac », « 5 sacs », « Le plein » / « Tout », total annoncé avant de cliquer.
- Traversées 2 fois plus courtes à l'écran (temps ×8 en mer), même durée en jours.
- Images de Codex : portrait et silhouette de Rimbaud, maison Bardey à Aden, Zeila sans personnages figés, interface peinte (cadres, boutons, bulle, étiquettes, jauge, cadran).

## Version 0.6 « Le pari » (PC Linux) — d'après les impressions de Gwendal sur la 0.5

Pour jouer : l'icône « Rimbaud – dernière version » du bureau met le jeu à jour toute seule (voir la branche `livraisons`).

Quoi de neuf :
1. Le boutre attend à la sortie du port qu'on choisisse sa destination. L'équipage y va en un ou deux grands bords (retour de Zeila : 3,4 jours au lieu de 11). Une seule vitesse, la rapide.
2. Le commerce se fait devant l'étal du marchand, peint par Codex : on clique sur ses sacs pour acheter (doigt appuyé : plusieurs), sur les siens pour vendre. Saïd et Abdi parlent dans une bulle et rappellent les derniers prix vus dans l'autre port.
3. « Le pari » : les prix glissent chaque jour (±20 %), baissent quand on vend beaucoup d'un coup et se remettent en 4 jours ; 2 thalers de vivres par jour de mer ; un bilan après chaque vente ; le but, 500 thalers en 30 jours pour acheter le sambouk.
4. Des ports vivants : houle, tangage, écume et sillage des navires, voiliers qui croisent, passants qui marchent, barque à rames, sons d'ambiance, plans qui glissent pour donner de la profondeur. Plus de boutons permanents : la ville et le bateau s'éclairent au survol.
5. Sur la carte, d'autres voiliers naviguent et la voile du sambouk claque au virement.

Le moteur ne change pas : seul `rimbaud.pck` change.

## Version 0.5 (PC Linux) — d'après les impressions de Gwendal sur la 0.4

Quoi de neuf :
1. On clique sur un port : l'équipage y mène le boutre tout seul, en tirant des bords si le vent est contraire. Une vignette explique chaque manœuvre.
2. Les bateaux vont 3 fois plus vite (Zeila en moins d'un jour, retour en 3 à 4 jours).
3. Le curseur change : une main sur ce qu'on peut cliquer, une croix sur la mer. Les curseurs peints (petit doigt stylisé) viendront de l'agent artistique.
4. Un marchand dans chaque port : Saïd vend des dattes à Aden et achète le café ; Abdi vend le café à Zeila et achète les dattes. Bourse de 100 thalers, cale de 20 sacs.
5. Zeila est un mouillage, comme en 1880 : pas de quai, une barque vient chercher les marchandises.

Le moteur ne change pas : seul `rimbaud.pck` est à remplacer.

## Version 0.4 « La barre » (PC Linux)

Quoi de neuf :
1. On part du port d'Aden, peint par Codex : le sambouk arrive au quai, on clique sur le quai pour prendre la mer.
2. La carte marine du golfe d'Aden, vue de dessus : on clique sur la mer, le boutre prend ce cap et le garde. Une ligne pointillée annonce le nombre de jours.
3. La boussole montre d'où vient le vent et ses trois zones : face au vent (il s'arrête), un peu ouvert (lent), vent de côté ou arrière (il file). Chaque changement de bord coûte un peu de vitesse.
4. Le vent d'est pousse vers Zeila (environ 2,5 jours) ; le retour vers Aden se gagne en tirant des bords (6 à 10 jours).
5. Le temps passe en mer : une journée dure 30 secondes, le bouton « Temps rapide » (ou Espace) va 4 fois plus vite. La mousson se renverse au bout de 30 jours.

Notes visées : plaisir 4, image 5. Pas encore de commerce (version 1.0).

Touches : F3 ou I = compteur d'images par seconde, F ou F11 = plein écran, Espace = temps rapide.

Tous les chiffres du jeu (vitesse, vent, durée d'un jour…) sont dans `scripts/reglages.gd`.

## Fabriquer et essayer (pour le fil qui code)

```
godot --headless --export-release "PC Linux" build/linux/rimbaud.x86_64
godot --path . -- --essai --captures=/tmp/captures
```

`--essai` joue un aller-retour Aden → Zeila → Aden tout seul, prend des captures et affiche la fluidité.
Le jeu est livré en deux fichiers : `rimbaud.x86_64` (le moteur, change rarement) et `rimbaud.pck` (le jeu, à remplacer à chaque version).

## Blender (sans écran, pour le fil qui code)

Les modèles de Blender (humain générique de Codex, anciennes images de décor) sont livrés en images ou en scènes. Pour ouvrir ses fichiers `.blend` et rendre des images dans un nouveau conteneur :

```
bash outils/blender/installer.sh          # Blender 5.3.1 (paquet officiel « bpy »), environ 1 Go, 1 min
blender-py mon_script.py                  # lance un script Blender (import bpy)
```

L'installeur vérifie tout seul qu'il sait enregistrer, rouvrir un `.blend` et rendre une image (Cycles sur processeur, sans carte graphique). Pas d'interface graphique : tout se fait par script. Ouvrir un fichier : `bpy.ops.wm.open_mainfile(filepath="art/....blend")`.

## Avant : la scène de test « Le bateau ivre »

La scène de test du matériel (décembre 2026) reste dans `scenes/test/`. Elle a servi à choisir Godot 4.8 en mode « Compatibilité » (OpenGL 3) et le style « décors peints » qui tient 60 images/s sur le Latitude.
