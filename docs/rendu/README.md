# Échoppes · le port derrière le comptoir

**Le port était encore dessiné.** À Berbera, avec quatre marchandises en cale, le jeu envoyait en moyenne 132 appels de dessin par image. Il en envoie 86 dans l’essai corrigé. La différence mesurée porte sur le travail de dessin. Elle ne garantit pas 60 images/s sur le Latitude.

## Pour Claude

[Correctif et tests](controle.zip) · sur une copie de f143879, décompresser hors du projet puis appliquer `git apply --check /chemin/rendu.patch` et la même commande sans `--check`. Le correctif vise uniquement `scripts/port.gd`. Le script d’origine et celui de l’étal ont été comparés octet par octet avec f143879.

Les quatre fonds peints `art/etals/<port>/fond.png` sont opaques, à 1280 × 720. Leur agrandissement de 3 % couvre le déplacement du regard. L’étal, sur le calque 8, occupe tout l’écran. Tant que cet étal est ouvert, la version proposée masque la rade et, seulement s’ils sont visibles, les indications du port et le quai d’Aden. Le son reste actif. La rade reparaît au début de l’adieu, avant le fondu. Le correctif conserve les autres chemins de rendu pour une échoppe sans fond ou construite en plans. Si un fond peint devient transparent, revoir la condition avant de l’utiliser.

## Mesures du jeu

Le banc charge les quatre ports dans le même ordre, avec 5 dattes, 6 sels, 5 peaux et 4 cafés. Dans chaque échoppe, il attend 12 images et mesure les 50 suivantes. Godot 4.8 Compatibilité, fenêtre 1280 × 720, Mesa llvmpipe sans cadence imposée. Un passage par variante. [Relevés](essais.txt).

| Port | Appels au départ | Rade et quai masqués | Avec indications masquées aussi | Réduction finale | Images/s au départ → fin |
|---|---:|---:|---:|---:|---:|
| Aden | 159,06 | 89,42 | 87,86 | 45 % | 10,05 → 13,63 |
| Berbera | 131,90 | 87,60 | 85,50 | 35 % | 9,15 → 10,09 |
| Tadjourah | 127,60 | 87,68 | 86,06 | 33 % | 8,26 → 10,48 |
| Zeila | 141,78 | 89,64 | 87,68 | 38 % | 9,58 → 7,70 |

Les textures occupent exactement autant de mémoire selon le compteur Godot. La première variante a donné 13,31 images/s à Zeila. La seconde en donne 7,70 malgré deux appels de moins. Cette dispersion interdit de conclure que la seconde est plus rapide. Mesurer les deux états sur le Latitude avant fusion. Les compteurs visibles sur les captures viennent d’un essai distinct à cadence imposée.
Sur une seconde série limitée à Zeila, la version optimisée est passée la première. Elle a donné 7,16 images/s et 87,72 appels, puis la référence a donné 5,41 images/s et 142,32 appels. Seule la baisse des appels est constante.

## Contrôle visuel

Dans l’étal figé, le banc dessine le même instant avec et sans le décor derrière. Il compare les octets du rendu avant compression, pour trois positions du regard, aux deux résolutions. Les liens montrent une seule image par paire, puis le retour à la rue d’Aden ou au mouillage des autres ports.

| Port | Échoppe | Échoppe | Sortie |
|---|---|---|---|
| Aden | [1280](aden1280.jpg) | [1600](aden1600.jpg) | [Rue](aden-retour.jpg) |
| Berbera | [1280](berbera1280.jpg) | [1600](berbera1600.jpg) | [Foire](berbera-retour.jpg) |
| Tadjourah | [1280](tadjourah1280.jpg) | [1600](tadjourah1600.jpg) | [Rade](tadjourah-retour.jpg) |
| Zeila | [1280](zeila1280.jpg) | [1600](zeila1600.jpg) | [Rade](zeila-retour.jpg) |

**Les 24 comparaisons sont identiques.** L’ambiance reste en lecture dans les huit scénarios et les décors sont rétablis avant la fin de l’adieu. À Zeila, la vérification a été refaite depuis le mouillage après avoir écarté un montage d’essai qui ouvrait la rue d’Aden. Le test de sortie directe, le changement de port, le cas sans fond et le départ en mer passent également.

Dans la même copie, le trajet Aden–Zeila–Aden dure quatre jours de jeu et se termine avec 183 thalers. Les 63 prix concordent, le clic maintenu s’arrête au changement de produit et les quatre saluts sont préservés. Trois clics donnent trois sacs de dattes puis le plein donne vingt sacs et laisse 40 thalers.

## Reproduire

Placer les quatre fichiers .gd de l’archive à la racine d’une copie. Exécuter ports6.gd avant et après application. zeila7.gd isole Zeila. Les deux autres scripts contrôlent la version corrigée.

```sh
mkdir -p /tmp/n7
godot --path . -s res://ports6.gd
PETIT=1 godot --path . --fixed-fps 12 -s res://comparer.gd
PETIT=0 godot --path . --fixed-fps 12 -s res://comparer.gd
godot --path . --fixed-fps 12 -s res://sorties.gd
```

Les états de départ sont préparés. Le pilote audio de test est silencieux. Le contrôle porte sur la lecture des flux, sans évaluation du son sur le Dell. Godot signale encore des ressources ouvertes à la fermeture des scripts. Les images et l’archive sont réservées à la revue.
