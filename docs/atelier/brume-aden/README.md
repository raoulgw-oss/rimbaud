# Aden · coût de la brume

[Compatibilité](brume.jpg) et [Forward+](brvk.jpg). À gauche, réglages actuels. À droite, brume coupée. En haut le quai, en bas le marché. Sans brume, les silhouettes du large et les façades éloignées contrastent davantage, ce qui réduit la séparation entre les plans. Conservation des réglages de 8c32a41.

Dans une copie de test de Godot 4.8, définir DEST comme préfixe absolu des captures et exécuter brume.gd. Caméra V, plein détail, 1280 × 720, temps de jeu arrêté. A garde la brume, B la coupe. En Forward+ les deux types de brume sont coupés ensemble. Moyennes en ms par image sur Mesa llvmpipe.

| Rendu | Vue | A | B | B | A |
|---|---|---:|---:|---:|---:|
| Compatibilité | Quai | 166,2 | 156,4 | 158,6 | 158,1 |
| Compatibilité | Marché | 211,6 | 284,5 | 262,3 | 251,2 |
| Forward+ | Quai | 728,6 | 894,7 | 1 159,6 | 730,7 |
| Forward+ | Marché | 977,1 | 919,1 | 873,5 | 927,8 |

En Compatibilité, cinq images de chauffe puis quatorze mesurées par passage. En Forward+, deux puis quatre. Dispersion importante et effets de recompilation possibles. Aucun gain généralisable au Latitude. Refaire les essais sur matériel avant toute réduction.

## Autres essais écartés

Sur les deux atlas d’ombres, les lectures entières avec texelFetch ont changé jusqu’à 94 pixels au quai, sans accélération stable sur deux séries. La variante textureLodOffset a échoué à la compilation en Compatibilité. Les mesures de cette variante sont invalides. Aucun changement de shader livré dans ce lot.
