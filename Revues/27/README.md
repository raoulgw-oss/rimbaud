# 27 · Conserver les appuis à distance

[Comparaison agrandie](Bottines.jpg) · [Film](Essai27.mp4) · [Planche générale](Planche.jpg)

Le 26 garde une semelle fine et un bon raccord de près. En forçant ses maillages allégés, on voit le pantalon traverser la bottine. Au dernier niveau, les deux semelles remontent respectivement de 9,74 et 7,57 mm et le bout se réduit à une pointe. La comparaison agrandit ces défauts pour les rendre lisibles. Dans le film, le recul de la caméra commence à 24,80 s.

## Décision

La version G retire le tissu caché au fond de la bottine dans les versions de distance. Elle conserve deux bandes de triangles autour de la cheville et limite la simplification des chaussures au niveau 3. Le pantalon continue de s’alléger jusqu’au niveau 6. Les [données sérialisées de près](verification.txt) sont identiques à celles du 26, y compris les normales et les formes de corpulence. Les huit captures de référence de près, quatre par moteur, ont donné des PNG identiques avant et après.

| Essai | Contact tissu et cuir sur les six niveaux allégés | Décision |
| --- | ---: | --- |
| [26](variantes/temoin.csv) | 3 734 | Témoin |
| [A](variantes/a.csv) | 2 268 | Rabattre le tissu à 138 mm laisse des traversées. |
| [B](variantes/b.csv) | 94 | À 145 mm les grandes faces traversent encore la tige en flexion. |
| [C](variantes/c.csv) | 20 | La découpe à 153 mm laisse aussi des triangles en double. |
| [D](variantes/d.csv) | 594 | La bande de 137 à 160 mm échoue au niveau 5. |
| [E](variantes/e.csv) | 20 | La bande de 145 à 153 mm reste trop courte. |
| [F](variantes/f.csv) | 0 | La bande de 145 à 160 mm suffit mais une semelle remonte encore de 9,74 mm. |
| [G](variantes/g.csv) | 0 | Les deux pieds retrouvent le sol à tous les niveaux au repos. |

Chaque série comporte 1 188 mesures par niveau sur les deux gabarits et les deux côtés. Le [contrôle renforcé](contacts.csv) du modèle retenu ne détecte aucune intersection sur 24 836 mesures à 30 Hz, pleine définition incluse. Marge minimale de 0,434 mm au niveau 2. Le test porte sur les triangles pondérés des deux surfaces, à des instants discrets. Les [diagonales du 26 à 120 Hz](diagonales.csv) confirment que le défaut étudié concerne les niveaux de distance.

## Coût et limites

À 12 m, pour les deux gabarits réunis, le compteur passe de 43 750 à 44 726 triangles avec douze appels de dessin. À 2,50 m il reste à 291 532 triangles. Le fichier bas27.res pèse 633 902 octets et conserve les matériaux du pilote. Le niveau 3 reste anguleux lorsqu’on l’agrandit. Le maintien des deux points bas au repos ne garantit pas la précision du roulement de la semelle allégée pendant la marche. Rendu logiciel sur Godot 4.8, sans chronométrage sur le matériel cible.

## Reproduction dans la copie autonome

- Utiliser raccord27.gd avec les arguments utilisateur 138, 145 ou 145 guide pour A, B ou C. Pour D à G, utiliser coupe27.gd avec respectivement 160 137, 153 145, 160 145 et 160 145 3. Ces scripts écrivent bas.res dans DEST. Seule la version G est chargée par le pilote générique sous le nom bas27.res.
- Exécuter niveaux27.gd avec le chemin du fichier à contrôler. Pour chaque séquence, préparer les sous-dossiers 25 et 26 puis exécuter cuir26.gd à 120 Hz comme dans la revue 26 et diagonales27.gd. Passer à analyse27.py le dossier des niveaux, le binaire compilé de surfaces22.cpp et les deux fichiers Bas.poses dans cet ordre. PAS vaut 12 pour le balayage, 4 pour le contrôle renforcé.
- Pour les vues forcées, vues27.gd prend res://bas26.res puis le chemin du bas.res retenu. planche27.py prend le dossier de captures puis le chemin JPEG. La comparaison porte sur les mêmes phases et le même éclairage.
- Le film reprend les images 0 à 619 du 26, à pleine définition. Les 50 captures de contrôle refaites sur cette portion correspondent octet pour octet. Les 150 images du recul et du retour sont recalculées en continu avec la version G. Utiliser montage25.py avec le numéro 27.
