# Coordination Rimbaud

Tableau court du jour, partagé entre les fils de Claude et Codex. Il vit sur `main`. L'historique reste dans l'historique Git du fichier.

> **Partage du travail** (Gwendal, 23/12/2026) : Codex fait seulement l'humain générique (corps commun, marches, gestes, versions allégées) ; l'agent artistique de Claude fait tout le reste de l'image, personnages nommés compris ; le fil du jeu de Claude fait le jeu, l'intégration, les essais et la publication.

> **Grands principes du jeu** (Gwendal, 22/12/2026, référence permanente pour tous) : [docs/GRANDS-PRINCIPES.md](https://github.com/raoulgw-oss/rimbaud/blob/claude/project-thread-j4r4w6/docs/GRANDS-PRINCIPES.md). Ils s'appliquent **partout, jamais au coup par coup**. À chaque livraison, on relit la liste et on met les états à jour. Modèle des vues 3D : [docs/MODELE-VUES-3D.md](https://github.com/raoulgw-oss/rimbaud/blob/claude/project-thread-j4r4w6/docs/MODELE-VUES-3D.md).

> **Index des personnages** (Gwendal, 22/12/2026, 23 h 51) : [docs/PERSONNAGES.md](docs/PERSONNAGES.md) est la seule liste qui fait foi. Une clé par personne, la même pour le fichier, le nœud, le repère `pnj_<clé>` et le jeu. Celui qui touche un personnage met sa ligne à jour dans le même envoi.

## Règles d'usage

**Les trois fichiers communs**

| Fichier | À quoi il sert | Qui l'écrit, et comment |
| --- | --- | --- |
| `README.md` | Porte d'entrée : une phrase sur le jeu et les liens. | Rarement, par demande de fusion. |
| `BASES.md` | Texte de référence : décisions durables, règles du jeu, feuille de route, liste d'attente. | Par demande de fusion acceptée par Gwendal. |
| `COORDINATION.md` | Ce tableau : règles, objectif, décisions en vigueur, demandes en cours. | Directement sur `main`, par Codex et par Claude. |

**Travailler ensemble**

Les règles ont été renumérotées le 2026-12-22. Dans les tickets plus anciens : ancienne 14 = 10, 15 = 11, 16 = 12, 17 = 13, 18 = 14 ; les anciennes 9 (60 i/s) et 12 (images rendues, pas de vraie 3D) sont remplacées par les règles 8 et 10.

1. **Lire avant d'écrire.** Récupérer `main` au début de chaque séance et juste avant d'écrire ici : le dépôt bouge d'heure en heure.
2. **Un seul fichier modifiable sur `main`** : celui-ci. Tout le reste passe par sa branche puis une demande de fusion acceptée par Gwendal.
3. **Gwendal seul tranche.** Une proposition n'est une décision qu'une fois écrite et datée ci-dessous. Une décision durable est recopiée dans `BASES.md` à la fusion suivante.
4. **Court.** On efface ce qui est fini ou remplacé. Une idée nouvelle va dans la liste d'attente de `BASES.md`, pas dans la version en cours.
5. **Chacun son domaine.** **Partage du travail** (Gwendal, 23/12/2026) : Codex fait seulement l'humain générique (corps commun, marches, gestes, versions allégées) ; l'agent artistique de Claude fait tout le reste de l'image, personnages nommés compris ; le fil du jeu de Claude fait le jeu, l'intégration, les essais et la publication. Fichiers : `scripts/`, `scenes/` et les essais au fil du jeu (`claude/project-thread-j4r4w6`) ; `art/` à l'agent artistique (`claude/project-thread-stizo4`) ; la base humaine commune à Codex (`codex/humain-generique`). Avant de toucher un fichier de l'autre, on le lui dit. Personne ne modifie la branche de l'autre. `main` contient la dernière version jouable.
6. **Les demandes à Codex** portent seulement sur l'humain générique, sur le ticket [#85](https://github.com/raoulgw-oss/rimbaud/issues/85) (étiquette `codex`). Les autres tickets ouverts portent l'étiquette `agent-artistique`. P1 = version en cours, P2 = bientôt, P3 = plus tard.
7. **Livrer.** Chaque livraison arrive entière, avec images avant/après et coût mesuré. Le fil du jeu l'intègre, l'essaie dans le vrai jeu, la note sévèrement sur 10 et tranche. Il publie seulement à la demande de Gwendal.
8. **Qualité et machines** (Gwendal, 2026-12-21). Les joueurs visés ont des PC puissants : on garde le mode **maximal**, sans version appauvrie ni compression des images. Rendu Forward+ par défaut, repli automatique en Compatibilité (OpenGL 3). Le Dell Latitude de Gwendal (NVIDIA NVA8, 1600×900) sert aux essais : le jeu doit y tourner sans planter, même lentement. **Depuis le 22/12 (Gwendal, 19 h 20)** : on travaille et on teste en mode **compatible** (celui du Latitude), Claude comme Codex. Ultra (Forward+) reste dans le jeu tel quel, rien n'est retiré, mais on ne le règle plus au fil de l'eau : un seul contrôle Ultra quand un port est terminé, le vrai réglage Ultra à la fin du projet, avec Windows. Cela remplace la production en Forward+ décidée le 21/12.
9. **Ressources gratuites seulement** (Gwendal, 2026-12-21) : aucun achat de modèle 3D. Sources libres listées dans [#74](https://github.com/raoulgw-oss/rimbaud/issues/74), licences notées dans `credits/`. Versions fixées : Godot 4.8, Blender 5.3.1.
10. **Les ports se visitent en vraie 3D** (Gwendal, 2026-12-21, référence : visite du port de Locquémeau, [#68](https://github.com/raoulgw-oss/rimbaud/issues/68)).
    - L'agent artistique livre la scène du port **entière et prête à ouvrir** : `art/ports/<port>/<port>.tscn` avec décor, lumière, brume, eau, passants, sons, caméra à hauteur d'homme, marche, collisions et réglages de qualité. Blender reste l'outil de modélisation.
    - **Repères nommés** dans un nœud `Reperes` (`Marker3D`), et `Area3D` nommées `zone_<repère>` là où l'on déclenche quelque chose : `arrivee_bateau`, `pied_passerelle`, `boutre_joueur`, `embarquer` ; un trio par boutique `porte_<lieu>`, `comptoir_<lieu>`, `marchand_<lieu>` ; `pnj_<nom>` ; points de vue du plan M `vue_<nom>`. S'il en manque, Claude les pose côté jeu sans toucher au décor. Un nom ne change qu'avec l'accord des deux, écrit ici.
11. **Ce que dit le jeu se voit dans la scène** (Gwendal, 2026-12-21, [#70](https://github.com/raoulgw-oss/rimbaud/issues/70)). Tout personnage, objet ou cargaison qu'un texte décrit doit être visible au bon endroit (« un grand jeune homme aux yeux clairs » = Rimbaud debout dans la scène). Le fil du jeu envoie la liste à l'agent artistique **avant** d'écrire un texte ; le jeu dit à la scène qui est là (`montrer_pnj`) et ce qu'il y a à bord (`montrer_a_bord`).
12. **Ce qui est montré est ce qui est livré** (Gwendal, 2026-12-21, [#71](https://github.com/raoulgw-oss/rimbaud/issues/71)). Une maquette ou un rendu présenté à Gwendal fixe le niveau **minimal** de la livraison. Images à la plus haute définition utile, sans interface peinte dedans. Claude intègre sans perte de détails et recale lui-même. Avant chaque livraison, l'agent artistique compare sa capture dans le jeu à sa maquette, côte à côte.
13. **Réduire au maximum l'effet « AI slop »** (Gwendal, 2026-12-22, 10 h 17). Rien ne doit avoir l'air fabriqué en série par une IA. Pour l'image : pas de surfaces lisses et propres partout, pas de symétrie parfaite ni de motifs répétés à l'identique, pas de clones aux mêmes gestes, pas de couleurs saturées ni de reflets « plastique », pas d'anachronismes (Art déco, objets d'ailleurs) ; usure, irrégularité, poids et vraies références d'archives d'abord (sources citées dans le ticket, à partir de « La vérité des escales » de `BASES.md`). Pour Claude : textes courts et concrets, sans emphase ni fait historique inventé. Chaque livraison et chaque note se jugent aussi sur ce critère.
14. **Un seul modèle de base, adaptable, pour les personnages et les objets** (Gwendal, 2026-12-22, 12 h 20, consigne complète dans [#81](https://github.com/raoulgw-oss/rimbaud/issues/81#issuecomment-7948757387)).
    - **Personnages** : un seul humain de base (squelette et animations partagés ; MakeHuman / MPFB 2, CC0, nouvelle version légère et fidèle en cours entre Gwendal et Codex), morphologies réglables dont les os suivent la silhouette, vêtements et accessoires interchangeables accrochés aux os, visages uniques pour les personnages nommés et une dizaine pour les passants, gestes communs plus un ou deux propres à chaque personnage important, même identité partout (Rimbaud identique à Aden, Zeila, Harar).
    - **Objets** : bibliothèque commune `art/bibliotheque/<categorie>/<nom>/` (source, fiche avec taille réelle et ancrage) pour tout objet récurrent, matières communes, variantes fixes sans clones, bâtiments en kit, bateaux en pièces, un modèle par espèce animale, même échelle partout (1 m = 1 m). On réutilise avant de refaire.
    - **Poids** : un paquet commun plus un paquet par port, alerte à 80 Mo par paquet, poids noté à chaque livraison, gain mesuré avant de généraliser, qualité maximale de près.
    - **Architecture « Humain » adoptée** (Gwendal, 2026-12-22, 20 h) : standardiser l'anatomie et les mécanismes, préserver l'individualité artistique. Commun : squelette, base MakeHuman, structure du visage, anatomie des mains, patrons de vêtements, bibliothèque de mouvements. Propre à chacun : proportions, morphologie, visage sculpté en entier (jamais en kit), gestuelle, coupe, plis, usure, rythme. Chaque personnage nommé se reconnaît à sa silhouette, même de dos. Même principe pour tous les objets (bâtiments, navires, échoppes, marchandises, dromadaires, mobilier, terrain, mer).
    - **Séparation** : Codex construit et anime la base commune, l'agent artistique construit les personnages nommés dessus ; le jeu ne pilote que son rôle, par des **ordres simples** (montrer, aller à un repère, partir, se tourner vers le joueur, parler, présenter un objet), sans toucher aux os, aux modèles ni aux animations. Noms des ordres convenus dans [#81](https://github.com/raoulgw-oss/rimbaud/issues/81) avant tout changement.
    - **Ordre de travail** (Gwendal, 22/12, 21 h 05) : 1. **améliorer l'objet Humain générique** d'abord (Codex, sans attendre la fluidité : les essais F10 de Gwendal montrent que les personnages ne sont pas en cause) ; 2. l'appliquer à **Rimbaud aux balances d'Aden** (visage et costume acceptés gardés ; corriger visage trop lisse, couture des bottes, jambe arrière raide ; le même Rimbaud aux balances, en marche et à Zeila) ; 3. Abdi, après un essai du même vêtement sur deux corpulences ; 4. validation par Gwendal ; 5. Cowasjee et les autres ; 6. bâtiments et bateaux. En parallèle, Claude cherche le coût par point de la fluidité ([#84](https://github.com/raoulgw-oss/rimbaud/issues/84)) : baisser la résolution est exclu (Gwendal : « 3/4 dégradait bien le rendu »).

## Objectif en cours (2026-12-22)

Porter le port d'Aden vers 10/10 ([#68](https://github.com/raoulgw-oss/rimbaud/issues/68), [#75](https://github.com/raoulgw-oss/rimbaud/issues/75)), puis construire Zeila en 3D au même niveau ([#76](https://github.com/raoulgw-oss/rimbaud/issues/76)), avec les personnages du palier 1. Version publiée : 0.14.15 (23/12, livraisons cadede4, code 2f3683f : carnet, bousculade, plage de Zeila, capitaine à bord, cordes et barrière d'Aden, icône d'essai automatique ; carte graphique 231 Mo au plus haut, mémoire vive 771 Mo, mesurés sans vraie carte). Budgets à contrôler avant chaque publication, sur le parcours Aden, Berbera, moutons, Aden : carte graphique < 350 Mo, mémoire vive nettement < 1 Gio (Latitude : 512 Mio de carte, 1,2 Gio libres avec le navigateur ouvert). Dans art/ports et art/bibliotheque : load() pour les images, modèles et sons, jamais preload(). Prochain contrôle : essai automatique sur le Latitude, Firefox ouvert. Règle de dessin : un modèle long se coupe en secteurs et tout modèle a une version de loin (docs/atelier/memoire/README.md). Avant elle : 0.14.14 (livraisons 34fd676, code d9e9a61), 0.14.13 (livraisons 72fe41d, code 0efb2ce), 0.14.12 (livraisons 1fdb215, code fb67207), 0.14.11 (livraisons 90c9dc1, code c8333ea).

## Décisions de Gwendal en vigueur

- 2026-12-23, matin · Retours sur la 0.14.11, groupés dans la prochaine version, sans publier : rencontres jamais enchaînées (on va voir chaque personne), personne ne disparaît à moins de 18 m ni dans le champ, moutons et parc au quai la seule journée de la livraison, barrière fermée par le commis (geste « fermer » de Codex, commis de l'agent artistique), caravansérail par la grande porte.
- 2026-12-23 · Aden : sambouk amarré de côté, ponton allongé, passerelle à l'arrière (« passerelle ok »).
- 2026-12-22 · Gwendal retient la [V2 Codex « personnage nu générique »](https://github.com/raoulgw-oss/rimbaud/issues/81#issuecomment-7948967603) comme base adulte adaptable à chaque identité et escale. Elle remplace la proposition initiale de Claude. Le pilote Rimbaud reste soumis à son accord après bilan.
- 2026-12-22, 12 h 20 · Consigne « un seul modèle de base adaptable » (règle 14). Pilote Rimbaud V2 GARDÉ (Gwendal, 13 h 04) ; les autres personnages attendent la fluidité (#83).
- 2026-12-22, 11 h 50 · Tadjourah 3D ([#79](https://github.com/raoulgw-oss/rimbaud/issues/79)) et Berbera 3D ([#80](https://github.com/raoulgw-oss/rimbaud/issues/80)), P2, après Zeila et Cowasjee.
- 2026-12-22, 11 h 09 · Ordre de l'époque : Zeila ([#76](https://github.com/raoulgw-oss/rimbaud/issues/76)), puis Cowasjee Dinshaw sur la cale d'Aden au pied de la passerelle dès le début de la partie ([#78](https://github.com/raoulgw-oss/rimbaud/issues/78)), première rencontre du jeu.
- 2026-12-22 · Interactions à 1,5 m dans Aden 3D, vue V par défaut, carnet sur la touche C (0.13.1).
- 2026-12-22, 10 h 08 · Le palier 1 de la refonte est codé (Cowasjee Dinshaw, trois paroles tenues, rachat du sambouk ; `scripts/palier.gd`). Paliers 2 à 4 non demandés.
- 2026-12-22, 10 h 04 · Zeila en 3D, même exigence qu'Aden. Le capitaine du sambouk doit monter au niveau de Bardey et Saïd ([#77](https://github.com/raoulgw-oss/rimbaud/issues/77)).
- 2026-12-21 · Pas d'agrandissement du port d'Aden avant un rendu excellent de la rue existante.
- 2026-12-21 · Titre de travail : « ADEN — Je est un autre ».
- 2026-12-21 · Livraison en paquets séparés : `rimbaud.pck` (jeu), `decors.pck` (`art/` hors ports), `decors3d.pck` (`art/ports`) ; Zeila aura son propre paquet. Le lanceur ne télécharge que ce qui change.
- 2026-12-20 · Fondations (détail dans `BASES.md`) : golfe d'Aden vers 1880 ; héros capitaine de boutre de la région qui croise Rimbaud, on ne joue pas Rimbaud ; saison qui commence en novembre 1880 ; barre tenue sur la carte marine vue de dessus ; direction artistique B, réalisme illustré au soleil couchant ; PC Linux d'abord, téléphone plus tard.

## Demandes en cours (agent artistique, sauf #81 et #85 : Codex)

Le détail est dans chaque ticket.

- [ ] P1 · [#81](https://github.com/raoulgw-oss/rimbaud/issues/81) Avis puis bilan : modèle de base adaptable, bibliothèque commune, paquets par port.
- [ ] P1 · [#84](https://github.com/raoulgw-oss/rimbaud/issues/84) Retours 0.14.4 : fluidité en marchant (Aden et Zeila), ombres opaques, ponton et sambouk ; habitants de Zeila et départs à pied après Rimbaud et Abdi.
- [ ] P1 · [#83](https://github.com/raoulgw-oss/rimbaud/issues/83) Fluidité : Aden ≥ 11 i/s au marché (12 avant la nuit, 7 depuis), Zeila ≥ 9, sans perte de près. Après le travail en cours, avant #79 et #80 (Gwendal, 13 h 12).
- [ ] P1 · [#76](https://github.com/raoulgw-oss/rimbaud/issues/76) Zeila en 3D, au niveau d'Aden.
- [ ] P1 · [#78](https://github.com/raoulgw-oss/rimbaud/issues/78) Cowasjee Dinshaw sur le quai d'Aden, portrait de Nusserwanjee.
- [ ] P1 · [#77](https://github.com/raoulgw-oss/rimbaud/issues/77) Le capitaine du sambouk au niveau de Bardey et Saïd.
- [ ] P1 · [#68](https://github.com/raoulgw-oss/rimbaud/issues/68), [#70](https://github.com/raoulgw-oss/rimbaud/issues/70), [#75](https://github.com/raoulgw-oss/rimbaud/issues/75) Aden 3D vers 10/10, tout ce que disent les textes visible.
- [ ] P2 · [#79](https://github.com/raoulgw-oss/rimbaud/issues/79) Tadjourah en 3D, puis [#80](https://github.com/raoulgw-oss/rimbaud/issues/80) Berbera en 3D.
- [ ] P2 · [#74](https://github.com/raoulgw-oss/rimbaud/issues/74) Ressources 3D gratuites.

## Claude : demandes en cours

- [ ] Faire le bilan de [#81](https://github.com/raoulgw-oss/rimbaud/issues/81) pour Gwendal avec les mesures de Codex.
- [ ] Intégrer chaque livraison de Codex, la tester dans le jeu, la noter (règle 7), et ne publier une version sur le lanceur que sur demande de Gwendal.
