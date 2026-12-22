# Righas assis · Aden et Zeila

À gauche, modèle du commit 6b4ccb0. À droite, même visage et costume sur la hiérarchie V2 adaptée au corps assis. Captures Godot 4.8 à cadrage fixe, 1280 × 720, recadrées pour la comparaison.

| Mode | Visage | Posture, distance et zoom |
|---|---|---|
| Compatibilité | [Trois angles](Righas-GL.jpg) | [De 2,8 à 10 m](Distance-GL.jpg) |
| Forward+ | [Trois angles](Righas-VK.jpg) | [De 2,8 à 10 m](Distance-VK.jpg) |

## Ce qui est partagé

Rimbaud et Righas utilisent le même calcul de détail apparent. Righas reprend les noms et la parenté des 53 os V2 sur son corps MakeHuman. Ses pivots et ses poids sont propres à la pose assise. Les morphologies et le cycle de marche du modèle debout ne sont pas transférés. Les deux apparitions d’Aden partagent le maillage et gardent chacune un squelette indépendant.

Pendant 300 poses de respiration par apparition, aucun déplacement mesuré aux origines des os des mains et des pieds après correction des clavicules. Le contrôle à Zeila vérifie le chargement et le nombre d’os. Les contacts des doigts avec le tissu restent à juger visuellement.

## Poids en octets

| Élément | Avant | Après |
|---|---:|---:|
| GLB | 3 674 576 | 4 365 916 |
| Scène importée | 4 126 416 | 2 866 062 |
| Paquet Linux isolé des deux ports | 105 922 160 | 104 664 520 |

## Mesures en rendu logiciel

Godot 4.8, Mesa llvmpipe, synchronisation verticale désactivée. Ces essais ne prédisent pas les performances du Latitude.

| Primitives visibles | Avant | Compatibilité | Forward+ |
|---|---:|---:|---:|
| Portrait | 157 738 | 157 738 | 157 738 |
| Environ 5 m | 73 126 | 37 631 | 72 256 |
| 10 m | 35 452 | 11 757 | 24 244 |
| Zoom à 10 m | 122 434 | 146 264 | 146 264 |

Le zoom et la vue à 2,8 m coûtent davantage de primitives. À 5 m, la première passe Forward+ montait à 122 342 primitives. Le réglage final ramène cette vue sous la référence.

Cinq exemplaires à 6 m en Compatibilité, dix images de chauffe puis trente chronométrées. Ordre avant, après, après, avant. Résultats de 4,68 puis 6,78 puis 7,21 puis 5,70 i/s. Les primitives passent de 306 020 à 93 125. Le gain concerne cette scène isolée.

Dans une copie du jeu d60f2a3 avec les graphismes de 6b4ccb0 puis la conversion, scripts/test/mesure_aden.gd en Compatibilité donne 3,6 → 3,9 i/s à l’arrivée, 1,3 → 2,2 devant Saïd et 1,6 → 2,0 au marché. Au marché, 639 395 → 639 391 primitives. L’écart de quatre primitives et la variabilité du chronométrage ne permettent pas d’attribuer la hausse à Righas. Avertissements CanvasItem et ObjectDB à la fermeture. Le dernier ajustement du niveau de détail concerne Forward+ uniquement.

## Reproduction

Copier les fichiers .gd.txt hors du projet sous extension .gd. Les lancer par le paramètre -s de Godot depuis la racine du projet. Pour portrait et banc_r, passer après -- un préfixe de fichier puis un dossier de sortie absolu. Pour portrait, ajouter --fixed-fps 30 avant -s. Pour verif, utiliser la version convertie en mode débogage.
