# 30 · Raccord du pantalon à la cheville

[Avant et après](Galons.jpg) · [Cinq variantes](Variantes.jpg) · [Deux diagonales au ralenti](Diagonales.mp4) · [Film général](Essai30.mp4) · [Planche générale](Planche.jpg)

De dos, le pantalon du 29 coupe les deux galons bruns. Sur le mollet fort il ne reste parfois que des fragments du bord supérieur. Les galons et le tissu suivent bien le même os. Le décalage se trouve dans le maillage au repos. Les centres des galons sont déportés de 5 mm vers l’extérieur et de 2 à 3 mm vers l’avant. La coupe de référence est celle d’un pantalon resserré par deux liens qui épousent le mollet.

## Choix

| Essai | Points de coupe hors contour sur 864 | Marge minimale en mm | Lecture de dos et en flexion |
| --- | ---: | ---: | --- |
| 29 | 57 | −5,06 | Interruption nette du brun |
| 1 | 1 | −0,49 | Le recentrage seul laisse une encoche |
| 2 | 0 | 5,65 | Tissu resserré, bord en lame |
| 3 | 0 | 5,68 | Le galon supérieur dépasse davantage |
| 4 | 0 | 4,22 | Deux arrondis continus, saillants de dos |
| **5** | **0** | **2,70** | **Deux lignes continues plus proches du mollet** |

La variante 5 conserve la séparation des liens sans élargir le mollet. Dans le [ralenti à 40 %](Diagonales.mp4), les deux colonnes commencent par le même rassemblement. Le cap change ensuite dans les deux sens. À 2,88 s, le bord du pantalon se lit encore sur la jambe levée. L’autre jambe peut le masquer selon la perspective. Le dessus de la pointe présente encore une cassure en vue oblique.

[Les coupes](coupes.csv) croisent les arêtes du tissu avec les plans médians à 208 et 221 mm et comparent les intersections au contour à 16 côtés. Le test porte sur les deux jambes et les deux gabarits extrêmes au plein détail. Il ne garantit pas la visibilité de toute la largeur du galon. En forçant les niveaux 0, 1, 3, 4 et 6, les deux lignes restent lisibles jusqu’au niveau 3 sur les vues de contrôle. Au niveau 4 il en manque une et au 6 les deux disparaissent comme sur le témoin.

## Contrôles

- [Structure](structure.txt). Sommets touchés entre 199 et 246 mm, aucune face retournée. Le contrôle a écarté un premier encodage qui décalait les normales. La version retenue conserve les tangentes et corrige 304 normales par gabarit. Les indices, les niveaux de détail, les poids et les attributs restent identiques. La pièce compressée passe de 635 355 à 636 216 octets.
- [Appuis](appuis19.txt). Dérive maximale inférieure à 0,001 mm. [Pivot](pivot19.txt), [touches](touches21.txt), [virages](virages18.txt) et [allures](allures18.txt) rejoués. Les 10 200 mesures de cheville sont identiques au 29. Les [7 960 distances cuir et tissu](../29/transferts.csv) sont identiques au 29, minimum 0,632 mm à 120 Hz sur les quatre changements de cap. Le test ne couvre pas les instants entre échantillons.
- Godot 4.8 stable 6b1d9928d, Xvfb, Mesa logiciel. Gros plans comparés en Compatibilité et Forward+, film en Compatibilité. Pas de chronométrage sur Latitude. Aucune ressource externe ajoutée. Les originaux, la semelle, la tige, le squelette et le mouvement du 29 restent intacts.

## Reproduction dans la copie autonome

Dans [Vision15](../../Essais/Vision15), exécuter ourlet30.gd avec le numéro de variante après le double tiret et un dossier DEST distinct par numéro. La source commune est bas28.res. Le 29 modifiait seulement la pose. Installer le résultat 5 sous jeu/bas30.res. Exécuter structure30.gd puis controle30.gd et vues30.gd avec res://bas28.res suivi des cinq chemins absolus, dans les sous-dossiers 1 à 5. planche30.py prend le dossier de captures et le dossier de revue. diagonales30.gd et diagonales30.py produisent les deux vues synchronisées à partir de 200 captures. Le parcours général reprend film19.gd et complements25.gd avec --tout puis montage25.py avec le numéro 30.
