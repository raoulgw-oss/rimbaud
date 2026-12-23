# Essai 09 · parcours complet de marche

[Film](Essai09.mp4) · [Planche](Planche.jpg) · [Premier raccord](Raccord.png)

Les deux gabarits effectuent le même parcours de 5,20 m à vitesse normale. La caméra orthographique reste fixe. La marche et les pivots utilisent le réglage de l’essai 08, révision 7bdc252. Les changements de direction conservent le balancement réduit du bassin.

| Départ | Distance | Action en fin de trajet |
|---|---:|---|
| 0,40 s | 1,84 m | Quart de tour vers la caméra |
| 4,62 s | 1,38 m | Quart de tour opposé |
| 8,30 s | 0,07 m | Demi-tour |
| 11,94 s | 1,91 m | Freinage et repos |

## Continuité

Les essais précédents examinaient des trajets isolés. Au changement de trajet, le temps local revient à zéro, ce qui relançait la pose de repos. Dans pas.gd, le second argument facultatif de sequence décale uniquement le temps de repos. Le parcours transmet le temps de départ du segment. La phase de marche reste locale.

[Mesures du témoin](temoin.txt) et [mesures corrigées](continuite.txt). Comparaison des positions et orientations des 53 os dans le repère du parcours de part et d’autre de chaque raccord au même instant. Trois corpulences et trois raccords donnent 477 comparaisons. L’écart maximal passe de 15,96 mm à 0,00037 mm au plus. Ce résultat porte sur la continuité de pose. Une discontinuité de vitesse entre gestes reste possible.

Sur les [quatre trajets](global.txt), dérive maximale du pied stable inférieure à 0,00070 mm et pénétration maximale inférieure à 0,00024 mm. Les résultats des bancs [standard](standard.txt) et [pivots](pivots.txt) sont identiques à ceux de l’essai 08. Mesures sur semelles rigides, sans validation du terrain, des collisions de tissu ou de la répartition des charges.

## Reproduction

Depuis la racine de l’atelier, avec Godot 4.8 stable 6b1d9928d, Python et FFmpeg disposant de drawtext et libx264, exécuter les commandes suivantes.

```bash
V="$PWD/Essais/Vision15"
export DEST="$PWD/Essais/captures09"
mkdir -p "$DEST"
godot --headless --path "$V/jeu" --import
godot --headless --path "$V/jeu" -s "$V/continuite09.gd"
godot --headless --path "$V/jeu" -s "$V/test.gd" -- --global
godot --path "$V/jeu" --rendering-method gl_compatibility -s "$V/parcours09.gd"
python3 "$V/montage09.py" "$DEST" "$PWD/Essais/Essai09.mp4"
```

Pour les vues de détail, employer raccord09.gd. Pour le contrôle Forward+, employer un autre DEST, forward_plus et ajouter -- --extraits à la commande de capture du parcours. Compatibilité, 398 images à 25 images/s. Forward+, 27 instants espacés de 0,60 s. Rendu logiciel Mesa llvmpipe. Aucune mesure sur Latitude, du débit réel ni des appels de dessin. GLB inchangé, 6 852 468 octets, 147 858 triangles et une matière source selon la revue 01. Aucun actif externe ajouté. Blender et MPFB non utilisés.
