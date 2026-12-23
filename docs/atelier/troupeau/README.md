# Aden · Débarquement du troupeau

Le jeu décide quand la vente est acquise. Sur la scène du port à quai, appeler
`scene.debarquer_moutons(10)` **avant** la remise à zéro de la cargaison
et avant le test de visibilité du sambouk. Le port reprend les poses à bord,
masque le lot du bateau et anime son équivalent à terre. Le jeu peut ensuite
continuer à appeler `montrer_a_bord("moutons", 0)`.

- Même quantité répétée sans effet sur la marche. De 1 à 10 bêtes.
- Retour à Aden après livraison, appeler `scene.debarquer_moutons(10, true)`.
  Sans lot de même taille sur le pont, le placement direct est automatique.
- `scene.debarquer_moutons(0)` retire le parc. Un nouveau chargement positif
  le retire aussi. Pas de gestion de plusieurs troupeaux simultanés.
- Parc à l’ouest de la passerelle, x de −7,4 à −3,35 et z de 4,96 à 7,54.
  Le joueur déjà dedans peut sortir. La caméra peut le survoler.
  À vérifier avec le trajet des PNJ et les marqueurs de la branche intégrée.

Le maillage somali du pont est partagé. Le shader anime les pas selon la
distance parcourue, en excluant le disque de contact du modèle. Après l’arrivée
les trajectoires sont libérées. Le shader conserve respiration et mouvements de tête.

## Contrôle isolé

Godot 4.8, 1280 × 720, Mesa logiciel. Lancer depuis le projet d’essai avec
`DEST=/tmp/quai- godot --rendering-method gl_compatibility -s res://docs/atelier/troupeau/controle.gd`
puis avec `forward_plus` et un préfixe distinct. Créer le dossier de destination
au préalable. Caméra fixe par vue, temps simulé 0, 6, 14, 19 et 36 secondes.
Le témoin garde le lot à bord. Les vues comparent la situation avant livraison
à la descente et à l’arrivée. Le contrôle de proximité échantillonne les centres
toutes les 50 ms. Il ne garantit pas l’absence de contact entre maillages.
Aucune mesure de débit sur Latitude ni validation du scénario complet.

## Seconde passe · appuis et laine

[Compatibilité](appuis.jpg) et [Forward+](appuis-vk.jpg). À gauche, e0306bc.
À droite, même passage à 6 s et deux angles à 36 s, dont le nouveau contrechamp.
Les disques opaques du maillage sont neutralisés à la hauteur de 11 mm.
Revoir cette cote si le modèle change. Les sabots conservent leur animation.
Les deux lots utilisent le support et la matière des contacts du port.
Seul le lot visible ajoute une passe de dessin. Les matrices restent fixes au repos.

Sur Godot 4.8 Compatibilité logiciel, `cout.gd` désactive, active puis désactive
les contacts seuls. Avec dix animaux sur le pont, 33 → 34 → 33 appels et
148 357 → 148 377 → 148 357 primitives. Dans le parc, 173 → 174 → 173 appels
et 523 532 → 523 552 → 523 532 primitives. Ces compteurs ne mesurent ni le temps
de calcul du shader ni la fluidité sur Latitude.

## Circulation entre le parc et les boutiques

[Compatibilité](circulation.jpg) et [Forward+](circulation-vk.jpg).
À gauche, quatre passants pouvaient traverser le parc de 2342348. À droite,
les trois files du quai contournent ensemble la clôture pour ne pas se rabattre
sur la file qui longe les boutiques. Le port conserve les trajets initiaux
quand il n’y a pas de troupeau à terre.

À la livraison, le passage se dégage progressivement pendant cinq secondes
avant l’apparition des barrières. Au chargement d’une livraison déjà faite,
le détour est immédiat. La caméra reste libre. La commande du jeu est inchangée.

Lancer `circulation.gd` comme `controle.gd`. Quatre vues à heures simulées fixes,
puis 1 601 points par voie, tous hors du rectangle bloqué élargi de 40 cm.
Pour le passant 5 sur 120 pas de simulation de 50 ms, trajet de 6,292 m et
distance déduite du cycle de marche de 6,292 m en Compatibilité. Le déplacement
maximal du centre est de 6,42 cm par intervalle. Le test compare la cadence
et le déplacement du corps. Il ne mesure pas le glissement de chaque semelle,
les collisions entre passants ou les acteurs ajoutés par le scénario.

## Livraison après des pertes en mer

[Compatibilité](pertes.jpg) et [Forward+](pertes-vk.jpg). À gauche, ba34284.
À droite, le correctif. En haut, aucune bête vivante après la traversée.
Au centre, sept survivants six secondes après la livraison. En bas, même lot
à trente secondes. La quête fournit le nombre de survivants. Le moteur retire
le lot du pont même si aucun ne survit. Si le nombre diminue, les survivants
partent des premières places du lot existant. Les autres disparaissent lors
du décompte. Il n’y a pas de simulation de la mortalité pendant la traversée.

Exécuter `survivants.gd` avec Godot 4.8 comme le contrôle précédent.
Le test couvre les onze quantités de 0 à 10 après un chargement de dix,
puis compare les 55 poses finales des groupes de 1 à 10 à celles du placement
immédiat. Il vérifie la clôture, le rappel sans doublon et le passage
aller-retour entre la passerelle et le comptoir de Saïd en pas de 8 cm au plus.
Ces essais appellent la scène directement. Le déclenchement par la quête,
la sauvegarde sur disque et les acteurs du scénario restent à tester ensemble.
