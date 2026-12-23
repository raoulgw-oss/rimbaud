# Essai 23 · Pas de précision et contact des doigts

[Comparaison sur le pas de 7 cm](Pas.jpg) · [Relevés par main](resultats.csv)

Sur les petits déplacements, la pose de repos reste en partie active et la main gauche passe près du pan de tunique. Le contrôle de surface du 22 révèle huit échantillons en contact à 7 cm et sept à 9 cm, sur le gabarit mince. La correction ouvre légèrement les bras pendant le mélange des poses. Elle est proportionnelle à l’intensité du pas et disparaît à partir de 27 cm ou sur le gabarit fort. Au pas de 7 cm, l’ouverture supplémentaire atteint 0,7° par côté. Le visage, les mains et la tenue gardent leurs maillages et leurs matériaux.

## Résultats

Sur huit longueurs de pas de 7 à 32 cm, deux origines de repos et deux gabarits, les 3 456 mesures de main donnent un écart minimal de 5,09 mm après correction. Aucun contact détecté. La planche compare le même geste au même instant dans Godot 4.8 Compatibilité, avec vérification en Forward+ logiciel. La projection à l’écran peut encore superposer visuellement les doigts et l’ourlet.

Le contrôle complémentaire reprend une pression de 100 ms puis un changement de cap de ±45° ou ±135° aux deux allures extrêmes. Pour chaque version, huit séquences de six secondes, à 60 échantillons par seconde sur les deux gabarits. Les mesures portent sur les triangles pondérés en pleine définition selon le [protocole 22](../22/README.md). Elles ne garantissent pas la séparation entre les échantillons ni sur les niveaux allégés.

Sur ces diagonales, la distance minimale entre les mains et la tunique passe de 0,31 à 5,56 mm. Les 11 520 mesures après correction restent strictement positives.

[Appuis](appuis19.txt) · [Touches](touches21.txt) · [Pivots](pivot19.txt) · [Changements de vitesse](virages18.txt). Le parcours du film 22 n’utilise que des foulées normales et des pivots. Le pas court est montré sur la planche ci-dessus.

## Reproduction

Lancer petits23.gd et diagonales22.gd avec DEST vers deux dossiers distincts, puis exécuter dans chaque dossier le binaire surfaces22.cpp compilé avec -O3 et C++17, avec respectivement 864 et 2880 comme argument, en enregistrant la sortie dans mesure.csv. synthese23.py prend le chemin du CSV final puis les quatre dossiers des deux versions. Utiliser vues23.gd et planche23.py pour la comparaison visuelle.
