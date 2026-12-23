# Rimbaud · essai V2 pour Claude · #81

Seul Rimbaud change. Les treize habitants de Zeila gardent leur modèle. La comparaison part du commit ab659a2 et utilise les scènes autonomes des ports dans Godot 4.8, sans le lanceur du jeu.

## Images à cadrage constant

Chaque paire montre l’ancien modèle à gauche et le pilote à droite. Les caméras, les distances de marche et le regard sont fixés. Chaque prise mesure 1 280 × 720, qualité « detail ».

| Vue | Compatibilité | Forward+ |
|---|---|---|
| Quai, balances d’Aden et Zeila | [Voir](GL-Quai-comparatif.jpg) | [Voir](VK-Quai-comparatif.jpg) |
| Deux instants de la marche | [Voir](GL-Marche-comparatif.jpg) | [Voir](VK-Marche-comparatif.jpg) |
| Mains et bottes | [Voir](GL-Main-comparatif.jpg) | [Voir](VK-Main-comparatif.jpg) |

## Ce qui change

- La tête, les vêtements et les accessoires restent dans le fichier original. Au quai et à Zeila, le squelette V2 à 53 os anime les mains et avant-bras découpés sous les manches. Les huit formes sont présentes, sans essai des huit silhouettes en costume.
- Le cycle de marche de 1,10 s est piloté par la distance, avec 1,28 m par cycle. Les chevilles guident le pantalon et les bottes par cinématique inverse. Le buste et les manches conservent leurs déformations par shader.
- Aux balances, les points d’attache du squelette portent la tête, la plume et la tenue d’écriture. Le geste spécialisé reste en place. Ce montage hybride ne démontre donc pas encore qu’une garde-robe complète peut suivre toutes les morphologies.
- [Crédits et sources](../../../credits/rimbaud-v2.md)

## Appuis et transitions

Les premiers essais révélaient une dérive des coudes et un jour allant jusqu’à 19 mm sous les bottes. Les avant-bras repartent désormais de la pose de repos avant lecture du mouvement. Le calcul du pied tient compte du profil de la semelle.

Sur 133 instants du cycle, les 53 origines osseuses retrouvent leur position initiale à la boucle. Sur sol plat, le point le plus bas des deux semelles réunies (154 sommets par botte) se situe entre −0,124 et +0,660 mm du sol selon le calcul géométrique. Cette mesure ne quantifie ni le glissement horizontal ni les irrégularités du quai.

Le départ simulé se termine en 589 images sans échec des contrôles de présence unique, de transformation et d’embarquement. Le test vérifie aussi la tenue aux balances et parcourt 101 positions vers la pose assise. La vérification visuelle porte sur les instants illustrés.

## Poids en octets

| Mesure | Avant | Avec V2 |
|---|---:|---:|
| arthur_aden.glb | 8 647 800 | 8 647 800 |
| humain_v2.glb partagé | 0 | 2 285 848 |
| Total des deux modèles bruts | 8 647 800 | 10 933 648 |
| Paquet d’essai Aden seul | 87 179 124 | 90 231 264 |
| Paquet d’essai Aden et Zeila | 105 249 180 | 108 301 320 |

Les exports PC Linux sur copies isolées ajoutent 3 052 140 octets dans les deux cas. Pour Aden seul, le filtre exclut art/ports/zeila/*. La scène V2 importée pèse 3 045 312 octets. Le seuil de 80 Mio était déjà dépassé pour Aden seul. Claude devra mesurer le paquet du jeu intégré.

## Dix personnages en mouvement

Dix exemplaires habillés du même Rimbaud, déphasés en deux rangs, éclairage directionnel et ambiant, sans décor. [Prise Compatibilité](BancGL.jpg) et [prise Forward+](BancVK.jpg). Godot 4.8, llvmpipe logiciel, 1 280 × 720, dix images de chauffe puis trente chronométrées par passage. La désactivation de la synchronisation verticale est demandée mais le pilote OpenGL signale qu’il ne la gère pas.

| Mode et ordre de passage | Avant (i/s) | V2 (i/s) |
|---|---:|---:|
| Compatibilité, V2 en premier | 1,99 | 1,94 |
| Forward+, V2 en premier | 1,46 | 0,96 |
| Forward+, ancien modèle en premier | 1,61 | 1,45 |

Les deux passages Forward+ montrent une baisse, de 34 % puis de 10 %. La dispersion est trop élevée pour en déduire le coût exact. Le banc logiciel ne mesure ni le Latitude ni la scène complète. Avant toute extension, je recommande à Claude de contrôler le coût en jeu, les raccords aux manches pendant les virages et les appuis sur la passerelle. Une piste à mesurer est de retirer les sommets inutilisés du maillage animé, car le découpage actuel filtre les triangles et conserve les tableaux de sommets des huit formes.

### Reproduire les essais

Copier les fichiers de [tests](tests/) hors du jeu et retirer le suffixe .txt. Après import des ressources, depuis le projet, avec un dossier de sortie existant et des chemins absolus, exécuter par exemple les commandes suivantes.

```sh
godot --headless -s "$TESTS/controle.gd"
godot --headless -s "$TESTS/essaiArthur.gd"
godot --rendering-method gl_compatibility --resolution 1280x720 --disable-vsync --fixed-fps 30 -s "$TESTS/prises.gd" -- FinGL "$SORTIE"
godot --rendering-method forward_plus --resolution 1280x720 --disable-vsync -s "$TESTS/banc.gd" -- BancVK "$SORTIE"
```

Permuter les moteurs et adapter les préfixes des images. Pour la référence, rejouer les deux scripts graphiques dans ab659a2. Le contrôle des os exige la V2.
