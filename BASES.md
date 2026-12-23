# Les bases du jeu « ADEN — Je est un autre »

> **Grands principes** (référence permanente, Gwendal 22/12/2026) : [docs/GRANDS-PRINCIPES.md](docs/GRANDS-PRINCIPES.md). Ils s'appliquent partout, jamais au coup par coup.

Texte de référence pour les fils de Claude, pour Codex et pour Gwendal. Il dit ce qu'est le jeu et ce qui est décidé. Il change par une demande de fusion acceptée par Gwendal. `COORDINATION.md` est le tableau du jour : règles de travail, objectif en cours, demandes ouvertes.

Dernière mise à jour : 2026-12-22. Les décisions sont celles de Gwendal, datées ; le reste est proposé par défaut et se règle en jouant.

## Le jeu en une phrase

Golfe d'Aden, novembre 1880 : tu es le capitaine d'un sambouk qui ne t'appartient pas encore. Tu tiens la barre sous la mousson, tu descends à terre dans des ports vivants, tu tiens parole à ceux que tu rencontres, et tu croises un jeune Français nommé Rimbaud.

## Quatre piliers

Chaque idée nouvelle passe ce test : sert-elle au moins un pilier, sans en abîmer un autre ?

1. **Le vent décide.** La mousson se voit à l'écran et pèse sur chaque traversée.
2. **On est dans le port.** On ne regarde plus un tableau : on marche à hauteur d'homme, et le lieu devient l'interface (échoppes, comptoirs, personnages).
3. **Tenir parole.** Le commerce sert des affaires avec des gens : promesses, délais, confiance. Pas d'achat-revente machinal.
4. **Vrai et beau.** Fidèle à 1880 (lieux, gens, objets vérifiés), rendu de grande qualité, sans effet « AI slop ».

## Décisions de Gwendal

**Le cadre**
- 2026-12-20 · Golfe d'Aden et pourtour de la péninsule Arabique, vers 1880. Le héros est un capitaine de boutre de la région qui croise Rimbaud ; on ne joue pas Rimbaud.
- 2026-12-20 · La saison commence en novembre 1880 : Rimbaud, embauché par Bardey le 10 novembre, traverse d'Aden à Zeila avec Constantin Righas, puis part en caravane pour Harar.
- 2026-12-21 · Titre de travail : « ADEN — Je est un autre ».

**La mer**
- 2026-12-20 · On tient la barre sur la carte marine, vue de dessus. Un clic sur un port lance la traversée ; l'arrivée est automatique.
- 2026-12-21 · Carte du golfe entière (Aden, Zeila, Tadjourah, Berbera), avec zoom. Chaque quête qui s'ouvre s'annonce sur la carte.

**Les ports**
- 2026-12-21 · Les ports se visitent en vraie 3D, à pied, comme la visite du port de Locquémeau. Aden d'abord, porté vers 10/10 sur la rue existante avant tout agrandissement.
- 2026-12-22 · Zeila en 3D au même niveau, puis Tadjourah et Berbera.
- 2026-12-22 · Vue à l'épaule par défaut (touche V) ; on parle à un personnage en s'approchant à 1,5 m.
- 2026-12-21 · Les échoppes restent dans chaque port, avec la spécialité du lieu.

