# Personnage V2 · contrôle des deux ports du 22 décembre

Les GLB et les scripts graphiques des deux ports correspondent à ceux de la branche d’intégration 291b65a. Le contrôle supplémentaire est externe au jeu. Aucun changement des modèles, des réglages ou du lanceur.

## Ce que partagent les personnages

Rimbaud instancie le maître animé via `base_humaine.gd`. Aux balances, le corps de marche est masqué et la pose spécialisée est conservée. Le GLB du costume de Rimbaud ne contient pas lui-même le squelette. Les quatre adaptations ci-dessous ont chacune la même hiérarchie de 53 os que le maître. Elles conservent leurs propres articulations de repos et les gestes spécialisés. Le nombre d’os pondérés compte uniquement ceux qui portent au moins un sommet avec un poids positif.

| Modèle | Surfaces liées | Sommets liés¹ | Os pondérés | GLB avant → actuel en octets | Scène importée avant → actuelle en octets |
|---|---:|---:|---:|---:|---:|
| [Righas](../righas-v2/Righas-GL.jpg) | 4 | 85 124 | 44 | 3 674 576 → 4 365 916 | 4 126 416 → 2 866 062 |
| [Bardey, costume](../bardey-v2/Bureau-HD.jpg) | 23 | 30 507 | 15 | 8 740 724 → 9 000 500 | 10 319 184 → 9 533 130 |
| [Saïd assis](../said-v2/Said-HD.jpg) | 17 | 32 659 | 15 | 6 175 156 → 6 450 448 | 7 547 382 → 6 699 450 |
| [Saïd au quai](../said-v2/Said-quai-GL.jpg) | 11 | 43 291 | 7 | 1 901 800 → 2 260 736 | 2 770 416 → 1 592 816 |
| **Total des quatre adaptations** | **55** | **191 581** | | **20 492 256 → 22 077 600** | **24 763 398 → 20 691 458** |

¹ Somme des entrées POSITION des surfaces liées, sans dédoublonnage entre surfaces. Les scènes importées économisent 4 071 940 octets (16,44 %). Les GLB sources augmentent de 1 585 344 octets (+7,74 %). Ces mesures ne décrivent ni la mémoire vidéo, ni le poids total du paquet, ni la fréquence d’affichage. GLB témoins de 6b4ccb0, scènes témoins des essais individuels liés ci-dessous. Les nouvelles tailles proviennent du cache Godot de la copie intégrée, avec 7 et 2 octets de différence par rapport aux premiers imports de Bardey et Saïd au quai.

Le maître, hors total, pèse 812 196 octets en GLB et 889 967 octets après import. Ses 4 442 sommets sur une surface utilisent 36 os. Les douze habitants de Zeila partagent une fonction de création et des réglages de détail. Ils ne sont pas comptés comme conversions. Passants, trieuses et capitaine restent également hors décompte. Le dromadaire partage le maillage et varie ses matériaux selon le contexte.

## Refaire le contrôle

Depuis le dépôt graphique, exécuter `python3 docs/avis/bibliotheque/verifier_v2.py`. Ajouter le chemin d’une copie du jeu en argument pour contrôler l’intégration. Python standard suffit. Le contrôle compare noms et parentés indépendamment de l’ordre des os, vérifie le format des matrices de liaison et examine les indices et les poids de chaque sommet lié. Il cible les GLB actuels à quatre influences. Trois altérations en mémoire ont bien été rejetées lors de l’essai, un nom de racine modifié, un indice hors squelette et des poids nuls.

Les contrôles Godot 4.8 sans affichage à 30 pas par seconde ont aussi été rejoués sur la copie intégrée.

- [Partage et variantes](partage.gd.txt) vérifie les matériaux, les ombres, l’indépendance des poses et les dromadaires.
- [Righas](../righas-v2/README.md) conserve ses appuis au quai et à bord avec un écart mesuré nul. Présence vérifiée à Zeila.
- [Bardey](../bardey-v2/README.md) conserve l’empreinte de geste 3852764825 et la [prise de plume V13](../bardey-v2/Plume-GL.jpg).
- [Saïd](../said-v2/README.md) conserve l’empreinte 4182083003. Les contrôles du zoom, de la présence au quai et du retour au comptoir réussissent.

Écart maximal de pose mesuré inférieur à 0,000 000 25 m sur les deux contrôles de marchands. Pour chacun, Godot a signalé quatre objets et deux ressources encore utilisés à la fermeture lors du premier passage. Le second passage en mode verbeux n’a pas reproduit ce signalement. Un troisième passage sans cadence imposée, avec les deux scripts publiés, a également terminé sans avertissement et avec les mêmes empreintes. Le script publié de Saïd attend 0,45 s de plus que la copie du premier essai avant de quitter. La cause reste ouverte. Les planches sont celles des comparatifs initiaux. Ces contrôles de structure et de mouvement ne constituent pas une nouvelle mesure de fluidité.
