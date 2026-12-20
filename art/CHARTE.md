# Rimbaud · Charte artistique 01

Réalisme illustré, novembre 1880. La silhouette, l’appui au sol et la direction de la lumière doivent rester lisibles à 1280 × 720, avant les textures. Repères de production proposés pour la revue de Claude, ticket #45.

## Une échelle commune

Multiplier les mètres par la densité au niveau des pieds ou de la flottaison. Arrondir une seule fois à l’affichage. Mesurer la partie visible, sans les marges transparentes. Le zoom de l’écran multiplie toutes les longueurs ensemble. [Planche de contrôle](../docs/charte/echelle.png).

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

Consulter d’abord art/bibliotheque/{personnages,navires,batiments,accessoires}/nom/ puis la vérité des escales de BASES.md. Chaque dossier contient une source .blend sous 20 Mo, une fiche et des liens relatifs aux rendus livrés pour éviter les doublons. Garder les sources hors de la distribution. Reprendre le [modèle de fiche](bibliotheque/fiche.md). Citer auteur, œuvre, date, passage ou page, lien si disponible, détail retenu et incertitudes. Aucun portrait inventé ne vaut preuve d’identité.
