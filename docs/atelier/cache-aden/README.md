# Aden · réouverture du port · #85

Le cache static de programmes.gd associe le texte exact de chaque shader à une seule ressource Shader. Il est commun à aden.gd, sternes.gd et cargaison.gd. Les ShaderMaterial restent indépendants. Les sept sites utilisent des sources fixes. Ne pas y interpoler de valeurs d’animation ou de paramètres propres à chaque instance. La première compilation reste nécessaire.

[Comparaison du ponton](comparaison.jpg) en Compatibilité, témoin à gauche et cache à droite. Première ouverture en haut, réouverture en bas. Les comparaisons numériques utilisent les PNG d’origine avant montage.

## Reproduction

Copier cycles.gd.txt et reprises.gd.txt en dehors du jeu avec extension .gd. Sur le projet déjà importé, Godot 4.8, utiliser un dossier de sortie existant et un préfixe distinct pour chaque essai.

```
DEST=/tmp/aden- godot --path . --audio-driver Dummy --fixed-fps 30 --rendering-method gl_compatibility -s /tmp/cycles.gd
godot --path . --audio-driver Dummy --fixed-fps 30 --rendering-method gl_compatibility -s /tmp/reprises.gd
```

Le premier test charge la PackedScene avant le chronomètre, mesure ensuite de l’instanciation à la première image dessinée et libère la scène avant de la rouvrir. Le second recharge la scène à chaque tour et vérifie que les identifiants des programmes restent les mêmes. Ces essais isolés avec rendu logiciel ne mesurent ni la traversée, ni le temps total d’écran noir du jeu, ni les performances du Latitude.

## Résultats logiciels

Godot 4.8 llvmpipe. Quatre lancements par version après amorçage, ordre cache/témoin/témoin/cache puis inverse. Temps en ms.

| Version | Premières images | Médiane | Réouvertures | Médiane |
|---|---|---:|---|---:|
| Témoin 7b25d3c | 1946, 2037, 2458, 3654 | 2247,5 | 1409, 1559, 2345, 3464 | 1952 |
| Cache | 3242, 2661, 4189, 2506 | 2951,5 | 722, 1083, 1701, 1072 | 1077,5 |

Réouverture plus rapide dans cette série, première ouverture médiane plus lente de 704 ms. Dispersion importante. Demande de contrôle sur Latitude avec préparation pendant la traversée avant toute conclusion. En Forward+ logiciel, un seul couple, première ouverture 27976 → 44360 ms et seconde 15190 → 7486 ms, cache essayé en premier.

Première image identique octet pour octet dans chaque mode. Deuxième image différente sur 8016 pixels en Compatibilité, tous identiques à la première vue avec le cache, sur le tablier. En Forward+ 7325 pixels différents à la réouverture, origine exacte non isolée. Les 24 blocs texte des shaders sont inchangés. Aucune modification des placements.
