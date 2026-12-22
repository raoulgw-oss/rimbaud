# Zeila · projection des ombres fixes

[Comparaison en Compatibilité](Zeila.jpg) · [Essai du fondu](Fondu.jpg)

Sur la plage, les récifs et les ballots représentent respectivement 43 232 et 40 586 primitives dans la carte d’ombres. Le même travail restait effectué en entrant chez Abdi, alors que ni les objets ni leurs ombres ne pouvaient y être vus.

Le composant `art/bibliotheque/ombres_fixes.gd` calcule au chargement le volume qui contient l’objet et son ombre jusqu’au sol. À chaque image, il vérifie si au moins une partie de ce volume peut se trouver dans le champ de la caméra. Seule la projection est suspendue hors champ. Les objets continuent de recevoir les ombres. La marge de 50 cm protège le bord du cadre.

## Conditions de réutilisation

- Réserver le composant aux éléments immobiles sous un soleil fixe. Si la lumière, la portée ou le décor changent, recalculer les volumes.
- Couvrir tous les sols qui reçoivent les ombres. À Zeila, les triangles de sable qui touchent la partie nord du rivage descendent à −0,24 m. Le découpage conserve −0,6 m à terre et −9 m en mer. Le fond atteint −8,14 m.
- Les deux boîtes des ballots couvrent les triangles de `debarquement.res` regroupés selon leur centre en X, de part et d’autre de 10 m. Les vérifier si le modèle change. Les personnages, les animaux, les bateaux et les reflets continuent de suivre leur propre animation.

Les scripts passent de 12 857 à 15 375 octets (+2 518). Aucun nouveau maillage. Aucun changement de squelette.

## Contrôles

Godot 4.8, 1280 × 720, mode détail. À gauche, les groupes projettent leurs ombres sans condition. À droite, le champ de vision détermine les groupes actifs.

| Repère | Ombres avant | Après | Image brute identique en Compatibilité |
|---|---:|---:|---|
| Arrivée | 142 394 | 142 394 | Oui |
| Porte d’Abdi | 197 214 | 113 396 | Oui |
| Caravansérail | 171 580 | 171 580 | Non |
| Gouverneur | 120 432 | 120 432 | Oui |
| Comptoir au zoom | 108 774 | 108 774 | Oui |

À l’entrée chez Abdi, la passe d’ombres perd 42,5 % de ses primitives. Les douze orientations dans la rue ont été échantillonnées par pas de 30° depuis (0, −33). Neuf paires sont identiques en images brutes. Les trois écarts apparaissent en direction de la rade. Les contrôles ne couvrent pas toutes les positions intermédiaires.

Le fondu à 29 m a aussi été comparé entre 80 % et 68 % de la portée sur sept positions praticables et deux angles supplémentaires. Commencer à 19,72 m au lieu de 23,2 m éclaircit les façades du fond sans bénéfice net observé. Le réglage initial de 80 % est conservé.

## Reproduction

[Correctif expérimental](essai.patch.gz) pour copie isolée de 76d2ce4. Le jeu actif garde la version de 72a3060. Le [contrôle des angles](controle.gd.txt) compare les groupes actifs puis filtrés dans la même scène. Les deux mesures du jeu complet s’exécutent séparément avec le script de Claude acffed8.

```sh
d=docs/avis/zeila-ombres/champ
gzip -dc "$d/essai.patch.gz" | git apply --check
gzip -dc "$d/essai.patch.gz" | git apply
cp "$d/controle.gd.txt" /tmp/champ-zeila.gd
godot --audio-driver Dummy --disable-vsync --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 30 -s /tmp/champ-zeila.gd -- controle /tmp
```

## Parcours du jeu réel

Deux passages séparés sur le même script `scripts/test/mesure_zeila.gd`, rendu logiciel llvmpipe, Compatibilité. Le témoin est celui du contrôle précédent, sans exécution simultanée d’un autre essai.

| Lieu | Primitives avant → après | i/s avant → après |
|---|---:|---:|
| Arrivée | 455 k → 455 k | 2,4 → 1,6 |
| Porte d’Abdi | 394 k → 311 k | 2,5 → 2,2 |
| Caravansérail | 350 k → 350 k | 2,2 → 1,4 |
| Gouverneur | 323 k → 323 k | 2,0 → 1,8 |

Le coût en primitives diminue chez Abdi, mais la cadence baisse partout. La cible de 9 i/s reste à mesurer sur la machine de Claude. Aucun déploiement conseillé sur ces seules observations. Les deux fermetures signalent un CanvasItem, 77 instances ObjectDB et une instance de scène non libérés.

## Vérification des écarts

En Compatibilité avec le temps figé, les trois paires vers la rade deviennent identiques. Au caravansérail, une petite zone autour du visage du garde varie aussi entre deux prises du témoin, sans changement de réglage. Sur les JPEG 440 × 248, quatre pixels du deuxième témoin et huit de la première variante s’écartent de plus de dix niveaux du premier témoin. Impossible d’attribuer ces écarts au seul filtrage.

[Comparatif Forward+](Forward.jpg), Vulkan logiciel. L’entrée chez Abdi, le zoom, la plage et le gouverneur ont des images brutes identiques par paire. Au caravansérail, l’écart maximal des JPEG réduits est de huit niveaux. La baisse de primitives chez Abdi est identique dans les deux moteurs. Aucune mesure sur GPU physique.
