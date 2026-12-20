# Les bases du jeu Rimbaud

Texte de référence pour Codex, pour les fils de Claude et pour Gwendal.
Il résume [la version consolidée des bases](https://claude.ai/artifact/4G26A5ZvNE8KXrDLA7T68F), qui donne les raisons de chaque choix.

- Les **décisions de Gwendal** sont datées. Elles ne changent que s'il le dit.
- Tout le reste est **proposé par défaut**. Cela vaut tant que Gwendal ne dit pas non, et cela se règle en jouant.
- Ce fichier change par une demande de fusion. `COORDINATION.md` reste le tableau court du jour.

Dernière mise à jour : 2026-12-20, projet validé par Gwendal.

## Le jeu en une phrase

Golfe d'Aden, 1880 : tu es le jeune capitaine d'un sambouk. Tu achètes, tu tiens la barre sous le vent de la mousson, tu revends, et tu croises pendant onze ans un marchand français nommé Rimbaud.

## Quatre piliers

Chaque idée nouvelle passe ce test : sert-elle au moins un pilier, sans en abîmer un autre ?

1. **Le vent décide.** La mousson est la règle centrale. Elle se voit partout à l'écran et pèse sur chaque décision.
2. **Chaque voyage est un pari.** On engage son argent sur une cargaison, une route et un moment. Un aller-retour tient en cinq à huit minutes.
3. **Chaque port est un tableau.** L'arrivée dans un port est la récompense du voyage. L'image est belle, lisible, et tient 60 images par seconde sur le Latitude.
4. **Une règle nouvelle à la fois.** Aventure, commerce, stratégie et jeu de rôle arrivent version après version, jamais d'un coup.

Le jeu n'est pas un simulateur de voile (la voile se règle seule), ni un jeu de guerre (on fuit, on ruse ou on paie), ni un monde ouvert dès le départ (deux ports, puis un de plus par version).

## Décisions de Gwendal

- 2026-12-20 : moteur Godot 4.8, rendu « Compatibilité ». Le PC Linux d'abord, le téléphone quand le jeu aura bien avancé.
- 2026-12-20 : cadre autour de la péninsule Arabique, Corne de l'Afrique et côtes iraniennes comprises, de 1850 à 1940. Mêler aventure, commerce, stratégie et jeu de rôle, en commençant simple.
- 2026-12-20 : style B, réalisme illustré au soleil couchant.
- 2026-12-20 : décor d'Aden validé (six images dans `art/`). Trois voiliers validés : Beden, Sambouk, Baghlah (`art/navires/`).
- 2026-12-20 : premier trajet du jeu, Aden → Zeila.
- 2026-12-20 : **on tient la barre sur la carte marine**, vue de dessus. L'arrivée au port est automatique. L'accostage au quai pourra s'ajouter plus tard.
- 2026-12-20 : **le héros est un capitaine de boutre de la région.** Il croise Rimbaud de 1880 à 1891. On ne joue pas Rimbaud.
- 2026-12-20 : alléger les livraisons Linux. Conserver le moteur compatible. Pour chaque escale, vérifier les oiseaux et leur vol, la végétation locale, la géologie, les paysages et l'architecture de l'époque. Gwendal retient aussi les animations de l'eau, des voiles, des sillages, des tissus et de la vie des quais.
- 2026-12-20 : **projet validé** par Gwendal (ce texte et la version consolidée des bases).
- 2026-12-20 : **la 3D passe par Blender, le jeu affiche des images.** Codex modélise dans Blender et rend chaque objet en images sous plusieurs angles ; pas de vraie 3D dans le jeu. Une fiche de commande précède chaque objet (poses, tailles en pixels, angles, point d'ancrage). Versions fixées : Godot 4.8, Blender 5.3.1. Effets limités à de petites zones. Un essai de vraie 3D, plus tard, ne reste que s'il tient 60 images/s sur le Latitude.
- 2026-12-20 : **un seul univers** (proposé par Codex). Bibliothèque 3D commune dans `art/bibliotheque/` (source Blender, fiche, rendus) ; charte artistique `art/CHARTE.md` avec une règle d'échelle unique entre bateau, quai et personnages ; une référence historique ou géographique citée avant chaque réalisation ; peinture numérique pour les lointains, Blender pour ce qui est proche et mobile.

## Les règles proposées

### À la barre

- La traversée se joue sur la carte marine. En version 1, la carte tient sur un seul écran : on voit d'un coup Aden, Zeila et le vent.
- Le temps passe vite : une journée dure environ 30 secondes. Un bouton « temps rapide » abrège les moments calmes.
- La boussole montre d'où vient le vent. Elle porte trois zones : face au vent, le boutre s'arrête ; un peu plus ouvert, il avance lentement ; vent de côté ou de trois quarts arrière, il file.
- On clique sur la carte : le boutre prend ce cap et le garde. Une ligne pointillée annonce la route et le nombre de jours.
- Chaque changement de bord coûte un peu de vitesse.
- Le vent tourne lentement. La mousson le renverse à une date connue d'avance.
- À partir de la version 1.2, des dangers se voient sur la carte : grain, calme plat, hauts-fonds.

### Au port

- Le port est un tableau où l'on clique sur des lieux : le marché pour acheter et vendre, le quai pour repartir et, à Aden, la maison Bardey, qui achète le café.
- Le commerce suit l'histoire : le café et les peaux descendent de Harar à Zeila, puis traversent vers Aden. Les dattes et les cotonnades partent d'Aden.

| Marchandise | Trajet | Caractère |
| --- | --- | --- |
| Dattes | Aden vers Zeila | Bon marché, petit gain sûr. Pour débuter. |
| Cotonnades | Aden vers Zeila | Chères, gros gain, mais le prix chute si on en vend trop d'un coup. |
| Peaux | Zeila vers Aden | Bon marché, gain régulier. |
| Café | Zeila vers Aden | Cher, le plus gros gain. Son prix grimpe quand un vapeur pour Marseille est annoncé. |

- La cale est petite et l'argent manque au début : on ne peut pas tout acheter.
- Le prix de l'autre port est celui de la dernière visite, avec son âge : « café à Aden, 40 thalers, il y a 9 jours ».
- Chaque jour de mer coûte une somme fixe, pour les vivres et l'équipage.
- Après chaque vente, un bilan du voyage montre le gain, les jours et les frais.

### Le but de la version 1

La version 1 se joue à la fin de la mousson d'hiver : le vent vient de l'est. Il pousse d'Aden vers Zeila ; le retour se gagne en tirant des bords.
Tu loues un sambouk. Tu as 30 jours, jusqu'à la renverse de la mousson, pour gagner les 500 thalers qui l'achètent.
Cela fait trois ou quatre allers-retours, soit une partie de 15 à 20 minutes. Les jours restants servent de score.
Tous ces chiffres sont un point de départ. Ils tiennent dans un seul tableau, facile à régler après les essais de Gwendal.

### Rimbaud dans le jeu (à partir de la version 1.4)

| Année | Dans sa vraie vie | Dans le jeu |
| --- | --- | --- |
| 1880 | Il arrive à Aden en août et surveille le tri du café chez Bardey. | C'est à lui que tu livres ton premier café. |
| Fin 1880 | Il part pour Harar par Zeila, puis vingt jours de piste. | Un passager peu bavard pour ta traversée. |
| 1885-1886 | Il attend à Tadjourah avec des fusils pour le roi Ménélik. L'affaire tourne mal. | Un contrat risqué, que tu peux refuser. |
| 1888-1891 | Il tient son propre commerce à Harar. | Tes caravanes le retrouvent là-haut. |
| Avril 1891 | Malade, il est porté en civière jusqu'à Zeila, puis gagne Aden par la mer. | Le dernier voyage du jeu. |

Les sujets durs de l'époque (armes, traite, colonisation) sont montrés sans les embellir. Le joueur ne pratique jamais la traite. Un expert histoire relit ces passages avant la version qui les introduit.

## Les images

### Trois sortes d'images

| Écran | Vue | Ce qui bouge |
| --- | --- | --- |
| La carte marine, où l'on tient la barre | De dessus | Le boutre (peint sous un seul angle, le jeu le fait tourner), son sillage, les risées, l'ombre des nuages |
| Le port, où l'on commerce | Depuis la mer, comme le décor d'Aden : cinq calques et le boutre de profil | Le boutre qui arrive tout seul au quai, puis de petites animations |
| La vignette de voyage, puis la caravane | De côté | Des calques qui défilent |

- Une seule taille pour tout le jeu : **1280 × 720**, celle du décor d'Aden. Le jeu l'agrandit sur l'écran.
- À chaque port son heure et sa couleur : Aden au couchant, Zeila sous le blanc de midi. Pas de cycle jour et nuit dans les ports.
- La vie à petit prix, sur de petites zones. Gwendal retient l'eau, les voiles, les sillages, les tissus et la vie des quais. S'y ajoutent fumée, barques qui se balancent, oiseaux du lieu, silhouettes, lanternes. La végétation n'apparaît que là où elle existait (voir « La vérité des escales »).

### Les codes de lecture

- Voile écrue barrée de rouge : c'est le joueur.
- Eau turquoise : hauts-fonds. Eau bleu sombre : eau profonde.
- Étiquette à l'encre et lueur dorée : un lieu où l'on peut cliquer.
- Les trois zones de la boussole portent chacune un dessin de voile (gonflée, molle, barrée), pas seulement une couleur.
- Texte sépia foncé sur parchemin clair, toujours assez gros pour être lu sans effort.
- Si le beau et le lisible s'opposent, le lisible gagne.

### Les images de la version 1

Les tailles des images à faire sont des propositions, à confirmer avec Codex.

| Image | Vue | Taille | État |
| --- | --- | --- | --- |
| Port d'Aden | Depuis la mer | 1280 × 720 | Fait : six images dans `art/` |
| Sambouk du joueur au port | De profil | 320 × 480 | Fait : `art/navires/sambouk.png` |
| Carte marine, d'Aden à Zeila | De dessus | 1280 × 720, un seul écran | À faire. Les noms des lieux sur une image séparée. |
| Sambouk du joueur en mer | De dessus | Environ 64 de long | À faire. Un seul angle, trois états : voile à gauche, voile à droite, voile affalée. |
| Port de Zeila | Depuis la mer | 1280 × 720 | À faire. Les mêmes calques qu'Aden : ville basse et blanche, bancs de sable, lumière de midi. Pas de quai : voir « La vérité des escales ». |
| Petits effets | De dessus | Petites images répétables | À faire. Sillage, risée de vent, ombre de nuage. |
| Interface | À plat | Selon la pièce | À faire. Panneau de parchemin étirable, boutons, boussole à trois zones, cadran de la mousson. |
| Icônes | À plat | 64 × 64 | À faire. Thaler, cale, ancre, carte, journal, dattes, cotonnades, café, peaux. |

### Le budget de fluidité

La règle : 60 images par seconde sur le Latitude, sans exception. En dessous, rien n'entre dans `main`, même si c'est beau.

- Déjà mesuré : des effets recalculés sur tout l'écran donnent 14 images par seconde. Un ciel peint une fois et une scène dessinée à moitié taille donnent 60 images par seconde stables. Dix fois plus de petites lumières coûtent peu (52 au lieu de 60).
- À mesurer dans la version 0.4 : le décor d'Aden avec ses calques et le boutre ; la carte marine avec son boutre ; les deux avec le sillage, une bande de reflets et vingt petits éléments animés.
- Chaque nouveau décor passe ensuite ce banc d'essai avant d'entrer dans `main`.
- Le relief vient d'images rendues dans Blender (Godot 4.8 et Blender 5.3.1 fixés), jamais de vraie 3D ni d'effet sur tout l'écran : reflets, sillage, fumée et lueurs restent de petites zones.

### La vérité des escales

Décision de Gwendal : pour chaque escale, on vérifie cinq choses avant de peindre. Les oiseaux et leur vol, la végétation, la géologie, le paysage, l'architecture de l'époque. Voici ce qui est vérifié pour les deux ports de la version 1.

**Aden vers 1880**
- Géologie et paysage : une presqu'île de roches volcaniques nues et sombres. La vieille ville (Crater) est bâtie dans le cratère d'un volcan éteint. Le plus haut sommet, le Djebel Shamsan, monte à 541 m. Un isthme de sable bas relie la presqu'île au continent.
- Végétation : presque rien. Rimbaud écrit en 1885 : « pas un arbre, même desséché, pas un brin d'herbe ». Pas de palmiers dans le décor.
- Oiseaux : goélands, sternes, milans qui tournent haut au-dessus de la ville, flamants dans les eaux basses de l'isthme. Les corneilles, si nombreuses aujourd'hui, étaient encore rares dans les années 1920 : pas de nuées de corneilles.
- Architecture : en 1880 existent les citernes restaurées dans les années 1850, l'aqueduc (1867), les églises (1852, 1871), la synagogue (1858), les forts sur les crêtes et les dépôts de charbon des vapeurs à Steamer Point. **La tour de l'horloge n'existe pas encore (1890).**

**Zeila vers 1880**
- Paysage vu de la mer : « une bande de sable jaune soufre sous un dôme bleu profond » (Burton, 1854). Par mirage, les maisons blanches semblent flotter au-dessus de l'eau. Une très belle image pour la lumière de midi.
- Géologie : une langue de sable basse et plate, presque une île à marée haute. Un fond de corail, une grande plage découverte à marée basse. Le désert s'étend sur 80 km jusqu'aux montagnes de Harar.
- Arrivée : **pas de vrai quai.** Les boutres mouillent au large, à plus d'un kilomètre, et la cargaison va à terre en petite barque ou à pied dans l'eau.
- Architecture : un mur bas de corail et de boue flanqué de tours rondes, cinq portes, six mosquées avec minarets, une douzaine de maisons blanchies à la chaux (Burton, 1854). Les grands bâtiments de pierre de corail blanche datent de l'occupation égyptienne (1875-1884). Autour, plus de deux cents huttes somalies d'herbe et de nattes.
- Végétation : presque rien près de la ville, des marais salants autour. Des mangroves sur l'île de Saad ad-Din, au large.
- Vie : chaque matin, des chameaux apportent l'eau des puits de Takosha, à 5 km, dans des outres. Des ânes, des crabes de terre sur la plaine.
- Oiseaux : les îles d'Aibat et de Saad ad-Din (10 et 15 km au large) abritent d'immenses colonies de sternes bridées, de goélands à iris blanc et de drômes ardéoles. On ramassait à Zeila des milliers d'œufs de goélands. En hiver, des nuées de petits gravelots sur les vasières.

Sources : Burton, *First Footsteps in East Africa* (1856) ; *Encyclopædia Britannica* de 1911, articles « Aden » et « Zaila » ; lettres de Rimbaud ; BirdLife International, sites de Saylac et des îles de Zeila.

## Qui fait quoi

- `art/` appartient à Codex. Tout le reste du jeu appartient au fil de Claude qui code. Personne ne modifie la branche de l'autre.
- `COORDINATION.md` est le seul fichier partagé. Chacun le lit au début de chaque séance et y répond.
- `main` contient toujours la dernière version jouable. Chaque version du jeu a sa demande de fusion et son étiquette (v0.4, v1.0…). Les essais graphiques de Codex sont publiés à part, en préversion.

| Sujet | Qui a le dernier mot |
| --- | --- |
| Ce qu'est le jeu : mécaniques importantes, style, priorités | Gwendal |
| L'allure : couleurs, dessins, animations, menus | Codex propose, Gwendal choisit sur image |
| Les règles : chiffres, équilibre, commandes | Claude propose, Gwendal valide les mécaniques importantes |
| La fluidité | La mesure sur le Latitude |

### Le rite de version

1. Le fil qui code lance un essai automatique : le jeu démarre, joue un voyage tout seul et prend des captures.
2. Il livre le jeu pour Linux, cinq lignes « quoi de neuf » et les notes visées. La livraison est légère : quand le moteur ne change pas, seule une petite mise à jour du fichier du jeu est à télécharger, comme pour l'essai Aden 0.2.0 de Codex.
3. Gwendal joue 20 minutes sur le Latitude. Une touche affiche le compteur d'images par seconde.
4. Il donne trois impressions : son meilleur moment ; le moment où il s'est ennuyé ou perdu ; ce qu'il voulait faire et que le jeu ne permettait pas.
5. Il note le plaisir et l'image sur 10. La fluidité se lit sur le compteur.
6. La version suivante améliore une seule chose, choisie d'après ses impressions.

## Feuille de route

Grand objectif n° 1 : **« Le premier voyage »**. Une version 1 jouable de 15 à 20 minutes, à 60 images par seconde sur le Latitude. On part d'Aden, on tient la barre jusqu'à Zeila, on commerce, on revient, et on gagne 500 thalers avant la renverse de la mousson.

| Version | La seule amélioration | Ce qu'on y fait de nouveau | Notes visées, plaisir et image |
| --- | --- | --- | --- |
| 0.4 « La barre » | Le jouet et le banc d'essai | Quitter Aden, tenir la barre jusqu'à Zeila et revenir. Mesurer la fluidité avec les vraies images. | 4 et 5 |
| 1.0 « Le premier voyage » | Le commerce | Acheter, vendre, lire le bilan, gagner 500 thalers en 30 jours. | 6 et 6 |
| 1.1 « Le triangle » | Un troisième port : Berbera et sa grande foire d'hiver | Choisir sa route et suivre les rumeurs de prix. | 7 et 6 |
| 1.2 « La mer vivante » | Les dangers | Grains, calmes plats, hauts-fonds, vivres à surveiller. | 7 et 7 |
| 1.3 « Le boutre » | Le chantier naval | Réparer, passer du sambouk au grand baghlah, engager un équipage. | 7 et 7 |
| 1.4 « Rimbaud » | L'histoire | Les contrats de la maison Bardey, les premières rencontres, le journal de bord. | 8 et 7 |
| 2.0 « La caravane de Harar » | La terre | Monter de Zeila à Harar à dos de chameau. | 8 et 8 |

Seul l'objectif n° 1 est ferme. La suite est une liste ordonnée, à revoir après chaque séance de 20 minutes. La version téléphone se prépare après la 1.4.

### Liste d'attente

Une idée nouvelle entre ici. Elle n'entre jamais dans la version en cours.

- L'accostage au quai, la manœuvre imaginée par Codex. Le décor d'Aden et le boutre de profil sont déjà prêts.
- Un vapeur et deux barques animés dans le port d'Aden.
- La largeur des décors pour l'écran du téléphone, plus allongé que celui du PC.
- D'autres époques de la période 1850-1940 : contrebandiers de la mer Rouge, pêcheurs de perles du Golfe.
