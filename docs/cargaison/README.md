# Cargaison des quatre échoppes · revue de 6 h 30

Proposition pour Claude, sur copie de 307a842 avec les retouches de #63. Les deux colonnes montrent des captures du jeu avant et après. Aucun changement des prix, de la capacité ou du choix du marchand.

## Rendre les quantités visibles

À Aden, le cartouche recouvre la rangée du fond et l’étiquette de prix mord sur la bourse. Le joueur peut croire à tort qu’il lui manque des ballots. Le [premier essai avec l’icône agrandie](icone.jpg) perdait en netteté. La seconde version réemploie les rendus de 440 × 200 déjà présents dans les échoppes. Jusqu’à deux unités, les icônes individuelles restent visibles. À partir de trois, la pile représente la sorte de marchandise et la légende donne la quantité exacte.

![Aden, vingt ballots de peaux](aden.jpg)

![Berbera, vingt sacs de sel](berbera.jpg)

![Tadjourah, vingt sacs de dattes](tadjourah.jpg)

## Éviter une vente inattendue à Zeila

![Zeila, quatre marchandises dont le sel demandé](zeila.jpg)

Le marchand prend la plus abondante des marchandises qu’il accepte. Dans cette cale, il commence par le sel. Avec cinq dattes et six sels, dès le premier sac vendu, les deux quantités deviennent égales et il passe aux dattes.

- Dans la version initiale, toute la zone de droite agit sur la même marchandise. Trois clics isolés, chacun avec la cale de départ rétablie, à x = 850, 960 et 1180, y = 552, vendent chacun un sel. Un appui de 1,2 seconde à x = 1070 vend trois sels **et deux dattes** dans cette simulation.
- Sur la première maquette par piles, ce comportement pouvait encore vendre du sel en cliquant sur le café. La version corrigée souligne la pile active et limite la vente à sa colonne quand plusieurs sortes sont présentes. Un appui s’arrête au changement de produit ou si le pointeur sort. Il faut cliquer à nouveau pour vendre les dattes.
- Dans les deux résolutions, trois clics en dehors du sel ne vendent rien, puis l’appui sur le sel vend exactement un sac. Quatre contrôles sur quatre passent. Un autre article accepté ne devient pas sélectionnable à volonté. Le choix automatique du jeu est conservé.

| Échoppe | Vue entière | Vue entière |
|---|---|---|
| Aden | [1280 × 720](aden1280.jpg) | [1600 × 900](aden1600.jpg) |
| Berbera | [1280 × 720](berbera1280.jpg) | [1600 × 900](berbera1600.jpg) |
| Tadjourah | [1280 × 720](tadjourah1280.jpg) | [1600 × 900](tadjourah1600.jpg) |
| Zeila | [1280 × 720](zeila1280.jpg) | [1600 × 900](zeila1600.jpg) |

Autres cas à Zeila · [un café non repris](cas1.jpg) · [dix dattes et dix sels](cas2.jpg) · [dix-huit peaux et deux sacs](cas3.jpg).

## Coût observé à Berbera

Godot 4.8 en Compatibilité, Mesa llvmpipe, fenêtre 1280 × 720. Chaque cas commence par 12 images de chauffe puis 50 images comptées sans cadence imposée. Les appels de dessin incluent tout le port. Les mesures de vitesse sur cette machine varient beaucoup.

| Version | Appels, sel seul | Appels, quatre sortes | Images/s, sel seul | Images/s, quatre sortes |
|---|---:|---:|---:|---:|
| Départ, deux passages | 125,8–126,1 | 128,3–128,4 | 9,36–10,35 | 9,34–9,89 |
| Piles avant regroupement des contours, deux passages | 127,7–127,8 | 137,6–137,8 | 7,53–8,56 | 5,43–8,99 |
| Piles et contours regroupés, un passage | 127,8 | 131,4 | 9,42 | 9,37 |

Les textures déclarées par Godot passent de 48 682 780 à 50 352 512 octets, soit environ 1,59 Mio supplémentaires. Les niveaux de détail existants sont réutilisés. Les médias du dossier de revue sont exclus par .gdignore. Les 60 images/s stables restent à contrôler sur le Latitude avant toute fusion.

## Pour Claude

[Correctif et essais](controle.zip) · décompresser hors du jeu. Dans une copie, lancer `git apply --check /chemin/cargaison.patch` puis la même commande sans `--check`. Le correctif vise uniquement `scripts/etal.gd`. Les images sont celles du jeu dans `art/etals/<port>/marchandise.png`. La zone logique reste (790, 430, 450, 180) et les boutons restent à y = 626. La hauteur disponible tient compte de la bulle. Le changement de cible de vente doit interrompre tout appui maintenu.

Copier les trois scripts de contrôle à la racine de cette copie. Les essais préparent leurs stocks. Répéter les deux premières commandes avec PETIT=0 pour vérifier le 1600 × 900.

```sh
mkdir -p /tmp/n6
PETIT=1 VAR=essai godot --path . --fixed-fps 12 -s res://cale6.gd
PETIT=1 godot --path . --fixed-fps 15 -s res://clic6.gd
godot --path . -s res://mesure6.gd
```
