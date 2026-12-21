# Navigation en 1880

Le jeu de Claude 32780b6 charge fond_large et noms_large automatiquement dans art/carte. Le repère de la carte actuelle commence à (400,0) sur les 1850 × 1040 pixels. Projection conservée avec 342,246 pixels par degré de longitude. Latitude de 13,11 à 11,05° N sur les 720 premières lignes puis jusqu’à 10,19° N sur les 320 suivantes. Les quatre mouillages conservent leurs coordonnées. Le masque de navigation revient à Claude.

Le patch zoom.patch est réservé à Claude sur 32780b6. Il ajoute la transition des boutons et des touches, la priorité au zoom manuel et le décalage du suivi pour dégager le tableau de bord. Aucun changement du pilotage.

## Carte régionale

fond_region et noms_region composent le niveau géographique de 2560 × 1440. Longitude de 28 à 72° E, latitude de 32,25 à 8° N. Pour les futurs repères, x = (longitude − 28) × 2560 / 44 et y = (32,25 − latitude) × 1440 / 24,25. Les noms du Koweït et de Bassora sont géographiques. Aucun nouveau port jouable. Ce niveau reste à brancher au dézoom avec Claude.

Les deux cartes utilisent Natural Earth 1:10m et Mapzen Terrain Tiles via AWS Open Data, niveaux 9 et 6. Sources ETOPO1 NOAA, GMTED2010 et SRTM USGS. Traits de côte modernes simplifiés et noms indicatifs, hors navigation réelle.