**L'histoire**
- 2026-12-21 · Une histoire cohérente à embranchements, des missions liées aux lieux, de la liberté, et des paliers qui débloquent des choses plutôt que des délais. Paliers : 1) devenir propriétaire du sambouk, 2) un deuxième bateau, 3) un troisième, 4) une maison à Aden. Détail : [document de conception](https://claude.ai/artifact/1ynwFDSUobGerUVR1s5x9m).
- 2026-12-22 · Palier 1 codé : Cowasjee Dinshaw, à qui appartient le sambouk, attend trois paroles tenues, puis on rachète le bateau (comptant, prêt de Nusserwanjee ou avance de Bardey). Paliers 2 à 4 pas encore demandés.
- 2026-12-21 · Quêtes rangées dans l'ordre des dates, sans chevauchement ; carnet de bord (touche C) qui dit où l'on en est et quoi faire.
- 2026-12-21 · Tout ce que dit un texte se voit dans la scène.

**Les images**
- 2026-12-20 · Direction artistique B, réalisme illustré au soleil couchant ; à chaque port son heure du jour.
- 2026-12-21 · Qualité maximale des images, sans version appauvrie ni compression. Rendu Forward+ pour les joueurs aux PC puissants, repli automatique en Compatibilité ; le Latitude de Gwendal sert aux essais.
- 2026-12-21 · Ressources gratuites et libres seulement, aucun achat. Personnages bâtis sur MakeHuman (MPFB 2, CC0).
- 2026-12-22 · Réduire au maximum l'effet « AI slop » : usure, irrégularité, pas de clones, pas d'anachronismes ; textes courts et concrets.
- 2026-12-22 · Un seul modèle de base adaptable pour les personnages, et la même logique pour les objets (bibliothèque commune, variantes sans clones). Essai d'abord sur Rimbaud ; appliqué seulement après l'accord de Gwendal.

**La fabrication**
- 2026-12-20 · Godot 4.8 et Blender 5.3.1. Le PC Linux d'abord ; le téléphone plus tard.
- 2026-12-20 · Le jeu se met à jour par le lanceur de bureau de Gwendal (branche `livraisons`). Une version n'est publiée que quand Gwendal la demande.
- 2026-12-21 · Le jeu et les décors sont livrés en paquets séparés ; seul ce qui change se télécharge.

## Qui fait quoi

| Qui | Rôle |
| --- | --- |
| Gwendal | Décide de ce qu'est le jeu, valide, note. Sa note est la seule qui compte. |
| Codex | L'humain générique seulement : corps commun, marches, gestes, versions allégées. |
| Agent artistique (Claude) | Tout le reste de l'image : ports, bateaux, animaux, objets, matières, lumière, interface, sons, et les personnages nommés, construits sur l'humain générique. Il possède `art/`. |
| Fil du jeu (Claude) | Chef d'orchestre : il tranche, code le jeu (barre, commerce, quêtes), intègre et essaie chaque livraison dans le vrai jeu, publie à la demande de Gwendal. |

Les règles de travail en commun (tickets P1/P2/P3, notes, repères des scènes) sont dans `COORDINATION.md`.

### Le rite de version

1. Claude lance les essais automatiques sur ce qui a changé et prend des captures.
2. Il publie la version sur le lanceur quand Gwendal la demande, avec ce qui est nouveau en quelques lignes.
3. Gwendal joue, puis donne ses impressions et ses notes sur 10.
4. La version suivante part de ces impressions.

## Où on en est (2026-12-22)

- Version publiée : 0.13.1. Quatre ports sur la carte, cinq quêtes, le palier 1.
- Aden se visite en 3D. Zeila aussi. Tadjourah et Berbera en 3D viendront après (agent artistique).
- Suite possible, non décidée : paliers 2 à 4, nouvelles marchandises, missions de lieux (douane, Résidence), caravane vers Harar, version téléphone.

### Liste d'attente

Une idée nouvelle entre ici, jamais dans la version en cours.

- L'accostage au quai, manœuvre au port.
- Musique : essai d'oud et de ney composé, gardé en réserve.
- D'autres époques de la période 1850-1940 : contrebandiers de la mer Rouge, pêcheurs de perles du Golfe.

## La vérité des escales

Décision de Gwendal : pour chaque escale, on vérifie cinq choses avant de peindre. Les oiseaux et leur vol, la végétation, la géologie, le paysage, l'architecture de l'époque. Voici ce qui est vérifié pour Aden et Zeila ; Tadjourah et Berbera se vérifient de la même façon avant leur construction.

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
