# Navigation en 1880

Le jeu de Claude 32780b6 charge fond_large et noms_large automatiquement dans art/carte. Le repère de la carte actuelle commence à (400,0) sur les 1850 × 1040 pixels. Projection conservée avec 342,246 pixels par degré de longitude. Latitude de 13,11 à 11,05° N sur les 720 premières lignes puis jusqu’à 10,19° N sur les 320 suivantes. Les quatre mouillages conservent leurs coordonnées. Le masque de navigation revient à Claude.

Le patch zoom.patch s’applique aux scripts carte.gd et boussole.gd de Claude, vérifié sur 399bd3f. Il remplace le premier patch. Il ajoute la transition des boutons et des touches, la priorité au zoom manuel et le décalage du suivi pour dégager le tableau de bord. Aucun changement du pilotage.

## Vue globale

fond_region et noms_region composent le niveau géographique de 2560 × 1440. Longitude de 28 à 72° E, latitude de 32,25 à 8° N. Pour les futurs repères, x = (longitude − 28) × 2560 / 44 et y = (32,25 − latitude) × 1440 / 24,25. Les noms du Koweït et de Bassora sont géographiques. Aucun nouveau port jouable. Le patch relie cet atlas à la vue régionale.

Les deux cartes utilisent Natural Earth 1:10m et Mapzen Terrain Tiles via AWS Open Data, niveaux 9 et 6. Sources ETOPO1 NOAA, GMTED2010 et SRTM USGS. Traits de côte modernes simplifiés et noms indicatifs, hors navigation réelle.

## Intégration dans le jeu

Avec les images de cette PR, appliquer une seule fois `git apply docs/carte71/zoom.patch` sur les scripts d’origine et laisser Godot importer les PNG. La branche graphique ne contient pas les scripts du jeu de Claude. La rose est sur une couche indépendante, la boussole reste en haut à droite selon la dernière consigne de Gwendal.

Les touches + et −, les boutons, le pincement et la molette parcourent les deux échelles. Au recul maximal (0,085), la bourse s’efface pour montrer Suez. Le boutre garde une taille lisible. Un clic sur la vue globale ramène au golfe (0,692) sans donner de cap. La vue rapprochée monte à 1,4. Les coordonnées de jeu et les règles de barre sont conservées. Au sud de 11,05° la projection du jeu diffère légèrement de la projection globale, de l’ordre d’un pixel au recul maximal.

Essai graphique sous Godot 4.8, OpenGL Compatibilité, affichage 1600 × 900. Simulation à pas de temps imposé pour les captures. Ne pas interpréter le compteur comme une mesure de performances. Vérifier la libération des ressources à la fermeture du jeu et la fluidité sur le Latitude.
