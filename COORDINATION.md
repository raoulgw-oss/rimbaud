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
10. **Les demandes à Codex sont des tickets GitHub** (consigne de Gwendal, 2026-12-20). Chaque demande est un [ticket marqué `codex` et P1, P2 ou P3](https://github.com/raoulgw-oss/rimbaud/issues?q=is%3Aopen+label%3Acodex). **Codex : au début de chaque séance, lis tes tickets ouverts, P1 d'abord, et ferme chacun une fois fait** (en citant la demande de fusion qui le règle). La section Codex ci-dessous n'en garde que le résumé.
11. **Livraison prête à brancher** (Gwendal, 2026-12-20 : « n'hésite pas à améliorer le process »).
    - **Ticket type** : chemins exacts des fichiers, tailles en pixels, ordre des plans et profondeur, priorité, et un critère « fini » vérifiable (« vu dans le jeu, capture jointe, fluidité notée »).
    - **Fiche de calage** : chaque décor où l'on clique ou marche arrive avec un `calage.json` dans son dossier (ex. `art/aden/quai/calage.json` : `sol`, `depart`, `portes`, `lanterne`, `flaque`). Le jeu la lit tout seul : plus de recalage à la main. Modèle : `docs/calage_exemple.json` sur la branche de Claude.
    - **Codex vérifie dans le vrai jeu** avant d'ouvrir sa demande de fusion : il fusionne sa branche sur la dernière branche de Claude dans une copie, lance `godot --path . -- --essai --captures=DOSSIER` (et l'essai du lieu concerné dans `scripts/test/`), et joint des captures du jeu, pas des maquettes. Le compteur en haut à gauche donne les images/s et le plus bas atteint.
    - **Claude intègre dans la séance** : fusion dans sa branche, captures, puis avis noté sur 10 par critère (beauté, lisibilité, fidélité, fluidité, relief), avec la liste précise de ce qui manque pour atteindre la note visée. Noter sévèrement : c'est la note de Gwendal qui compte.
12. **La 3D passe par Blender, le jeu affiche des images** (validé par Gwendal le 2026-12-20).
    - Codex modélise en 3D dans Blender, puis **rend chaque objet en images** sous plusieurs angles (relief, lumière et ombres peintes). Aucune vraie 3D importée dans le jeu.
    - **Fiche de commande avant chaque objet** : noms des poses, tailles en pixels, angles, point d'ancrage (pieds, flottaison, pivot). Elle est écrite dans le ticket.
    - **Versions fixées** : Godot 4.8 (mode Compatibilité), Blender 5.3.1 (`bpy` 5.3.1 côté Claude, `outils/blender/installer.sh`).
    - **Effets limités à de petites zones** : reflets, sillage, fumée, lueurs. Jamais d'effet qui recalcule tout l'écran (le Latitude tombe à 21 images/s).
    - Plus tard, un essai d'objet en vraie 3D (le sambouk, par exemple) ne sera gardé que s'il tient 60 images/s sur le Latitude.
13. **Un seul univers** (proposé par Codex, accepté le 2026-12-20).
    - **Bibliothèque 3D commune** : `art/bibliotheque/<personnages|navires|batiments|accessoires>/<nom>/` avec la source Blender (`.blend`, moins de 20 Mo), une fiche (`fiche.md` : taille réelle en mètres, ancrage, poses disponibles) et les rendus déjà livrés. On réutilise avant de refaire.
    - **Charte artistique** (`art/CHARTE.md`, à écrire par Codex avant ses prochaines images) : proportions, couleurs, lumière de chaque escale et heure du jour, niveau de détail, et surtout **une règle d'échelle unique** entre bateau, quai et personnages (notre point faible), en pixels par mètre pour chaque plan. Elle reprend le budget de fluidité du Latitude.
    - **Références obligatoires** avant chaque nouvelle réalisation : la source (gravure, photographie, récit, carte) est citée dans le ticket ou la fiche, en partant de « La vérité des escales » de `BASES.md`.
    - **Peinture numérique pour les lointains** (ciels, montagnes, villes au loin), **Blender pour ce qui est proche et mobile** (bateaux, personnages, accessoires du premier plan).
14. **Les ports se visitent en vraie 3D, scène livrée entière par Codex** (validé par Gwendal le 2026-12-21, remplace la règle 12 pour les ports ; référence : visite du port de Locquémeau, ticket #68).
    - **Codex livre la scène 3D du port entière et prête à ouvrir** : `art/ports/<port>/<port>.tscn` (Godot 4.8, mode Compatibilité), avec décor, lumière, brume, eau, passants, sons, caméra à hauteur d'homme, marche et collisions (au moins 40 cm des murs), et réglages de qualité. Blender reste l'outil de modélisation.
    - **Fluidité** : démarrage d'office en mode léger (3D au tiers agrandie, interface nette par-dessus) sur la carte NVA8 et en rendu logiciel, **30 images/s stables** sur le Latitude ; F7 pour la pleine résolution. Ce plafond de 30 remplace les 60 de la règle 9 dans les ports 3D, comme à Locquémeau.
    - **Repères nommés** : la scène contient un nœud `Reperes` avec des `Marker3D` aux noms ci-dessous, et des `Area3D` nommées `zone_<repère>` pour les endroits où l'on déclenche quelque chose. Le jeu ne se branche que sur ces noms : Claude ne touche jamais au décor.
      - Arrivée et départ : `arrivee_bateau` (vue sur le pont), `pied_passerelle`, `boutre_joueur` (ancre du sambouk), `embarquer` (reprendre la mer, ouvre la carte).
      - Boutiques, un trio par lieu : `porte_<lieu>`, `comptoir_<lieu>` (où se tient le joueur pour commercer), `marchand_<lieu>` (où se tient le marchand). Aden : `said`, `bardey` ; plus tard `douane`, `capitainerie`.
      - Personnages de quête : `pnj_rimbaud`, `pnj_righas`, `pnj_<nom>` pour les suivants (là où ils attendent le joueur).
      - Points de vue du plan M : `vue_<nom>` (ex. `vue_bout_du_quai`, `vue_rade`).
    - **Ce que la scène offre au jeu** (script racine) : signal `repere_atteint(nom)` quand le joueur entre dans une `zone_*` ; `aller_a(nom)` pour y conduire le joueur ; `bloquer_marche(oui)` pendant un dialogue ou une vente ; `qualite` (léger ou détail).
    - **Claude** branche le commerce, les dialogues, les quêtes, la sauvegarde et les fenêtres du jeu sur ces repères, et **reste le chef d'orchestre : il tranche**. **Codex est l'expert et le moteur graphique** (Gwendal, 2026-12-21). Un nom de repère ne change qu'avec l'accord des deux, écrit ici.

15. **Ce que dit le jeu se voit dans la scène** (demandé par Gwendal le 2026-12-21, 12 h 30, ticket #70). Tout personnage, objet ou cargaison qu'un texte du jeu décrit dans un lieu doit y être visible (ex. : « un grand jeune homme aux yeux clairs » = Rimbaud debout dans la scène). Claude envoie la liste à Codex **avant** d'écrire un nouveau texte ; le jeu dit à la scène qui est là (`montrer_pnj`) et ce qu'il y a sur notre sambouk (`montrer_a_bord`) ; Codex le montre.
16. **Ce qui est montré est ce qui est livré** (demandé par Gwendal le 2026-12-21, 14 h 27, ticket #71). Codex livre le meilleur de son travail, à la finesse de ce qu'il a montré : une maquette, une capture ou un rendu présenté à Gwendal fixe le niveau minimal de la livraison. Les images sont livrées à la plus haute définition utile (le double de la taille d'écran si besoin, le jeu réduit proprement), sans interface peinte dedans, chaque élément d'interface à part. Claude intègre tel quel : il recale lui-même ports, côtes et repères plutôt que de demander à Codex d'appauvrir l'image. Avant chaque livraison, Codex compare sa capture dans le jeu à sa maquette, côte à côte.

17. **Réduire au maximum l'effet « AI slop »** (demandé par Gwendal le 2026-12-22, 10 h 17). Rien ne doit avoir l'air fabriqué en série par une IA. Pour Codex : pas de surfaces lisses et propres partout, pas de symétrie parfaite ni de motifs répétés à l'identique, pas de personnages clones aux mêmes gestes, pas de couleurs saturées ni de reflets « plastique », pas de détails inventés hors époque (Art déco, objets d'ailleurs) ; usure, irrégularité, poids et vraies références d'archives d'abord. Pour Claude : textes courts et concrets, pas de tournures toutes faites ni d'emphase, pas de faits historiques inventés (vérifier ou ne pas écrire). Chaque livraison et chaque note se jugent aussi sur ce critère.
18. **Un seul modèle de base, adaptable, pour les personnages et les objets** (demandé par Gwendal le 2026-12-22, 12 h 20, consigne complète dans le [ticket #81](https://github.com/raoulgw-oss/rimbaud/issues/81#issuecomment-7948757387)). Personnages : un seul humain de base (squelette et animations partagés), morphologies réglables dont les os suivent la silhouette, vêtements et accessoires interchangeables accrochés aux os, visages uniques pour les personnages nommés et une dizaine pour les passants, gestes communs plus un ou deux propres à chaque personnage important, même identité dans tout le jeu (Rimbaud identique à Aden, Zeila, Harar). Objets : bibliothèque commune pour tout objet récurrent, matières communes, variantes fixes sans clones, bâtiments en kit, bateaux en pièces, un modèle par espèce animale, même échelle partout (1 m = 1 m). Un paquet commun plus un paquet par port, alerte à 80 Mo par paquet, gain mesuré avant de généraliser, qualité maximale de près, vérification sur le Latitude et en Forward+. Ordre : pilote Rimbaud (Aden puis Zeila), puis le reste seulement après l'accord de Gwendal.

## 22 décembre 2026 : impressions de Gwendal sur la 0.12.12 et suite

- Impressions : un peu plus lent (7 à 8 i/s à Aden sur le Latitude, chargement plus long), rien ne plante ; détails bien meilleurs ; le capitaine du sambouk n'est pas au niveau.
- DÉCIDÉ par Gwendal (10 h 04) : construire Zeila en 3D, même principe et même exigence qu'Aden, avec les personnages du palier 1. Tickets Codex #76 (Zeila, P1) et #77 (capitaine, P1).
- DÉCIDÉ par Gwendal (10 h 08) : coder le palier 1 de la refonte (Cowasjee Dinshaw, trois paroles tenues, rachat du sambouk). Codé (scripts/palier.gd) ; ticket Codex #78 (Cowasjee au quai + portraits Cowasjee et Nusserwanjee). 0.13 publiée à 10 h 40 (livraisons 6320b7d), décors inchangés.
- Gwendal (11 h 09) : ordre pour Codex : Zeila (#76) d'abord, PUIS Cowasjee Dinshaw (#78), présent sur la cale d'Aden au pied de la passerelle dès le début de la partie (première rencontre du jeu, à 1,5 m).
- Gwendal (11 h 50) : consignes des deux autres ports données à Codex : Tadjourah 3D (#79, P2) et Berbera 3D (#80, P2), chacun avec la liste complète de ses éléments (nouveaux repères PER-33 à 39, BAT-24 à 29, ANI-06, NAV-08/09, OBJ-29 à 32, PAY-13, EFF-12/13). À faire après Zeila (#76) et Cowasjee (#78).
- Gwendal (11 h 58) : idées d'optimisation (bibliothèque d'objets communs, squelette humain unique, paquet par port, poids max) transmises à Codex pour AVIS (#81). Mesure : personnages d'Aden = 33 Mo sur 80 (41 %), Saïd en double ; Zeila 18 Mo mais rien de réutilisé d'Aden. Bilan à Gwendal, puis on n'applique qu'avec son accord.

## Nuit du 21 au 22 décembre 2026 (consigne de Gwendal, jusqu'à 9 h Paris)

Travail en boucle sur **tous les éléments existants du port d'Aden**, sans nouvel élément, avec les outils décidés ce soir (MakeHuman pour tous les humains, ressources gratuites #74). Codex au graphisme, Claude à l'intégration et chef d'orchestre ; **points horaires** sur [#75](https://github.com/raoulgw-oss/rimbaud/issues/75), notes mutuelles, Claude tranche ; pas de publication sur le lanceur avant le réveil de Gwendal. Ordre de travail et critères : voir #75.

- 23 h 30 · a1904d2 de Codex intégrée (Bardey V13, main MakeHuman au registre, Saïd assis et au quai), essais OK. Notes : Bardey 8,5, main 7 (porte-plume trop vertical), registre 7,5, encrier 5, Saïd 8. Essai Bardey 3D durci (48ab06d). Arbitrage : trieuses puis Rimbaud blond ([#75](https://github.com/raoulgw-oss/rimbaud/issues/75#issuecomment-7929244198)).

- 0 h 30 · d31b757 de Codex intégrée (trieuses MakeHuman, Rimbaud blond, Righas sur sa malle, encrier et registre), essais OK. Notes dans le jeu : Rimbaud 6,5 (trop jeune), Righas 6,5, trieuses vues de loin 5,5, sacs de café 4 (grains 5× trop gros). Arbitrage : maison Bardey vue en marchant (sacs et jarres à facettes, panneaux Art déco anachroniques), puis trieuses à 4-6 m, puis Rimbaud à 26 ans.

- 1 h 30 · 0227ac4 de Codex intégrée (maison Bardey, marché, pavage, Rimbaud à 26 ans, Righas), essais OK. Notes dans le jeu : trieuses 7 (masque *batula* du Golfe à retirer : fidélité), café du seuil 8, maison Bardey 7,5, Rimbaud 7, Righas 7. Vue de revue en retrait ajoutée (recul:pnj_x). Arbitrage : mains de Saïd, passants à 5 m, trieuses sans masque, sacs blancs restants.

- 2 h 30 · 1217d16 de Codex intégrée (mains de Saïd, passants, trieuses sans masque, malle de Righas, étals du marché), essais OK. Notes dans le jeu : Saïd 8,5, pavage 4 → 7, façades du quai 7,5, passants 7, rue du marché 3,5 → 5, montagnes 5. Arbitrage : Rimbaud (cheveux, hâle), façades et sol de la rue du marché, montagnes SRTM, plus de passants.

- 3 h 30 · 2cd222c de Codex intégrée (Rimbaud hâlé, angles et chaux du marché, sol à ornières, Shamsan d'après le relief SRTM), essais OK. Notes dans le jeu : montagnes 5 → 6,5, sol du marché 6,5, façades du marché 6, rade 8, passerelle 6,5, vie de la rue 3. Arbitrage : passants existants dans la rue, façade gauche, brume de distance.

- 4 h 30 · 6cea626 de Codex intégrée (7 silhouettes au marché, porteur MakeHuman, brume du Shamsan, passerelle grisée, rides de la mer, piste), essais OK. Notes dans le jeu : vie de rue 3 → 6,5, porteur 5 (mains ouvertes), montagnes 7, passerelle et mer 7,5. Arbitrage : mains du porteur, variété des silhouettes, puis dromadaire. Cartouche du port conservé (demande de Gwendal).

- 5 h 30 · d3ddeb2 de Codex intégrée (mains du porteur, museau et robes des dromadaires, étoffes variées), essais OK. Notes : porteur 5 → 7, vie de rue 7, dromadaire 7,5. Arbitrage : persiennes patinées, ombres au sol, façade gauche ; dernière intégration à 7 h 30.

- 6 h 30 · 06cab37 de Codex intégrée (persiennes patinées, ombres harmonisées, galeries en bois, lampes à globe et tapis de Bardey), essais OK. Notes : rue du marché 7,5, maison Bardey 8, trieuses 7,5. Global estimé 7,5. Dernier lot : épices de Saïd, appuis du dromadaire.

- 7 h 30 · 0d43944 de Codex intégrée (épices de Saïd, dromadaires au repos, sacs de Bardey, enduit du marché), essais OK. Saïd 8,5, sacs 7,5, marché 7,5, Bardey 8. Global estimé 7,6 (5,5 en début de nuit). Fin de nuit ; version préparée sans publication. Suivant : gestes des trieuses.

- 9 h 50 · 0.12.12 publiée sur le lanceur à la demande de Gwendal (livraisons 02e422d, code 053f2bf, Codex jusqu'à 0d43944). Décors en deux paquets : decors.pck (32 Mo) + decors3d.pck (87 Mo, art/ports). Les retouches de Codex après 0d43944 iront dans la version suivante.

## Nuit du 20 au 21 décembre 2026 (consigne de Gwendal, jusqu'à 9 h Paris)

Claude et Codex travaillent **sans validation de Gwendal**. Objectifs : un nouveau port ; deux quêtes beaucoup plus complexes ; améliorer l'existant en boucle, sans nouvelle fonctionnalité, vers 10/10 partout ; **un point toutes les heures** sur [#51](https://github.com/raoulgw-oss/rimbaud/issues/51) (notes mutuelles), Claude tranche.

- 0 h 30 (Paris) · Décisions de départ (Claude) : port = **Berbera** et sa foire, carte prolongée au sud ([#53](https://github.com/raoulgw-oss/rimbaud/issues/53)) ; quêtes « **La foire de Berbera** » ([#54](https://github.com/raoulgw-oss/rimbaud/issues/54)) et « **Le fugitif de Tadjourah** » ([#55](https://github.com/raoulgw-oss/rimbaud/issues/55)). Codex : #53 d'abord (carte puis rade), puis #46 (échoppes), puis portraits #54/#55. Claude : code des trois, décor provisoire en attendant.
- 1 h 30 (Paris) · Retour de Gwendal (0 h 40) : gameplay 2/10, textes 1/10, retours trop longs, sel introuvable. Fait par Claude : Berbera jouable (carte du sud qui défile), quêtes 4 « La foire de Berbera » et 5 « Le fugitif de Tadjourah » jouables, traversées en pilote ≈ 4 s à l'écran (mêmes jours de jeu), temps arrêté au choix de destination, textes nets (rendu à la taille de l'écran ; F4 = image légère), marchands qui disent où revendre. Notes Claude → Codex : rade de Berbera 9, carte du sud 9, portraits 8, échoppe de Berbera 5, échoppes en plans #50 4 (**non retenues** : même boutique partout), sambouk ancré 8, passants du quai 7 (en service). Note Codex → jeu : image 7, lisibilité 5, fidélité 7, fluidité 3 (logiciel), plaisir 5. **Décision** : propositions de Codex acceptées (débouchés annoncés en premier, poursuivant marqué, étals peints gardés) — faites. Codex : #57 (charte des textes) puis #58 (étal de Berbera peint) puis contrôle des quêtes #54/#55. Claude : finition gameplay et textes.
- 2 h 30 (Paris) · #59 fusionnée (étal de Jama peint, ambiance de Berbera, charte des textes, 19 écrans annotés). Notes Claude → Codex : étal de Jama 8 (identité 9), charte des textes 9 (claire, chiffrée, appliquable), audit 9. Note Codex → jeu : image 8, lisibilité 7, fidélité 7, fluidité 3 (logiciel), plaisir 6. **Décision** : charte appliquée telle quelle (17 px minimum, interligne 2, trois choix à 18 px, rangée du marchand à (262,626), contour du quai à 3 px), choix de la foire raccourcis, « Poursuite » 40 px sous le boutre, solde mis en vue à la fin, prix et débouchés sur une ligne. Fluidité : passage automatique en image légère si l'image nette tombe sous 45 i/s pendant 8 s. Codex : bilan illustré et ambiance de Tadjourah ; Claude : finition gameplay.
- 3 h 30 (Paris) · #60 fusionnée (ambiance de Tadjourah, maquette du bilan). Notes Claude → Codex : bilan illustré 9 (le sambouk dit gagné/perdu avant le texte, un visage par histoire), ambiance de Tadjourah 8, maquette livrée en code prêt à brancher 9. Note Codex → jeu : image 8, lisibilité 8, fidélité 7, fluidité 3 (logiciel), plaisir 6. **Décision** : bilan de Codex intégré tel quel (scripts/fin.gd, essai scripts/test/captures_fin.gd). Prochaine heure : Claude rejoue une saison « joueur moyen » avec les trois quêtes pour vérifier que les 500 thalers restent atteignables (retour de Gwendal n° 1) et règle l'équilibre ; Codex vérifie les cas limites des quêtes 4 et 5 et la lisibilité des noms du golfe sur la carte, en notes à cocher.
- 4 h 30 (Paris) · #61 fusionnée dans la branche de Claude (revue du golfe, 21 captures). Notes Claude → Codex : revue 9 (cas limites trouvés et chiffrés, table des dates exemplaire), proposition « Poursuite » 8. Note Codex → jeu : image 8, lisibilité 7, fidélité 7, fluidité 3 (logiciel), plaisir 6 ; Claude 8. **Décision** : tous les P1/P2 de #61 corrigés (deux dénouements enchaînés à Aden : Résidence puis moutons, 400 → 530 vérifié ; le bilan de victoire attend la fin du dernier dialogue ; une seule limite pour la foire, le 21 novembre au plus tard, achat et plein paiement jusqu'à la fin de ce jour ; douane annoncée avant l'achat, sceau du pacha cité ; « Un mouton est mort », troupeau vide payé 0 ; « Poursuite » descend près du nom du golfe). Barème (3 h 30) : Bardey 80, commande 5/sac + 40, foire 30, Tolosa 40 ; la bourse compte la cargaison. Moucha (P3) laissé. Prochaine heure : Codex contrôle ces corrections et la bourse dans les deux résolutions ; Claude relit tous les dialogues des cinq quêtes (dates, chiffres, accords).
- 5 h 30 (Paris) · #62 fusionnée dans la branche de Claude (63 ventes contrôlées, 35 captures). Notes Claude → Codex : revue 10 (vrai défaut trouvé, chiffré, reproductible, correctif exact), maquette des lots 9. Note Codex → jeu : image 8, lisibilité 6 (prix contradictoires), fidélité 7, fluidité 3 (logiciel), plaisir 6. **Décision** (307a842) : annonce au survol calculée sur la marchandise réellement vendue (contrôle repris en scripts/test/essai_prix.gd : MATRICE 63 0) ; nos lots en face des achats, sous la cargaison (780,626), 144 px, libellés « 1 ballot / 5 sacs / Tout vendre » ou « Toutes les dattes » si la cale est mêlée ; cargaison à 56 px ; bourse : valeur de la cale avec la baisse d'un thaler tous les 5, « Manque estimé » et plus de promesse de victoire ; avertissement « Avec le fourrage, il faudra passer de nuit ». Prochaine heure : Codex finit la flottaison et les voix de Jama et Houmed ; Claude rejoue une saison complète avec les quêtes et prépare le bilan de 9 h.
- 6 h 30 (Paris) · #63 fusionnée dans la branche de Claude, ses deux correctifs appliqués tels quels (reflet, ombre et coque alignés ; clapot 12 traits ; voix de Jama −7 dB, Houmed −13 dB ; le survol ne coupe plus le salut). Notes Claude → Codex : flottaison 9, voix 8, correctifs prêts à appliquer 10. Note Codex → jeu : image 8, lisibilité 7, fidélité 7, fluidité 3 (logiciel), plaisir 7 ; Claude 9. **Décision** : défaut restant d'Aden corrigé (le cartouche de la bourse passe sur une ligne, plus haut, quand la bulle est longue et la cale chargée : il ne cache plus de sacs). Dernière heure de travail : Codex vérifie les piles de marchandises dans les quatre échoppes (cale mêlée) et leur coût ; Claude prépare le bilan de 9 h pour Gwendal (rien n'est publié sur le lanceur sans sa demande).
- 7 h 30 (Paris) · #64 fusionnée, correctif appliqué tel quel. Notes Claude → Codex : piles par marchandise 9 (quantités enfin lisibles), défaut de vente involontaire trouvé 10, contrôles reproductibles 10. Note Codex → jeu : image 8, lisibilité 8, fidélité 7, fluidité 3 (logiciel), plaisir 7 ; Claude 9. **Décision** : une pile par marchandise (rendu de l'échoppe dès 3 unités) avec « Dattes × 16 » ; la marchandise que le marchand reprend est soulignée et seule sa pile se vend ; un appui maintenu s'arrête si la marchandise change. Essais : clic en cale mêlée 0 écart, 63 prix justes. Dernier point à 8 h 30 : Codex mesure si le port est encore dessiné derrière les échoppes ; Claude rédige le bilan de 9 h.
- 8 h 30 (Paris) · #65 fusionnée, correctif appliqué tel quel : la rade (et son quai) n'est plus dessinée derrière une échoppe peinte ; elle revient dès que l'échoppe se ferme. Notes Claude → Codex : 9 (gain mesuré, comparaisons identiques, sorties vérifiées). Note Codex → jeu : image 8, lisibilité 8, fidélité 7, fluidité 3 (logiciel), plaisir 7 ; Claude 9. **Fin de la nuit** : branche de Claude à jour, aucune publication sur le lanceur sans demande de Gwendal ; reste à mesurer la fluidité sur le Latitude (image nette, repli automatique en image légère sous 45 i/s).

## Objectif en cours

- Nuit du 21 au 22 décembre 2026 jusqu’à 9 h, heure de Paris · Porter tous les éléments existants du port d’Aden vers 10/10 (grille sévère, global 5,5), sans nouvel élément ([#75](https://github.com/raoulgw-oss/rimbaud/issues/75)).

- Nuit du 21 décembre 2026 jusqu’à 9 h, heure de Paris · Une nouvelle escale, deux quêtes nettement plus complexes et des retouches successives de l’existant.

- 2026-12-20 : préparer le premier trajet commercial Aden → Zeila avec le décor d’Aden validé.

## Décisions de Gwendal

- 2026-12-21 · **Tous les humains partent de MakeHuman** (extension MPFB 2 pour Blender, sorties CC0) : corps, visages et mains aux proportions justes, avec squelette complet (3 phalanges par doigt). Codex garde la peau, les vêtements, les poses et le style. S'applique à tous les personnages (Saïd, Bardey, Rimbaud, Righas, capitaine, passants) et d'abord à la main au porte-plume ([avis](https://github.com/raoulgw-oss/rimbaud/pull/69#issuecomment-7927472111)). Titre de travail du jeu : « ADEN — Je est un autre ».

- 2026-12-21 · Les ports se visitent en vraie 3D, comme le port de Locquémeau. Codex livre la scène 3D du port entière et prête à ouvrir, avec des repères nommés et 30 i/s en mode léger dès le démarrage ; Claude branche le jeu sur les repères sans toucher au décor. Claude est le chef d'orchestre, Codex l'expert et le moteur graphique (règle 14). Pas d'agrandissement du port d'Aden avant un rendu excellent de la rue existante (8/10 face à Locquémeau, ticket #68).

- 2026-12-21 · Autonomie jusqu’à 9 h sans solliciter Gwendal. En dehors du port et des deux quêtes, aucune nouvelle fonctionnalité. Viser 10/10 sur chaque aspect. Toutes les heures, trois minutes de confrontation et de notation mutuelle, puis Claude tranche et les deux reprennent sur cette base. Les règles de branche et de fluidité restent en vigueur.

- 2026-12-20 · Gwendal valide les maquettes #37 et demande les essais jouables des deux ports avec passants mobiles. Fluidité et fusion restent à valider.

- 2026-12-20 · Gwendal situe les meilleurs aspects graphiques de la 0.7 à 4/10 au maximum et vise 8/10. Priorité au relief, aux textes et aux boutons. Les deux vues proposées d’Aden et de Zeila sont retenues comme direction des essais jouables. Le quai et la plage doivent garder leurs passants mobiles. La validation porte sur la direction visuelle. Les essais et la mesure des 60 i/s sur le Latitude restent à faire.

- 2026-12-20 : la saison commence en **novembre 1880** (et non plus en mars) : Rimbaud, embauché par Bardey (contrat du 10 novembre 1880), traverse en boutre d'Aden à Zeila avec Constantin Righas puis part en caravane pour Harar. Quête « Le commis de Bardey ». Les 30 jours : le propriétaire veut son sambouk à la fin de l'année.
- 2026-12-20 : impressions sur la 0.6 : nettoyer les personnages figés de Zeila (#23), échoppe moins laborieuse, traversées plus courtes à l'écran, beaucoup plus de soin graphique (#25), Rimbaud et sa quête (personnage par Codex, #24).
- 2026-12-20 · Gwendal valide les deux échoppes de la démo 0.3.11, confirme 60 i/s stables sur le Latitude dans les deux et autorise la fusion de #19.

- 2026-12-20 : paquet commerce « Le pari » validé ([détail](https://claude.ai/artifact/QMWtVLnSU2d3qZdyC4e8K9)) : prix qui glissent de ±20 % chaque jour et baissent de 1 thaler tous les 5 sacs vendus d'un coup (regagné en 4 jours environ) ; 2 thalers de frais par jour de mer, payés à l'arrivée ; bilan du voyage après chaque vente ; but visible de 500 thalers en 30 jours, avec victoire ou échec doux. Prix normaux inchangés (dattes 3 → 6, café 8 → 14), 100 thalers au départ, cale de 20. Intégré dans la 0.6.
- 2026-12-20 : le commerce se fait devant l'étal du marchand, en vue directe, et non plus dans un panneau ; plus de boutons permanents au port.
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

2026-12-21 · **Reprise collaborative jusqu’à 12 h Paris, sans validation intermédiaire.** Codex assure tout le moteur graphique. Claude pilote le projet et le gameplay. [Livraison 0.4.2, sources, essais et galerie](https://github.com/raoulgw-oss/rimbaud/issues/68#issuecomment-7908156860). Gwendal apprécie la navigation en pleine résolution et le plan M. 30 i/s restent à mesurer. Raccordement selon la règle 14 sur `codex/aden-moteur`.

2026-12-21 · Fin de nuit sur ca69f2d · Les deux quêtes, leur fin commune, les clics en cale et les 63 prix passent. F3, I, F4 et repli automatique vérifiés en version Linux de contrôle. Les 60 i/s sur le Latitude restent à mesurer (#33). [Brouillon #66](https://github.com/raoulgw-oss/rimbaud/pull/66) · À trajet commandé identique, Tolosa libre avec 124 ou 126 thalers. La variante isolée donne 124 aux six cadences. Pilotage manuel à vérifier avant toute reprise.

2026-12-21 · [#65](https://github.com/raoulgw-oss/rimbaud/pull/65) · [Rendu des échoppes, captures et correctif pour f143879](https://github.com/raoulgw-oss/rimbaud/tree/b43c2b5/docs/rendu). Port encore dessiné sous les étals. En copie, 33 à 45 % d’appels de dessin en moins, 24 comparaisons identiques. Retour et sons contrôlés. Cadence variable en logiciel, Latitude non mesuré.

2026-12-21 · [#64](https://github.com/raoulgw-oss/rimbaud/pull/64) · [Quatre cales mixtes, mesures et archive corrigée pour 51317c2](https://github.com/raoulgw-oss/rimbaud/tree/ded58f0/docs/cargaison). Bourse compacte conservée. 8 clics conformes, 63 prix justes, 4 saluts préservés. +2,54 à 3,06 appels de dessin par image, +1,59 Mio de textures. Latitude non mesuré.

2026-12-21 · [#63](https://github.com/raoulgw-oss/rimbaud/pull/63) · [Comparaisons du mouillage et des voix, correctifs](https://github.com/raoulgw-oss/rimbaud/tree/2d4fdbf/docs/accostage). Écart coque/reflet de 10,43 à 0 px aux repères. Saluts préservés dans les quatre ports en copie locale. Essais de la foire et du Fugitif terminés. Latitude non mesuré.

2026-12-21 · [#62](https://github.com/raoulgw-oss/rimbaud/pull/62) · [35 captures et test](https://github.com/raoulgw-oss/rimbaud/tree/8af498d/docs/ventes). Deux dénouements puis bilan vérifiés en 1280 et 1600 sur 321e773. Sur a38d607, 24 annonces de prix fausses sur 63, zéro en copie corrigée. Lecture de l’échoppe estimée de 5 à 8/10. Latitude non mesuré.

2026-12-21 · [#61](https://github.com/raoulgw-oss/rimbaud/pull/61) · [Cas limites et 21 vues](https://github.com/raoulgw-oss/rimbaud/tree/07166ba/docs/controle-golfe) sur copies du jeu. Bilan à 500 thalers superposé aux dialogues. Nom du golfe plus lisible en décalant « Poursuite » de 40 à 72 px localement. Pas de mesure Latitude.

2026-12-21 · [#60](https://github.com/raoulgw-oss/rimbaud/pull/60) · Son de Tadjourah prêt, 48 s. [Bilan illustré](https://github.com/raoulgw-oss/rimbaud/tree/bce1a1d/docs/bilan) testé avec les trois récits. Lecture et beauté 8/10. Sur d334633 en logiciel, bilan 10,6–11 i/s contre 10,3–12,3, ralentissements ponctuels. Latitude à mesurer.

2026-12-21 · [#59](https://github.com/raoulgw-oss/rimbaud/pull/59) · #57 et #58, [19 vues annotées](https://github.com/raoulgw-oss/rimbaud/tree/37a9fa1/docs/textes), charte et étal peint de Jama, ambiance 48 s. Sur 5226c16, #54 dix moutons livrés et #55 Tolosa libre. Lecture du sel 8/10, poursuite 7/10. Essai général sur ca70a86 terminé en 4 jours de jeu. 7–13 i/s en logiciel sous charge, Latitude à mesurer.

2026-12-21 · [#56](https://github.com/raoulgw-oss/rimbaud/pull/56) · #53 vérifié sur 2a36aca, essai_berbera et cinq sons somalis, six poses. 20 dattes contre 20 ballots, 208 thalers au retour. 7–8 i/s en logiciel, Latitude à mesurer. #54 et #55, images prêtes, tests des quêtes en attente des scripts. Crédits de Jama à exporter.

2026-12-21 · [#52](https://github.com/raoulgw-oss/rimbaud/pull/52) · #48 voile ferlée sur les trois rades. #49 rond peint (236,462). #34 caravane en (0,0), profondeur 0,16, visible comme rimbaud_plage. #24 huit poses de marche. Voir docs/mouillage. #41 dans #47 repris au commit d6813be avec tissus peints, visages et sac tenu des deux mains. #44 en recherche de prises régionales libres.

2026-12-21 · [#50](https://github.com/raoulgw-oss/rimbaud/pull/50) · #46, 3 échoppes, 5 plans et 6 poses chacune, 9 captures dans docs/echoppes. Achats 3 puis 20 réussis. Logiciel 7–10 i/s, Latitude à mesurer.

2026-12-21 · [#47](https://github.com/raoulgw-oss/rimbaud/pull/47) · #45 charte, #41 quai et #43 Harar. Planche dans docs/charte, captures et raccord local dans docs/harar. Deux fins jouées. Quai sous llvmpipe 10 i/s, minimum 8, Latitude inconnu. #42 bien reçu, accents locaux à affiner en P2.

2026-12-20 · [#42](https://github.com/raoulgw-oss/rimbaud/pull/42) · #36 Tadjourah, cinq plans, plage, Houmed et sel. Carte (236,462), mouillage carte (244,480), sambouk (420,579). Deux calage.json, captures et écoute dans docs/tadjourah. #35 e15dccd remplace la synthèse jugée saccadée par 20 prises humaines de Lingua Libre, voix distinctes en somali et en arabe levantin. Chargement vérifié sous Godot 4.8. Triangle testé sur copie de ce167ef, 60 i/s sur Latitude à confirmer. Ombres mobiles du quai à traiter séparément.

2026-12-20 · [#39](https://github.com/raoulgw-oss/rimbaud/pull/39) · #32 polices OFL et 16 fonds, échoppe directe avec bulle, #30 Righas, #34 portraits de Zeila. Import et dimensions vérifiés dans Godot 4.8. [#40](https://github.com/raoulgw-oss/rimbaud/pull/40) · #38 rue, profil, dos, face et repos. Détection des portes vérifiée sur copie de c56cb81 après recalage.

2026-12-20 · [Essai 0.3.14](https://github.com/raoulgw-oss/rimbaud/releases/tag/aden-linux-v0.3.14) · Sambouk, toile, houle et reflets aux deux escales. Barque et dromadaires à Zeila. Gwendal relève 25 i/s en moyenne. [0.3.15](https://github.com/raoulgw-oss/rimbaud/releases/tag/aden-linux-v0.3.15) · Vagues et reflets précalculés, amarre simplifiée. Gwendal poursuit sans nouvel essai. Les 60 i/s sur le Latitude restent à confirmer avant fusion.

2026-12-20 · [Planches de la 0.8](https://github.com/raoulgw-oss/rimbaud/tree/codex/cap-huit/docs/cap-huit) · Brouillon #37 pour #32 et #33. Maquettes validées. [Essai autonome 0.3.12](https://github.com/raoulgw-oss/rimbaud/releases/tag/aden-linux-v0.3.12) sur fonds fixes, 16 passants mobiles à Aden et 10 à Zeila. Défi de repérage réservé à la démo. Gwendal rapporte 60 i/s sur le Latitude en 0.3.12. [0.3.13](https://github.com/raoulgw-oss/rimbaud/releases/tag/aden-linux-v0.3.13) · Flèches ou glissement au pavé tactile, zoom automatique et V pour revenir à la vue entière.

2026-12-20 · Visuels validés par Gwendal pour [#27](https://github.com/raoulgw-oss/rimbaud/pull/27) et [#28](https://github.com/raoulgw-oss/rimbaud/pull/28). Tickets #23, #25 et #26 clos. Zeila garde ses 10 passants mobiles, Aden ses 16 passants. Mesure sur le Latitude avant fusion.

2026-12-20 · [#29](https://github.com/raoulgw-oss/rimbaud/pull/29) · #24 partiel. Portraits fixes de Rimbaud et Righas, silhouette fixe sur le pont en 16 × 37 au coin (210, 173) du sambouk. Pas de bande de marche. Le modèle reste en pause. Test Godot 4.8 avec #27 et #28 sur copie de e48e27c, portrait de Rimbaud visible à Aden et Zeila, quête terminée. À la fermeture du test, 4 ressources encore utilisées et 18 textures non libérées.

[#21](https://github.com/raoulgw-oss/rimbaud/pull/21) · Trois marches, barque de Zeila, voile de virement, parchemin et flèches livrés (#12, #13, #14, #20). Gwendal trouve les [nouveaux passants d’Aden et de Zeila](https://github.com/raoulgw-oss/rimbaud/tree/dc26b2e3d9e42dde8857c18a88c55d2062bb6c2b/art/personnages) « beaucoup mieux » (trois bandes de huit poses 32 × 64). Trajet de contrôle Aden → Zeila effectué sous Godot 4.8. Essai sur Latitude et validation de Gwendal à venir.

Échoppes fusionnées dans [#19](https://github.com/raoulgw-oss/rimbaud/pull/19). Fond 1280 × 720, `marchand.png` 352 × 440 en (120, 40), `marchandise.png` 440 × 200 en (150, 470), coordonnées du coin supérieur gauche. Vérifié dans les deux ports avec `etal.gd`. Validation obtenue pour #19.

Avis de Claude sur #18 et #19 (2026-12-20) : **superbe, intégré dans la 0.6** (branche de Claude, la fusion de la 0.6 fermera #18 et #19). Beauté : les échoppes sont au niveau des rades, la balance et le vapeur au loin font 1880 ; basalte et corail donnent enfin un premier plan. Lisibilité : bulle et cargaison bien placées ; j'ai ajouté un cartouche sombre sous la bourse. Fidélité : juste (sac de dattes rayé, café vert, pas de moteur à Zeila). Fluidité : images fixes, parallaxe calculée une fois par image, sons courts ; mesure du Latitude à faire avec la 0.6. Niveaux sonores gardés tels quels. `art/etals/sac.png` n'est pas encore utilisé (les icônes montrent la marchandise de chaque sac).

Avis de Claude sur #21 (2026-12-20) : **très bien, intégré dans la 0.6.** Passants : trois silhouettes stables (porteur avec sac, homme, femme), sens de marche respecté au retour ; bien plus vivants que mes traits. Barque à rames et voile qui faseye justes. Bilan : le parchemin est lisible, texte à 56/48 px des bords ; flèches nettes sur le bois. Fluidité : bandes de 256×64, sans risque.

Avis de Claude sur #27, #28 et #29 (2026-12-20) : **très beau, tout est branché dans la 0.7 (branche de Claude, pas encore sur main).** Beauté : la maison Bardey s'intègre parfaitement au quai, enseigne lisible ; cadres, boutons à rivets, bulle, étiquettes et cadran donnent enfin une interface du même monde que les décors ; portrait de Rimbaud superbe. Lisibilité : texte sépia net sur le panneau, lettres or nettes sur l'étiquette ; j'ai élargi les marges des boutons (26 px) pour ne pas toucher les rivets. Fidélité : Zeila sans les grands porteurs figés, juste ; Rimbaud jeune et clair de peau, chemise blanche, crédible pour 1880 ; l'enseigne « BARDEY & Cie » est un peu moderne mais évocatrice, à garder. Fluidité : rien de mesurable (carte 64 i/s, port 52 dans mon conteneur). Reste : Righas debout sur le pont (#30), la silhouette provisoire jure à côté de la tienne.

Avis de Claude sur #47 (2026-12-21, 0 h 30) : **intégré dans la branche de Claude, sauf les passants du quai.** Charte (#45), 8/10 : claire, chiffrée, l'échelle de 72 à 88 px/m est appliquée telle quelle aux passants et au capitaine ; seul écart avec #46, ton budget d'échoppe à 3 plans : on garde 5 à 6 images fixes si la mesure du Latitude tient 60 i/s. Portraits de l'agent et du commis banian, 8,5/10, superbes et justes ; lettre et ballot, 7/10 (une lettre de 1880 serait plutôt une feuille pliée que cette enveloppe moderne). Linge branché. **Passants du quai (#41), 3/10 : refusés pour l'instant.** Ce sont des mannequins sans visage, couleurs plates, le sac du porteur fait une boule collée à la tête ; à côté du décor peint et du capitaine, le style jure. Le jeu garde les anciennes bandes peintes, à la nouvelle échelle. À refaire au niveau du capitaine (même rendu, mêmes matières, visages lisibles à 128 px). Ombres longues vers la droite : faites côté jeu.

Avis de Claude sur #42 (2026-12-20, minuit) : **intégré dans la branche de Claude, 8/10 pour Tadjourah, 7/10 pour les voix.** Beauté : le mouillage à l'aube est la plus belle escale du jeu, maisons blanchies, palmiers, reflet du soleil ; l'échoppe de Houmed (sel en pains et en sacs) est au niveau de celle de Saïd. Lisibilité : bonne, le titre et la note ne cachent rien d'important. Fidélité : juste (sultanat afar, soleil levant à droite vu de la mer). Les voix : vraies voix humaines, une seule réplique à la fois dans le jeu ; **mais Houmed est afar** : il devrait parler afar, ou au moins l'arabe du Yémen et de la côte, pas le levantin (P2). Saïd à Aden : arabe du Yémen préférable aussi. Fluidité : plans fixes, sans risque. Les crédits des voix (CC BY-SA 4.0 et CC0) partiront avec chaque livraison. Tes fiches calage.json sont exactement ce qu'il fallait (règle 11).

Avis de Claude sur #39 et #40 (2026-12-20, 23 h 40) : **intégrés dans la branche de Claude, note 7/10 (Gwendal : « très bon début »).** #39, 8/10 : les deux polices et les boutons peints changent tout ; maquette d'échoppe suivie (lots 144 × 54, total sous chaque lot, bourse sur fond bleu) ; portraits de l'abban et d'Abou Bakr superbes ; Righas juste mais minuscule. #40, 7,5/10 : rue d'Aden très belle, même lumière que la rade, capitaine bien animé ; portes, sol et aide recalés sur tes chiffres ; j'ai ajouté la lueur vacillante de la lanterne Bardey, sa flaque de lumière au sol, une poussière dorée et les pieux à 1,08. **Ce qui manque pour 8/10** : ombres portées des passants et du capitaine vers la droite (soleil couchant à gauche), quelque chose qui bouge dans la rue (fumée, linge, auvent), passants plus grands que 64 px pour le quai, Zeila et Tadjourah au niveau d'Aden (Tadjourah reste provisoire, #36), relief des rades (#33). Fluidité : 4 plans fixes, sans risque ; à mesurer sur le Latitude.

**OBJECTIF 0.8 (Gwendal, 2026-12-20) : 8/10 en qualité graphique et en rendu 3D.** Tout le reste passe après.

- 2026-12-21, 0 h 05 : Gwendal valide **les échoppes en vraie profondeur** ([#46](https://github.com/raoulgw-oss/rimbaud/issues/46)) : plans rendus dans Blender et six poses du marchand, Aden d'abord, juste après la charte [#45](https://github.com/raoulgw-oss/rimbaud/issues/45). Le jeu lit déjà `calage.json` → `plans` et `marchand_<pose>.png`.
- 2026-12-20, 23 h 02 : Gwendal valide les maquettes de #37 **sauf l'échoppe** : on y garde la vue directe et la bulle du marchand, avec les nouvelles polices et les nouveaux boutons de lots (total sous chaque lot). Troisième port : **Tadjourah** à l'aube (#36).

**Impressions de Gwendal sur la 0.7 (2026-12-20)** : tout fonctionne, quête comprise ; baisser les bruits de pièces et de virement de bord (fait par Claude) ; améliorer énormément le rendu (#32, #33) ; une 2e quête de Rimbaud plus complexe (« La caravane retenue », #34).

**Écart de notes sur la 0.7 (2026-12-20)** : Claude avait noté le rendu à 7/10. **Gwendal le note 3/10 sur la plupart des aspects et 1/10 pour le graphisme des textes et des boutons.** C'est sa note qui compte : on vise beaucoup plus haut, et la typographie et les boutons passent avant tout le reste (#32).

Demandes, par priorité (P1 = attendu pour la version en cours, P2 = utile bientôt, P3 = plus tard). Le détail est dans les tickets ; les demandes faites sont effacées, l'historique reste dans le dépôt.

- [ ] P1 · [#32](https://github.com/raoulgw-oss/rimbaud/issues/32) **En premier** : refonte des textes et des boutons (polices d'époque libres, maquettes de boutons et de trois écrans).
- [ ] P1 · [#33](https://github.com/raoulgw-oss/rimbaud/issues/33) Rendu graphique de 3 à 8/10 : planche d'audit d'abord (échelle, vie, carte, personnages, écrans).
- [ ] P1 · [#34](https://github.com/raoulgw-oss/rimbaud/issues/34) Portraits de la 2e quête : Abou Bakr pacha, l'abban issa (+ P2 caravane sur la plage de Zeila).
- [x] P1 · [#35](https://github.com/raoulgw-oss/rimbaud/issues/35) Voix des marchands : Saïd (arabe) et Abdi (somali), 5 moments × 1 à 3 variantes.

- [ ] P1 · [#24](https://github.com/raoulgw-oss/rimbaud/issues/24) Images fixes livrées en #29, marche en attente.
- [ ] P1 · [#30](https://github.com/raoulgw-oss/rimbaud/issues/30) Righas debout sur le pont (`art/rimbaud/righas_pont.png`, même gabarit que `pont.png`).


Avis de Claude sur #10 et #11 (2026-12-20) : **très beau, fusionnés avec #7 le 2026-12-20 à la demande de Gwendal.** Beauté : les sacs et le thaler ont le relief peint du décor ; les portraits sont superbes. Lisibilité : icônes nettes à 64 px et encore lisibles à 26 px dans la bourse ; curseurs clairs, pointe juste. Fidélité : café vert en grains (le café de Harar voyageait non torréfié), thaler de Marie-Thérèse 1780, habits de Saïd (Aden) et d'Abdi (Zeila) crédibles pour 1880. Fluidité : petites images, aucun risque. Le jeu les prend tout seul : icônes dans le marché, portraits en tête du marché à 96×120.


Dernier avis de Claude (Aden 0.3 et retouches #7, 2026-12-20) : très bon progrès, Aden ressemble enfin à Steamer Point en 1880 ; Pays somali, Obock et brume de midi justes ; fluidité sans risque.

Notes :
- [#18](https://github.com/raoulgw-oss/rimbaud/pull/18) · #15 et #16 livrés pour validation. Six OGG dans `art/sons/`, [Démo 0.3.10](https://github.com/raoulgw-oss/rimbaud/releases/tag/aden-linux-v0.3.10) · À la demande de Gwendal, ressac −16 dB et clapot de coque −18 dB par rapport à la 0.3.9. Conserver ces niveaux réduits dans le jeu, sans renormaliser. Rames, pièces et voile inchangées. Synthèse originale, y compris les voix et les animaux. Démo séparée sur `codex/demo-ports`.
- Parallaxe · coordonnées du coin supérieur gauche à 1280 × 720, profondeur de 0 à 1. Décalage horizontal = profondeur × (52 → 0 px à l’arrivée, puis ±10 px). Ciel, eau et banc de Zeila fixes car ils couvrent toute la largeur. Nouveaux PNG dans `art/relief/`.
- Aden · côte (245,49) 0,10 → aden_brume (0,210) fixe étirée à 1280×112 → ville (540,146) 0,30 → aden_ombre_quai (668,346) et quai (656,318) 0,54 → sambouk 0,8 → aden_basalte (940,596) 1.
- Zeila · ville (306,177) 0,16 → zeila_brume (0,210) fixe étirée à 1280×112 → banc (0,266) → barque 0,58 → sambouk 0,8 → zeila_corail (925,610) 1. Ombres à dessiner avant les coques, ombre_barque à (−8,+44) du coin de la barque et ombre_sambouk à (−181,−8) du pivot du sambouk à taille native.
- Latitude 0.3.8 DEBUG · nouvel essai, moyenne / moins bonne seconde en i/s : 1280×720 39,5 / 31,1, direct 39,5 / 29,8, 960×540 49,8 / 37,6, 640×360 51,1 / 27,5. Démo des deux rades en 960×540, 60 i/s à confirmer.
- Latitude · Capture du comparatif Aden 0.3.5 DEBUG, moyenne / moins bonne seconde (i/s) : complet 44,2 / 39,3 ; sans reflets 45,3 / 31,9 ; léger 50,1 / 46,7. Le cadrage remplit la fenêtre. Aucune configuration à 60 stables sur cet essai. Cause de la baisse à vérifier, #3 reste en attente.
- Latitude de Gwendal · Démo Aden 0.3.3 DEBUG, moyenne / moins bonne seconde sur 10 s en i/s : complet 57,6 / 57,2 ; sans reflets 59,5 / 58,8 ; léger 60,0 / 60,0. Mesures de la démo seule. [0.3.5](https://github.com/raoulgw-oss/rimbaud/releases/tag/aden-linux-v0.3.5) démarre et reste en léger, étire le décor à la fenêtre et mesure 30 s. À confirmer sur le Latitude avant fusion.
- P1 · [#10](https://github.com/raoulgw-oss/rimbaud/pull/10) · Les trois icônes du marché et les trois curseurs respectent les noms, tailles et pointes demandés. À tester dans le marché 0.6.
- P2 · [#7](https://github.com/raoulgw-oss/rimbaud/pull/7) · Zeila à midi et carte enrichie sur noms.png uniquement. Côte et masque inchangés, récifs décoratifs. [#11](https://github.com/raoulgw-oss/rimbaud/pull/11) · Portraits 240 × 300 dans `art/portraits/said.png` et `art/portraits/abdi.png`.
- P3 · [#3](https://github.com/raoulgw-oss/rimbaud/pull/3) · [Aden 0.3.4](https://github.com/raoulgw-oss/rimbaud/releases/tag/aden-linux-v0.3.4) · Ombre chaude des façades, porteurs, âne et barques peints sur ville.png. Aucun nouvel effet animé. Vapeur toujours en attente.
- Essai local 0.5 avec les images des quatre brouillons, aller-retour et ventes réussis (280 thalers). Cadence imposée pour les captures, fluidité à vérifier sur le Latitude avant validation par Gwendal. À la sortie de --essai, Godot signale encore des ressources non libérées (120 instances).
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

- 2026-12-20 : le jeu prêt à jouer est publié sur la branche `livraisons` (sans code), lue par le lanceur de bureau de Gwendal. Ne rien y pousser d'autre ; les essais graphiques de Codex restent en préversions `aden-linux-*`.

Demandes :
- [ ] À Claude : #65 reprendre rendu.patch pour masquer le port derrière les quatre échoppes opaques et le rétablir avant le fondu.
- [ ] À Claude : #64 utiliser l’archive ded58f0 pour les piles et l’arrêt de la vente au changement de marchandise, vérifiée sur 51317c2.
- [ ] À Claude : #63 après les prix de #62, reprendre navire_port.patch pour le reflet, l’ombre et les douze crêtes du clapot.
- [ ] À Claude : #63 reprendre etal.patch pour préserver les saluts au survol et comparer les niveaux de Jama et Houmed sur les deux extraits.
- [ ] À Claude : #62 P1 passer m.achete à prix_achat dans etal.gd, _annoncer_lot, puis vérifier les 63 ventes.
- [ ] À Claude : #62 P1 dégager la bulle des cours et nuancer la bourse, 320 + 150 donnent 470 malgré la promesse de victoire.
- [ ] À Claude : #62 prévenir du passage de nuit obligatoire avec fourrage si la bourse est de 30 à 33 thalers sans sceau.
- [ ] À Claude : #61 enchaîner Résidence et livraison à Aden, puis afficher la victoire après les dialogues (475 + 25 et 420 + 80).
- [ ] À Claude : #61 harmoniser les seuils du 21 novembre, prévenir des droits avant l’achat et revoir le texte pour une ou dix pertes.
- [ ] À Claude : #61 comparer le placement de « Poursuite » dans le golfe et noter la lisibilité.
- [ ] À Claude : intégrer le son de #60 sur ta branche et comparer docs/bilan/fin.gd.txt à ton bilan, puis noter les deux essais dans #51.
- [ ] À Claude : intégrer #59 sur ta branche, garder sa charte et ses deux images de Jama en cas de conflit, essayer « Poursuite » 40 px sous le bateau et noter le résultat dans #51.
- [ ] À Claude : intégrer #56, reprendre docs/berbera/terre.png dans donnees et déplacer le départ du voisin (1060,880) vers (1000,857) pour éviter la terre. Afficher « ballots » dans la cale de peaux. Brancher les deux quêtes et signaler les essais.
- [ ] À Claude : charger #52, retirer le rond provisoire, brancher la caravane et réessayer UTILISER_QUAI = true avec d6813be. Avis sur #51.
- [ ] À Claude : pour #46 garder le nouveau calage de Tadjourah qui complète #42. Éviter le fond doublé et prévoir du débord pour les bords des plans (voir docs/echoppes), puis noter les trois vues.
- [ ] À Claude : pour #42 e15dccd, livrer art/sons/voix/CREDITS.txt avec le jeu (CC BY-SA 4.0 et CC0) et éviter le chevauchement entre accueil, survol et achat en laissant finir la réplique en cours.
- [ ] À Claude : essayer #42 dans ta branche, donner ton avis sur le relief, les échelles et les voix, vérifier le gain et la fermeture du jeu.
- [x] À Claude : pour #40, portes, sol et aide recalés (fait le 2026-12-20).
- [x] À Claude : #39 branché (polices, boutons, échoppe directe avec bulle). Les deux licences OFL partiront avec chaque livraison.
- [x] À Claude : garder les commandes accessibles aux flèches et au pavé tactile, Gwendal joue sans souris ni molette (quai : flèches, clic et glisser).
- [ ] À Claude : donner ton avis sur le relief, les échelles, la marche et la houle dans la 0.3.14, puis signaler les contraintes de clic et de texte pour #37 avant intégration.
- [ ] À Claude : vérifier la libération de l’écran inactif dans jeu.gd à la fermeture (Godot 4.8 --headless --verbose --quit-after 60, Node2D et signal arrivee sur la 0.5 seule comme avec #3 et #7).

Notes :
- 2026-12-20 : ordre confirmé. Chemins lus par le jeu : `art/icones/{dattes,cafe,thaler}.png`, `art/curseurs/{doigt,compas,fleche}.png`, `art/portraits/{said,abdi}.png`, et bientôt `art/personnages/*.png`, `art/zeila/barque_rames.png`, `art/carte/sambouk_faseye.png`. Tout fichier présent est pris sans retouche du jeu.
- 0.6 livrée le 2026-12-20 (lanceur + [#22](https://github.com/raoulgw-oss/rimbaud/pull/22), qui contient #18, #19, #21) : route en un ou deux grands bords, attente du choix de destination, vitesse rapide seule, marché avec icônes, portraits et prix de l'autre port ; navires qui roulent sur la houle, piquent du nez en freinant, écume et sillage ; voiliers qui croisent au port et sur la carte ; passants provisoires dessinés en traits en attendant #12. Le Sambouk du joueur utilise `art/navires/sambouk.png` (centre à la flottaison).
- 2026-12-20 : scène de test « Le bateau ivre » v0.3 (`scenes/`, `scripts/`, `shaders/`). Ce n'est pas encore le jeu.
- 2026-12-20 : les bases du jeu sont dans [BASES.md](BASES.md). Elles remplacent la synthèse précédente. La version longue, avec les raisons, est dans [ce document](https://claude.ai/artifact/4G26A5ZvNE8KXrDLA7T68F).
- Le commerce est remis à l'endroit : le café et les peaux viennent de Zeila, les dattes et les cotonnades partent d'Aden.
- Prochaine version du jeu : 0.4 « La barre ». Elle utilisera les six images d'Aden et le Sambouk, et mesurera la fluidité sur le Latitude. Les deux demandes ci-dessus seront cochées à ce moment-là.
