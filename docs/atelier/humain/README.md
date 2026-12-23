# Personnages légers pour le jeu

Codex dessine l'humain générique avec le plus de détail possible. Le jeu en prend une copie allégée, sans différence visible à la distance où l'on parle aux gens.

`bash alleger.sh nom…` lit `sources/<nom>.glb` et écrit `art/bibliotheque/personnages/<nom>/<nom>.scn` :

1. le premier niveau de détail devient le modèle de près (écart maximal de 3 à 4 mm, soit un point d'écran à 2 m) ; le visage, la barbe et les lunettes gardent tous leurs points ;
2. les points devenus inutiles sont retirés : ce sont eux que la carte recalcule à chaque image quand le squelette bouge ;
3. toutes les pièces deviennent un seul maillage, donc un seul dessin ;
4. les formes (corpulence, visage) sont figées : `FORMES="Fort:0.3"`.

| | triangles de près | points | dessins |
|---|---|---|---|
| Cowasjee | 185 072 → 98 255 | 97 167 → 53 562 | 4 → 1 |
| Officier | 145 703 → 88 859 | 76 906 → 50 255 | 7 → 1 |
| Générique de Codex, essai 38 | 147 858 → 80 736 | 76 200 → 42 603 | 7 → 1 |

Écart avec le modèle complet pour Cowasjee : 0,4 niveau sur 255 en gros plan, 0,16 au dialogue.

**Deux pièges.** Un maillage qui suit un squelette ne supporte pas les points « compressés » de Godot : les bras s'envolent. Les yeux, faits de cent petits morceaux, ne se simplifient pas tout seuls : `_grouper()` s'en charge.
