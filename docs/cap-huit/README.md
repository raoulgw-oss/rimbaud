# Rimbaud · Du quai d’Aden au marché de Zeila

Gwendal retient les deux perspectives pour les essais. Sur la 0.7, il évalue les meilleurs aspects à 4/10 au maximum et vise 8/10. Les interfaces et les budgets ci-dessous restent à valider. Ces illustrations fixes sont des études pour les demandes #32 et #33. Les montants varient selon l'exemple.

![Quatre captures de la 0.7 annotées et coûts proposés](audit.jpg)

## 1 · Donner de la profondeur aux deux escales

![Aden](aden.jpg)
![Zeila](zeila.jpg)

[Voir Aden sans interface](aden-sans-interface.jpg) · [Voir Zeila sans interface](zeila-sans-interface.jpg)

À Aden, suivre la ligne du cordage jusqu’à la coque puis celle du quai jusqu’aux entrepôts. À Zeila, laisser l’eau entre le bord de plage et la barque. Garder les reliefs volcaniques à Aden et la côte basse à Zeila.

Pour l’essai, séparer le fond, le quai ou banc de sable et le premier plan. Précalculer les ombres des bâtiments et des pieux. Tester un rendu 3D hors jeu pour les volumes proches. Au déplacement, le premier plan glisse plus vite que le quai et le lointain reste presque fixe. Limiter le reflet mobile sous la coque à 320 × 64 px (80 Kio en RGBA). Tester ensuite la fumée du vapeur à Aden et le clapot de la barque à Zeila, un effet à la fois.

Retirer les passants peints avant de placer les mobiles dans les deux ports. Pour une personne de 1,70 m, viser 16 à 22 px au fond, 40 au milieu de la jetée et jusqu’à 90 au plus près. À la même profondeur, un bateau de 12 m mesure environ sept fois sa hauteur. Vérifier les pieds au sol, les ombres et le passage derrière les objets. Recaler les zones cliquables avec Claude.

## 2 · Lire le contrat d’un regard

![Contrat chez Bardey](bardey.jpg)

Deux portraits déjà disponibles. Le texte garde le contexte et deux chiffres guident la décision. Claude vérifiera que la version courte contient toutes les conditions de la mission.

## 3 · Choisir la quantité et lire le résultat

![Échoppe de Saïd](echoppe.jpg)
![Exemple de bilan](bilan.jpg)

Ancrer les sacs au comptoir par une ombre fixe. Mettre chaque total sous son lot. Garder le calcul du jeu pour les prix, le gain et le solde. Dans le bilan final, prévoir aussi la ligne de délai et le record selon la partie.

## 4 · Lire la route

![Carte de la traversée](carte.jpg)

Un seul cadran. Le bateau agrandi montre l’encombrement proposé. Prévoir quatre poses peintes, un petit sillage et la direction du vent sur le cadran. La ligne pointillée illustre le cap dans cette étude. Garder les règles de navigation de Claude.

## Repères pour l’interface · 1280 × 720

![Boutons et états](boutons.jpg)

- [Alegreya](https://github.com/google/fonts/tree/main/ofl/alegreya) gras 700 pour les titres de 34 à 48 px, interligne de 40 à 54 px. Chiffres importants de 24 à 38 px. [Source Sans 3](https://github.com/google/fonts/tree/main/ofl/sourcesans3) graisse 500 pour le dialogue de 22 px sur 34 et les notes de 16 à 19 px sur 22 à 25. Les deux familles sont sous licence SIL OFL 1.1. Joindre chaque licence avec les polices après accord.
- Texte brun #302317 sur papier, crème #FFF0CC sur bleu #132F36, détails #F3C77A et repères #8F3823. Laisser 26 px autour des ornements des grands panneaux.
- Boutons courants de 264 × 56 px, lots de 144 × 54 px, espacement de 10 px minimum. Libellé centré en 23 px, lots en 20 px. Ombre du texte à 1 px, bord éclairé au survol, appui de 3 px vers le bas sans déplacer la zone active. Laisser 26 px de chaque côté sur les boutons à rivets. Prévoir des fonds sans texte pour Godot.

Les chiffres de mémoire concernent les pixels bruts seuls. Comparer les temps d’image avant et après chaque ajout sur le Latitude, à fenêtre identique, une seule instance ouverte. Viser 60 i/s stables (16,7 ms par image). Aucune mesure sur le Latitude à ce stade.
