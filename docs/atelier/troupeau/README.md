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
