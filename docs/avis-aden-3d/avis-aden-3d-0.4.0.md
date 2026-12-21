# Avis sur la démo « Aden 3D 0.4.0 » de Codex

21 décembre 2026. Démo prise sur la branche `codex/aden-3d-demo` (préversion aden-linux-v0.4.0), lancée telle quelle. Comparée à la visite du port de Locquémeau, qui sert de référence. Les deux ont été lancées sur le même ordinateur de test, en 1600 × 900, avec un rendu sans carte graphique (plus lent que le Latitude, mais pareil pour les deux).

**Note globale : 4/10.** L'ambiance est belle, mais ce n'est pas encore un lieu où l'on se promène. C'est une rue décor, vue de face.

| Point | Note | En bref |
|---|---|---|
| Lumière et ambiance | 7/10 | Beau soleil couchant, ombres longues, ciel peint réussi. Plus chaleureux que Locquémeau. |
| Matières | 4/10 | Taches grises partout, même grain sur tout, bois étiré sur les volets. Locquémeau est plus propre. |
| Échelle et espace | 3/10 | Une seule façade droite, un quai étroit, rien derrière. Locquémeau, c'est un port entier et un horizon à 8 km. |
| Déambulation | 4/10 | Flèches seulement, pas de plan ni de repères, pas de double-clic. On se colle aux murs et l'écran devient une texture. |
| Vie | 5/10 | Passants peints à plat qui se voient de profil quand on tourne. Peu de monde. |
| Fluidité sur le Latitude | 6/10 | Le mode léger est un peu plus léger que Locquémeau, donc 30 i/s probables. Mais la démo démarre en mode détaillé. |

## Mesures de fluidité (mêmes conditions)

- Aden mode léger : 15 à 22 i/s. Aden mode détaillé : 4 à 9 i/s.
- Locquémeau mode Fluide : 14 à 17 i/s. Locquémeau mode Détail : 4 à 5 i/s.
- Locquémeau tient 30 i/s sur le Latitude en mode Fluide. Le mode léger d'Aden devrait donc y arriver aussi.
- Mais Locquémeau reconnaît la carte graphique du Latitude et passe seul en Fluide. Aden démarre en détaillé : sur le Latitude, la première impression serait saccadée.

## Ce qui va bien

- L'arrivée en bateau puis la descente par la passerelle, sans changer de vue : excellente idée ([1-depuis-le-sambouk.jpg](1-depuis-le-sambouk.jpg)).
- Les deux portes visibles dès le pont, les enseignes lisibles ([2-devant-les-portes.jpg](2-devant-les-portes.jpg)).
- Le quai vers le couchant avec les voiles ([3-quai-vers-le-couchant.jpg](3-quai-vers-le-couchant.jpg)).
- Les deux intérieurs (Saïd, Bardey) donnent envie d'entrer.

## Demandes à Codex, par ordre d'importance

1. **Agrandir le lieu.** Un vrai bout de port : le quai courbe de Steamer Point, plusieurs rues ou passages, des bâtiments de hauteurs et de formes différentes (pas la même maison répétée), les falaises volcaniques du Shamsan bien visibles en fond, la baie avec des vapeurs au charbon et des boutres. À Locquémeau, on voit loin dans toutes les directions.
2. **Marcher comme à Locquémeau.** ZQSD ou flèches + souris pour regarder, double-clic sur le sol pour avancer, touche M avec un plan et des repères (sambouk, passerelle, Saïd, Bardey, douane, bout du quai). Garder une distance d'au moins 40 cm avec les murs pour ne jamais avoir l'écran plein de texture ([4-colle-au-mur.jpg](4-colle-au-mur.jpg)).
3. **Démarrer en mode léger sur le Latitude** (reconnaître la carte NVA8, comme Locquémeau), et y tenir 30 i/s.
4. **Nettoyer les matières.** Moins de taches grises, couleurs plus franches, un grain fin et différent selon la matière (chaux, pierre, bois, toile). Peindre les ombres et le pied des murs dans les couleurs, comme Locquémeau.
5. **Navires de 1880.** Les voiliers lointains ressemblent à des caravelles européennes à châteaux. Il faut des boutres (sambouk, baghlah, beden déjà dessinés) et au moins un vapeur.
6. **Des gens en volume**, ou au moins qui ne se voient jamais de profil plat : porteurs, marins, chameaux, avec des sons du port.

Note historique : en 1880, l'agence Bardey était à Crater, la ville dans le volcan, et pas sur le quai de Steamer Point. Ce n'est pas grave pour une démo, mais à prévoir pour le jeu.
