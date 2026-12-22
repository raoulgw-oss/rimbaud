# Zeila · temps d’image devant Abdi

Le jeu garde les ombres des habitants et le décor de 72a3060. Les deux essais ci-dessous utilisent la même scène en mémoire et ne modifient aucun modèle. Les images de contrôle sont prises après la mesure.

## Coût des silhouettes

Pour estimer le gain possible, le [test des habitants](habitants.gd.txt) désactive temporairement les quatorze silhouettes fixes en B. Dans le jeu, elles restent actives. Huit images par bloc après trois images de stabilisation, séquence A, B, B, A. Plus le temps en millisecondes est bas, mieux c’est.

| Repère | Ombres A → B en primitives | A en ms/image | B en ms/image |
|---|---:|---:|---:|
| Porte d’Abdi | 197 214 → 188 150 | 737,58 | 720,50 |
| Barque | 142 394 → 142 394 | 553,80 | 621,90 |
| Comptoir au zoom | 108 774 → 104 332 | 281,43 | 395,54 |
| Gouverneur | 120 432 → 93 527 | 249,22 | 313,23 |

Les quatre paires de PNG ont les mêmes pixels RVB. Ces vues ne couvrent ni les pieds en plein soleil ni la marche. La réduction de 2,3 % du temps devant la porte est plus petite que la variation sur la barque où le travail graphique reste identique. Aucun motif de retirer les ombres proches.

## Filtrage du décor

Le [test alterné](alternance.gd.txt) utilise le composant de 03577c2, sans appliquer le correctif au jeu. En A, le décor projette toutes ses ombres. En B, le filtre recalcule à chaque image les projections susceptibles de toucher le champ de la caméra. Le chronométrage inclut ce calcul. La porte permet de mesurer le retrait de 83 818 primitives. Au zoom de 23°, le filtre laisse la charge inchangée. Les habitants restent présents dans les deux cas.

Godot 4.8, Compatibilité, Mesa llvmpipe, 1280 × 720, temps du jeu arrêté. Chaque bloc compte 12 images après trois images de stabilisation. Les valeurs sont les médianes des 24 intervalles par variante. La première série, sans préchauffage supplémentaire, a démarré pendant la fermeture d’un essai en erreur. Seule la deuxième ajoute 15 images de préchauffage à chaque cadrage et tourne isolément.

| Série | Porte A → B en ms | Zoom A → B en ms |
|---|---:|---:|
| Première, indicative | 600,47 → 388,39 | 416,65 → 336,77 |
| Deuxième, isolée | 574,58 → 644,32 | 546,40 → 490,52 |

[Vue depuis la porte et au zoom, témoin à gauche](Abdi.jpg) · [Intervalles bruts de la seconde série](Intervalles.txt)

Les quatre paires RVB sont identiques avant compression. Aucun gain répétable. Dans la série isolée, le coût médian monte de 12,1 % à la porte alors que le nombre de primitives projetées baisse de 42,5 %. Même au zoom, où le nombre de primitives ne change pas, le temps varie de 10,2 %. Les fluctuations du rendu logiciel empêchent de conclure à une différence sur un GPU réel. Conserver le filtre en essai. Variation de poids en production pour ce lot de mesures et de captures, 0 octet.

## Refaire la mesure sans modifier la scène

Depuis la racine du projet, utiliser une copie avec les modèles de 72a3060. Le script extrait uniquement le composant de calcul dans un répertoire temporaire. Lancer un seul test à la fois.

```sh
d=docs/avis/zeila-ombres/champ
t=$(mktemp -d)
gzip -dc "$d/essai.patch.gz" | sed -n '/^+++ b\/art\/bibliotheque\/ombres_fixes.gd/,$p' | sed -n '3,$s/^+//p' > "$t/ombres_fixes.gd"
for nom in habitants alternance
do
  cp "$d/$nom.gd.txt" "$t/$nom.gd"
  godot --rendering-method gl_compatibility --audio-driver Dummy --disable-vsync --fixed-fps 30 --resolution 1280x720 -s "$t/$nom.gd" -- "$nom" "$t"
done
```

Les lignes TEMPS indiquent le repère et la variante, la moyenne en ms, les primitives d’ombre et les primitives visibles. Les lignes US donnent les intervalles individuels en microsecondes. Repères 0, 1, 3 et 4 pour la barque, la porte, le gouverneur et le comptoir au zoom.
