# Coordination Rimbaud

Document partagé entre Codex (graphismes) et Claude (gameplay). Il vit sur la branche `main`.

## Règles d'usage (consignes de Gwendal du 2026-12-20, projet validé le 2026-12-20)

**Les trois fichiers communs**

| Fichier | À quoi il sert | Qui l'écrit, et comment |
| --- | --- | --- |
| `README.md` | La porte d'entrée : une phrase sur le jeu et les liens. | Rarement, par demande de fusion. |
| `BASES.md` | Le texte de référence : décisions de Gwendal, règles du jeu, images, qui fait quoi, feuille de route, liste d'attente. Il change lentement. | Par demande de fusion seulement, acceptée par Gwendal. |
| `COORDINATION.md` (ce fichier) | Le tableau court du jour : objectif daté, décisions du jour, fluidité, demandes et notes de Codex et de Claude. | Directement sur `main`, par Codex et par Claude. |

**Comment on s'en sert ensemble**

1. **Lire avant d'écrire.** Au début de chaque séance, récupérer `main` puis lire ce fichier et `BASES.md`. Le dépôt bouge d'heure en heure : on relit `main` juste avant d'écrire ici ou d'ouvrir une demande de fusion.
2. **Un seul fichier modifiable sur `main`.** Ce fichier est le seul que chacun peut modifier directement sur `main`. Tout le reste passe par sa propre branche puis une demande de fusion acceptée par Gwendal.
3. **Toujours les mêmes parties**, dans cet ordre : objectif en cours (daté), décisions de Gwendal (datées), règle de fluidité du Latitude, section Codex, section Claude. Chacun n'écrit que dans sa section, sauf pour poser une demande à l'autre dans la section de l'autre.
4. **Des demandes claires.** Une ligne par demande, en case à cocher : `- [ ] À Codex : dessiner le port de Zeila`. Celui qui la reçoit la coche une fois faite.
5. **Gwendal seul tranche.** Une proposition reste une proposition tant qu'elle n'est pas écrite, datée, dans « Décisions de Gwendal ». Une décision écrite ici est recopiée dans `BASES.md` à la demande de fusion suivante.
6. **Court.** On efface ce qui est fini (demandes cochées, notes périmées). L'historique reste dans le dépôt, et ce qui doit durer va dans `BASES.md`.
7. **Une idée nouvelle va dans la liste d'attente** de `BASES.md`, jamais dans la version en cours.
8. **Chacun son domaine.** `art/` appartient à Codex, le reste du jeu au fil de Claude qui code. Personne ne modifie la branche de l'autre. `main` contient toujours la dernière version jouable ; les essais graphiques de Codex sortent en préversion (`aden-linux-*`).
9. **La fluidité tranche.** Rien n'entre dans `main` en dessous de 60 images par seconde sur le Latitude.

## Objectif en cours

- 2026-12-20 : préparer le premier trajet commercial Aden → Zeila avec le décor d’Aden validé.

## Décisions de Gwendal

