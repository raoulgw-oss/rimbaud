# Rimbaud · Charte artistique 01

Réalisme illustré, novembre 1880. La silhouette, l’appui au sol et la direction de la lumière doivent rester lisibles à 1280 × 720, avant les textures. Repères de production proposés pour la revue de Claude, ticket #45.

## Une échelle commune

Multiplier les mètres par la densité au niveau des pieds ou de la flottaison. Arrondir une seule fois à l’affichage. Mesurer la partie visible, sans les marges transparentes. Le zoom de l’écran multiplie toutes les longueurs ensemble. [Planche de contrôle](https://github.com/raoulgw-oss/rimbaud/blob/5226c16c4b427aa76fa7ac478d1266b9554158b1/docs/charte/echelle.png).

| Plan | px/m | Adulte 1,70 m | Porte 2,20 m | Sambouk 15 m |
|---|---:|---:|---:|---:|
| Ville lointaine | 4 | 7 | 9 | 60 |
| Rivage des trois rades | 8,5 | 14 | 19 | 128 |
| Mouillage des trois rades | 20 | 34 | 44 | 300 |
| Rue, au seuil des portes | 72 | 122 | 158 | 1 080 |
| Premier plan de la rue | 88 | 150 | 194 | 1 320 |

Dans la rue, interpoler de 72 à 88 px/m entre les lignes de sol 554 et 674. Appliquer le même calcul au capitaine et aux passants avant les différences de stature. Une porte monumentale peut dépasser 2,20 m. Ne pas prendre le rectangle de clic pour la dimension de la maçonnerie. Dans chaque rade, une personne à bord mesure environ 34 px, celle sur le sable 14 à 15 px. La ville lointaine est un plan distinct. Le sambouk actuel fait 302 px visibles sur un cadre de 320. Les 15 m sont une convention du jeu.

## Lumière, matières et couleurs

| Lieu | Lumière | Tons clairs, matière, ombre |
|---|---|---|
| Aden | Couchant rasant à gauche, longues ombres à droite, liseré sur les épaules | miel #FFC979, basalte #503D3B, ombre violette #362C3A |
| Zeila | Midi, haut gauche, ombre courte sous les pieds, horizon diffus | chaux #FFF1CD, lagon #268B92, ombre #526473 |
| Tadjourah | Aube à droite, ombres longues à gauche, Goda plus froid que les toits | rose #F4B699, sable #CA946B, ombre #514961 |
| Interface | Éviter les motifs sous les textes et ménager les accents | encre #302016, parchemin #F2DFB9, bouton bleu #15494F, filet #C89551 |

Adultes de sept à huit têtes. Épaules et hanches tournent en opposition. Le pied en appui reste au sol. Éviter les ombres doubles. Le jeu projette celles des marcheurs. Ne jamais retourner une inscription. Poses de profil vers la droite. Dans un portrait, placer les yeux dans le tiers supérieur et garder le point lumineux dans les yeux du côté du soleil.

## Production et coût de rendu

- Peinture des lointains et des illustrations fixes de dialogue. Blender 5.3.1 pour les objets proches et les marches. Rendre hors du jeu, avec transparence, lumière et ombres propres aux formes. Les scènes Blender ne sont pas chargées par Godot.
- Plafonds de travail par image en pixels : rade 1280 × 720 par plan, rue défilante 1600 × 720, portrait 240 × 300, icône 64 × 64, passant 64 × 128 sur 8 poses, bande 512 × 128. Découper les effets locaux à leur emprise visible. À 14 px, la silhouette suffit. À 128 px, lire la main, la ceinture et les plis. À 300 px, soigner le regard, la toile et les coutures.
- Godot 4.8 Compatibilité. Cible 60 i/s sur le Latitude, soit 16,67 ms par image. Budgets initiaux à vérifier en jeu : rade 5 fonds, 1 navire principal, 2 embarcations secondaires, 8 passants et 4 oiseaux au plus. Rue 4 plans, 8 passants, 1 capitaine et 3 effets locaux. Échoppe 3 plans et 1 marchand animé. Une bande utilise une seule pose à la fois. Aucun calcul plein écran. Réduire les effets avant la lisibilité.
- Joindre le calage et les captures de la dernière copie du jeu. Contrôler marche, occultations, boutons, fluidité moyenne et minimum. Distinguer une mesure sur ordinateur à rendu logiciel du contrôle sur Latitude. Pas de fusion sous 60 i/s sur le Latitude.

## Réemploi et sources

Consulter d’abord art/bibliotheque/{personnages,navires,batiments,accessoires}/nom/ puis la vérité des escales de BASES.md. Chaque dossier contient une source .blend sous 20 Mo, une fiche et des liens relatifs aux rendus livrés pour éviter les doublons. Garder les sources hors de la distribution. Reprendre le [modèle de fiche](https://github.com/raoulgw-oss/rimbaud/blob/5226c16c4b427aa76fa7ac478d1266b9554158b1/art/bibliotheque/fiche.md). Citer auteur, œuvre, date, passage ou page, lien si disponible, détail retenu et incertitudes. Aucun portrait inventé ne vaut preuve d’identité.

## Textes

Version de travail du 21 décembre 2026 · [audit en 1600 × 900](../docs/textes/README.md). Référence de placement en 1280 × 720. Garder les deux fontes [sous licence OFL](https://github.com/raoulgw-oss/rimbaud/blob/5226c16c4b427aa76fa7ac478d1266b9554158b1/art/polices/NOTICE.md) et leurs accents français. Titres désigne Rimbaud Titres (Alegreya 700), Lecture désigne Rimbaud Lecture (Source Sans 3, graisse 500).

En mode net, Godot dessine les lettres à la résolution de la fenêtre avec canvas_items. À 1600 × 900, 20 px de maquette donnent 25 px à l’écran. Ne pas multiplier une deuxième fois. F4 reste disponible pour la version légère. En cas de débordement, raccourcir la phrase ou passer à la ligne avant de réduire la taille.

| Rôle | Police et taille de maquette | Encre | Ombre ou contour | Interligne ajouté |
| --- | --- | --- | --- | --- |
| Titre d’écran de fin | Titres 34 | #302115 | Aucun | 2 px |
| Titre de port, de rencontre, de boutique | Titres 30, 28, 24 | #302115 | Aucun | 2 px |
| Parole du marchand et récit | Lecture 20 | #302115 | Aucun | 2 px |
| Info secondaire et cale | Lecture 17, épilogue 18 | #503827 | Aucun | 2 px |
| Chiffres de la bourse | Titres 21 sur papier, 22 sur bleu | #302115 ou #FFD981 | Aucun | Une ligne |
| Carte, trajet et survol | Titres 17 pour le trajet, Lecture 19 au survol | #302115 | Aucun sur le cartouche | 2 px |
| Noms peints de la carte | DejaVu Serif gras 25 à 27 | #4A2D1C | Filet du cadre, aucune ombre | Une ligne |
| Bouton | Titres 20, 18 pour trois choix de récit, 22 pour une destination | #FFF0CC sur bleu, #302317 sur clair | Décalage vertical 1 px si pris en charge | Une ligne |
| Prix sous un lot | Titres 19 | #F2E3C2 | Noir à 75 %, décalage vertical 2 px | Une ligne |
| Petites aides | Lecture 17 | #FFF2D9 | Ruban sombre sur carte, contour noir 3 px à 85 % sur quai | 2 px |
| Objectif et diagnostic | Lecture 15 pour la jauge, 14 pour F3 | #503827 sur papier, couleur d’état sur pastille sombre | Aucun | Une ligne |

### Calage transmis à Claude

- Dans Style.label, 17 px au minimum et line_spacing de 2 px. Pour les boutons, 18 px au minimum. Les textes tracés directement se règlent à part. Garder les cadres existants et des marges de 16 px autour des paragraphes.
- Sur la carte, conserver les encarts sur le papier et l’aide sur un ruban sombre. Les noms peints restent des images, leur netteté ne profite pas de canvas_items. Ne pas redessiner deux fois le même repère.
- Dans rencontre.gd, limiter à 18 px les trois choix côte à côte. Dans etal.gd, placer la rangée du marchand à (262,626), les sous-totaux 56 px dessous. Dans quai.gd, conserver la position du texte d’aide et réduire son contour de 6 à 3 px.
- Priorité à l’action et au lieu. Rendre le débouché de la marchandise plus visible que les prix anciens. Le bandeau du compteur doit rester en dehors des cartouches de jeu.
