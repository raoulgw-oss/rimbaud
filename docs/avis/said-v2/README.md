# Saïd · échoppe et quai d’Aden

Les vues de gauche proviennent de c594bd1. À droite, le même personnage est équipé de deux adaptations du squelette V2. Cadrage identique dans chaque paire. Rendu Godot 4.8 sur Mesa llvmpipe.

| Mode | Échoppe | Quai |
|---|---|---|
| Compatibilité | [Comptoir, visage, offre, main](Said-comptoir-GL.jpg) | [Salut, distance, profil](Said-quai-GL.jpg) |
| Forward+ | [Comptoir, visage, offre, main](Said-comptoir-VK.jpg) | [Salut, distance, profil](Said-quai-VK.jpg) |
| Compatibilité, extraits 2560 × 1440 | [Les deux poses](Said-HD.jpg) | [Les deux poses](Said-HD.jpg) |

## Portée de la conversion

Le costume assis a 17 surfaces liées au squelette. Au quai les 11 surfaces des manches, des mains et des accessoires sont liées à un second squelette. Les deux versions reprennent les 53 os du maître avec les mêmes parents. Le visage, le turban et le gilet conservent leur géométrie commune. La main qui présente l’offre garde sa déformation locale. Le bas du corps debout reste propre au port.

Les contrôles sur 300 poses assises donnent la même empreinte de trajectoire de la tête et du poignet avant et après. Le poignet sur la poitrine reste en place pendant 300 poses debout. La dérive maximale mesurée aux repères testés est inférieure à 0,001 mm. Cette mesure concerne les os et les transformations, les contacts de surface sont contrôlés sur les images. Le passage entre les deux apparitions, le partage du visage et le retour au détail maximal au zoom sont vérifiés. Les contrôles de Bardey et Righas ont également été rejoués, y compris le chargement de Zeila.

## Poids en octets

| Ressource | Avant | Après |
|---|---:|---:|
| GLB assis | 6 175 156 | 6 450 448 |
| GLB au quai | 1 901 800 | 2 260 736 |
| Scène importée assise | 7 547 382 | 6 699 450 |
| Scène importée au quai | 2 770 416 | 1 592 814 |
| Paquet Linux isolé des deux ports | 103 879 880 | 101 856 836 |

## Coût selon le point de vue

Primitives visibles dans la scène complète en Compatibilité. Le premier essai rendait 293 351 primitives depuis le comptoir et 367 085 depuis le quai à cinq mètres. Le réglage final applique des niveaux de détail distincts au tissu et à la tête.

| Vue 1280 × 720 | Avant | Après |
|---|---:|---:|
| Comptoir | 316 045 | 292 387 |
| Portrait | 414 205 | 414 205 |
| Offre | 438 511 | 453 023 |
| Main | 386 204 | 386 106 |
| Salut | 581 520 | 595 906 |
| Quai à cinq mètres | 375 591 | 364 617 |
| Profil rapproché | 351 680 | 380 450 |

Le profil, l’offre et le salut coûtent davantage. À 2560 × 1440 le comptoir passe de 339 789 à 303 085 et le salut de 732 422 à 761 192. Ces chiffres décrivent les scènes cadrées et ne prédisent pas la fluidité sur le Latitude.

## Reproduction

Copier les trois .gd.txt hors du projet en retirant .txt. Dans une copie du jeu, lancer Godot 4.8 en mode débogage avec -s suivi du chemin du script. Pour les captures said.gd utiliser --fixed-fps 30 avant -s puis -- suivi du préfixe de sortie et du répertoire absolu. Pour verif_s.gd utiliser --headless. Pour banc_said.gd désactiver la synchronisation verticale, en Compatibilité à 1280 × 720.

## Fluidité en rendu logiciel

Le test local compare deux positions, avec six images de chauffe et trente chronométrées. Un seul passage par version. Le test anime le port, ce qui change le nombre de primitives par rapport aux vues fixes.

| Point | Avant en i/s | Après en i/s | Primitives avant → après |
|---|---:|---:|---:|
| Comptoir | 2,39 | 2,49 | 316 045 → 292 387 |
| Quai à cinq mètres | 2,04 | 2,18 | 466 661 → 455 687 |

Dans une copie isolée du jeu d60f2a3 avec les graphismes c594bd1 puis ceux de Saïd, le dernier passage de scripts/test/mesure_aden.gd passe de 3,9 à 3,3 i/s à l’arrivée, de 2,1 à 1,8 devant l’échoppe et de 1,6 à 1,9 au marché. Le marché conserve 639 391 primitives. Ces mesures varient trop pour conclure sur le port entier. Claude doit les recouper sur sa machine.

À la sortie du test du jeu, avertissements CanvasItem et ObjectDB et deux ressources encore utilisées. Dans un essai isolé en mode détaillé, les deux ressources signalées à la sortie immédiate sont aden_ambiance.ogg et sa séquence audio. Après 0,45 seconde entre la libération de la scène et la fermeture du test isolé, aucun avertissement de ressources sur les deux versions. Le jeu et son lanceur ne reçoivent aucun délai.