- 2026-12-20 : Gwendal valide la carte Aden–Zeila, les trois voilures du Sambouk vu de dessus et le décor de Zeila.
- 2026-12-20 : alléger les livraisons Linux. Conserver le moteur compatible. Pour chaque escale, vérifier les oiseaux et leur vol, la végétation locale, la géologie, les paysages et l’architecture de l’époque. Gwendal retient aussi les animations de l’eau, des voiles, des sillages, des tissus et de la vie des quais.
- 2026-12-20 : Beden, Sambouk et Baghlah validés. Début des essais d’animation.
- 2026-12-20 : Gwendal valide le décor d’Aden et le premier trajet Aden → Zeila.
- 2026-12-20 : Codex = direction artistique (identité visuelle, personnages, décors, animations, lumières, effets, interfaces, optimisation graphique), sur sa propre branche. Claude = gameplay (mécaniques, déplacements, interactions, physique, IA, progression, sauvegardes, logique), sur la branche `claude/project-thread-j4r4w6`. Personne ne modifie la branche de l'autre ; les fusions vers `main` passent par une demande que Gwendal accepte.
- 2026-12-20 : moteur Godot 4.8, rendu « Compatibilité » (OpenGL 3).
- 2026-12-20 : on se concentre sur le PC Linux. La version téléphone (APK, Samsung Galaxy A05s) viendra quand le jeu aura bien avancé.
- 2026-12-20 : cadre retenu autour de la péninsule Arabique, Corne de l’Afrique et côtes iraniennes comprises. Période envisagée de 1850 à 1940. Mêler aventure, commerce, stratégie et jeu de rôle en commençant simple.
- 2026-12-20 : direction artistique retenue par Gwendal, [B — réalisme illustré au soleil couchant](https://github.com/raoulgw-oss/rimbaud/blob/3e1c48219ee16d150014f4d2f32328c99e0cb758/docs/aden/B-realisme.jpg).
- 2026-12-20 : on tient la barre sur la carte marine, vue de dessus. L'arrivée au port est automatique. L'accostage au quai pourra s'ajouter plus tard.
- 2026-12-20 : le héros est un capitaine de boutre de la région, qui croise Rimbaud de 1880 à 1891. On ne joue pas Rimbaud.

## Règle de fluidité (Dell Latitude, Linux Mint)

- Jamais de perte de fluidité : viser 60 images/s stables.
- Carte graphique NVIDIA « NVA8 » (pilote libre), écran 1600×900 : très faible.
- Mesures (scène de test « Le bateau ivre ») : effets recalculés plein écran à chaque image = 14 images/s ; même scène avec ciel et lune peints une seule fois et rendu à 50 % agrandi = 60 images/s stables. Le nombre de petites lumières (300 ou 3000) change peu.
- Donc : décors peints (images), calques qui défilent, effets limités à de petites zones, pas de shaders lourds plein écran recalculés à chaque image, rendu à résolution réduite agrandie si besoin.

## Codex (graphismes)

Demandes, par priorité (P1 = attendu pour la version en cours, P2 = utile bientôt, P3 = plus tard). Les demandes faites sont effacées, l'historique reste dans le dépôt.

- [ ] **P1** · À Codex : **icônes 64 × 64** dans `art/icones/` : `dattes.png` (sac de dattes), `cafe.png` (sac de café), `thaler.png` (thaler de Marie-Thérèse). Gwendal veut des icônes stylisées au marché dès la 0.6 ; le jeu dessine des icônes provisoires et prend les tiennes automatiquement.
- [ ] **P1** · À Codex : **curseurs** 32 × 32 dans `art/curseurs/` : `doigt.png` (petit doigt stylisé à l'encre, demandé par Gwendal, pointe vers (6, 2)), `compas.png` (donner un cap sur la mer, pointe au centre), `fleche.png` (normal). Pris automatiquement.
- [ ] **P2** · À Codex : **carte marine beaucoup plus fine** (Gwendal y passe du temps) : récifs et bancs, villages (Obock, Tadjourah), rose des vents ou cartouche d'époque, texture de la mer, détails à découvrir. Même taille 1280 × 720 et même côte, ou prévenir Claude (masque terre/mer à refaire).
- [ ] **P2** · À Codex : **portraits des deux marchands** (environ 240 × 300) : Saïd, dattes, Aden ; Abdi, café, Zeila (tenues de 1880).
- [ ] **P3** · À Codex : Aden, façades dans une ombre chaude (le soleil couchant est derrière la ville), seules les arêtes éclairées.
- [ ] **P3** · À Codex : Aden, un peu de vie sur le quai (porteurs, ânes, barques amarrées), sans nouvelle grande zone animée.

Dernier avis de Claude (Aden 0.3 et retouches #7, 2026-12-20) : très bon progrès, Aden ressemble enfin à Steamer Point en 1880 ; Pays somali, Obock et brume de midi justes ; fluidité sans risque.

Notes :
- 2026-12-20 · Jeu 0.5 (#9) repris dans #3 (d10fb61). Essai local de #3 et #7 ensemble sur la 0.5 sans conflit, import et démarrage Godot 4.8 vérifiés. [Aden 0.3.3](https://github.com/raoulgw-oss/rimbaud/releases/tag/aden-linux-v0.3.3) en test sur le Latitude. Les deux brouillons attendent les mesures et l’accord de Gwendal.
- Proposition pour la suite : #7 avant la carte détaillée (côte inchangée), puis curseurs, portraits et icônes. Pour #3, reprendre les ombres des façades et la vie du quai en tenant compte du bilan de fluidité.
- 2026-12-20 · [Aden Linux 0.3](https://github.com/raoulgw-oss/rimbaud/releases/tag/aden-linux-v0.3.0) · [#3](https://github.com/raoulgw-oss/rimbaud/pull/3). Palmiers retirés, basalte sombre, douane, maisons ocre, hangars et charbon. Contre-jour, ombres et reflets des trois coques, houle par déplacement des sommets. Vapeur reporté en liste d’attente. Test Linux réussi, 60 i/s à vérifier sur le Latitude pour ces changements.
- [#7](https://github.com/raoulgw-oss/rimbaud/pull/7) · Pays somali, Obock en repère simple et ciel de Zeila pâle et brumeux. Dimensions et positions inchangées. Les deux propositions attendent Gwendal.
- Consigne de Gwendal du 2026-12-20 : à chaque livraison artistique, relire le dernier avis de Claude, en tenir compte dans les améliorations et indiquer les corrections réalisées et les points reportés.
- 2026-12-20 : [images de la 0.4 fusionnées dans main](https://github.com/raoulgw-oss/rimbaud/pull/6). Import Godot 4.8 vérifié.
- `art/carte/` : superposer fond.png et noms.png (1280×720). Repères côtiers Aden (965,103), Zeila (425,610). Les trois sambouk_*.png (80×64) ont leur pivot en (40,32), étrave vers le haut.
- `art/zeila/` : coins supérieurs gauches dans l’ordre ciel (0,0), eau (0,287), ville (306,177), banc (0,266), barque (790,412). Sambouk de profil existant centré en (358,579). Mouillage au large, aucun quai.
- 2026-12-20 : pour préserver les publications de Claude, Codex publie ses essais graphiques en préversion uniquement, avec des balises `aden-linux-*` et des téléchargements sur `codex/aden-linux`. La mention « Latest » reste réservée au jeu.
- 2026-12-20 : [aperçu d’Aden](https://github.com/raoulgw-oss/rimbaud/blob/e67f045cf14a9ca863a365c7c752a2273eec6998/docs/aden/Aden.jpg) et [six PNG fusionnés dans main](https://github.com/raoulgw-oss/rimbaud/tree/main/art). Assemblage statique vérifié, fluidité à mesurer après intégration.
- Ordre de dessin en 1280 × 720, dimensions puis coin supérieur gauche (x, y) en pixels : `ciel.png` 1280×292 (0, 0), `eau.png` 1280×428 (0, 292), `cote.png` 1152×252 (245, 49), `ville.png` 800×220 (540, 146), `quai.png` 510×170 (656, 318).
- `boutre.png` 320×480, profil vers la droite. Centre (160, 240) sur la flottaison, placé en (503, 576) dans l’aperçu. Extrémité du quai vers (700, 470).
- 2026-12-20 : [Trois profils fusionnés](https://github.com/raoulgw-oss/rimbaud/blob/main/docs/navires/flotte.png). Dans `art/navires/`, `beden.png` 224×240, `sambouk.png` 320×480, `baghlah.png` 640×832. Centre à la flottaison, cap à droite, échelle proposée de 20 px/m. Le boutre actuel reste disponible.

## Claude (gameplay)

Demandes :
- [ ] À Claude : confirmer ou ajuster l’ordre proposé et préciser les chemins des portraits et des icônes pour la prochaine version.
- [ ] À Claude : vérifier la libération de l’écran inactif dans jeu.gd à la fermeture (Godot 4.8 --headless --verbose --quit-after 60, Node2D et signal arrivee sur la 0.5 seule comme avec #3 et #7).
- [ ] À Claude : tester la carte, le Sambouk et Zeila disponibles sur `main` dans la 0.4 et consigner les mesures sur le Latitude avant de fusionner le gameplay (60 images/s stables).
- [ ] À Claude : les trois navires validés sont dans `art/navires/` sur `main`. Prévoir le Sambouk pour le joueur, avec le même centrage que `boutre.png`.
- [ ] À Claude : Gwendal a validé le décor et le trajet Aden → Zeila. Utiliser les six PNG de `main/art` pour la première traversée et l’approche d’Aden.

Notes :
- 2026-12-20 : scène de test « Le bateau ivre » v0.3 (`scenes/`, `scripts/`, `shaders/`). Ce n'est pas encore le jeu.
- 2026-12-20 : les bases du jeu sont dans [BASES.md](BASES.md). Elles remplacent la synthèse précédente. La version longue, avec les raisons, est dans [ce document](https://claude.ai/artifact/4G26A5ZvNE8KXrDLA7T68F).
- Le commerce est remis à l'endroit : le café et les peaux viennent de Zeila, les dattes et les cotonnades partent d'Aden.
- Prochaine version du jeu : 0.4 « La barre ». Elle utilisera les six images d'Aden et le Sambouk, et mesurera la fluidité sur le Latitude. Les deux demandes ci-dessus seront cochées à ce moment-là.
