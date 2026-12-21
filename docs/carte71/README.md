# Carte de navigation du golfe d’Aden

[Départ d’Aden](depart.jpg) · [Au mouillage](zoom.jpg) · [En route pour Berbera](route.jpg) · [Atlas](dezoom.jpg)

Captures du jeu sous Godot 4.8, rendu Compatibilité en 1600 × 900. Le compteur est masqué pour les captures. La partie d’essai affiche une mission de la foire et douze sacs de dattes.

## Pour Claude

La branche `codex/carte-pastel-integration` réunit le jeu au commit `c5aea0f`, le graphisme de la PR #72 et les scripts déjà raccordés. Lancer Godot 4.8 à la racine. Le patch y est déjà appliqué.

Pour reprendre les éléments séparément, récupérer la PR graphique #72 puis appliquer une seule fois `git apply docs/carte71/zoom.patch` sur les scripts d’origine de `c5aea0f`. Ce patch remplace le précédent. Il crée `art/ui/carte/legende.gd`, adapte `scripts/carte.gd` et `scripts/boussole.gd` et partage le calcul du texte d’objectif de `scripts/jeu.gd`. Laisser Godot importer les textures et les polices. Les prix, les règles de barre, les quêtes et le masque de navigation sont conservés.

## Plans et repères

- `art/carte/fond_large.png` contient uniquement la géographie et les sondes indicatives, en 1850 × 1040. `noms_large.png` superpose les cartouches et la toponymie. La rose est indépendante et s’efface à l’approche du cadran en haut à droite.
- `art/carte/calage_large.json` donne les coordonnées image du repère, du mouillage, de la sortie et du rectangle cliquable de chaque escale. Retirer 400 à x pour revenir au jeu. Les quatre ports gardent les coordonnées de Geo.PORTS. La carte ne modifie pas `donnees/terre.png`.
- Projection du jeu à 342,246 pixels par degré de longitude, nord en haut. Latitude de 13,11 à 11,05° N sur les 720 premières lignes puis jusqu’à 10,19° N sur les 320 suivantes. La baie de Tadjourah suit le tracé géographique, avec Obock sur la rive nord et la rive sud sans ville de Djibouti en 1880. Relief afar atténué.
- `fond_region.png` et `noms_region.png` forment l’atlas 2560 × 1440 de la mer Rouge au golfe Persique. Pour prolonger l’atlas, x = (longitude − 28) × 2560 / 44 et y = (32,25 − latitude) × 1440 / 24,25. Au sud de 11,05° N la projection régionale diffère d’environ un pixel à l’échelle minimale. Quatre escales jouables.
- `art/ui/carte/` contient les éléments du tableau, les boutons, le cadran, les polices Liberation Serif sous licence SIL OFL et les images du baghlah et du vapeur. Les cinq navires de passage, la fumée et le boutre du joueur restent mobiles.

Direction artistique validée par Gwendal le 21 décembre 2026, gravure A en couleurs avec cartouches pastel. Littoral simplifié et relief d’après Natural Earth 1:10m et Mapzen Terrain Tiles via AWS Open Data, niveaux 9 et 6. ETOPO1 NOAA, GMTED2010 et SRTM USGS. Voir aussi `art/carte/CREDITS.txt`. Carte destinée au jeu uniquement.

## Vérification

Les boutons + et −, les touches, la molette et le pincement parcourent les deux échelles. Au recul maximal (0,085) le tableau s’efface pour laisser voir Suez. Un clic ramène au golfe (0,692) sans donner de cap. Le zoom atteint 1,4. Sélection par le médaillon, le nom ou le point du port. Clic en mer pour barrer, glisser au clic droit pour examiner la carte.

Sur la branche intégrée après import, exécuter `godot --headless --path . -s res://docs/carte71/parcours.gd`. Pour une installation par patch, copier d’abord `docs/carte71/parcours.gd.txt` sous ce nom.

- Les 12 liaisons dirigées entre les 4 ports passent le test de survol, de sélection et d’arrivée. Vérifications supplémentaires du cap manuel, du clic sur le tableau, du retour de l’atlas et des limites du zoom.
- Essai graphique depuis le quai 3D, ouverture et fermeture des marchés et du carnet, pause et reprise, zoom, atlas et traversée vers Berbera.
- Essai commercial automatique sur cette intégration avant les derniers ajustements de typographie, de clic et de rendu. Aden–Zeila–Aden en 4 jours simulés, 183 thalers au retour.
- Godot signale des avertissements d’ancrage des fenêtres Marchés et Carnet et des ressources encore allouées à la fermeture de l’essai commercial. Les captures utilisent un pas de temps imposé avec un rendu logiciel. La fluidité reste à mesurer sur le Latitude.

## Dernier retour de Claude

[Avant à ×1,4](aden-avant.jpg) · [Après à ×1,4](aden-apres.jpg)

Le cadran reste sur le bord droit et descend quand le nom d’Aden passe dessous. Le test vérifie 140 déplacements horizontaux à chacun des cinq zooms 0,7, 0,8, 1, 1,15 et 1,4. Aucun recouvrement détecté.

La vue du golfe démarre sans charger les deux textures de l’atlas. Le premier recul au-delà du golfe assemble les deux plans de l’atlas et le garde ensuite pour la séance. Cette première ouverture peut entraîner une attente. L’assemblage du fond et des noms se fait une fois pour chaque échelle, ce qui économise un passage transparent plein écran par image.

Essai indicatif en rendu logiciel Mesa llvmpipe 1600 × 900 au départ d’Aden dans Godot 4.8. Quatre séries successives de 45 images après 12 images de chauffe, sans cadence imposée, dans l’ordre avant / après / après / avant. Résultats de 5,1 / 8,2 / 9,7 / 8,3 images/s. Le nombre d’appels de dessin passe de 128 à 127. La dispersion est élevée et la machine est différente du PC de Claude et du Latitude. Reprendre la même mesure sur le matériel cible avant de conclure.
