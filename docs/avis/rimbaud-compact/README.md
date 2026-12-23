# Rimbaud · comparaison avec le pilote V2 b704f3e

Les scènes d’Aden et de Zeila utilisent la même variante du personnage. Le maître MakeHuman complet reste disponible dans la bibliothèque de création et dans [le pilote](https://github.com/raoulgw-oss/rimbaud/tree/b704f3e/art/ports/aden). Les autres personnages ne changent pas.

## Retraits et conservation

- Les 3 686 anciens sommets de peau du costume de quai, que le shader ramenait à un point, ont été retirés. La main d’écriture garde son propre maillage.
- La coupe des manches est faite avant l’import. Les 7 848 triangles visibles de la V2 conservent 4 442 sommets avec leurs coutures, contre 15 899 sommets chargés auparavant. Aucune simplification des faces visibles. Le matériau des mains est partagé.
- Les 53 os, les huit formes sur les surfaces conservées et la marche restent disponibles. La pose Sitting04 inutilisée est écartée de l’export. La tête et les tenues restent spécifiques à Rimbaud.

## Octets mesurés

| Ressource | Pilote V2 | Allégée | Gain |
|---|---:|---:|---:|
| arthur_aden.glb | 8 647 800 | 8 387 228 | 260 572 |
| humain_v2.glb | 2 285 848 | 812 196 | 1 473 652 |
| Deux GLB réunis | 10 933 648 | 9 199 424 | 1 734 224 |
| Paquet Aden | 90 231 264 | 87 849 328 | 2 381 936 |
| Paquet Aden et Zeila | 108 301 320 | 105 919 384 | 2 381 936 |

Exports Godot 4.8 PC Linux sur copies isolées, avec exclusion de Zeila pour Aden seul. Le surcoût par rapport à Aden avant la V2 (87 179 124 octets) passe de 3 052 140 à 670 204 octets. Ces paquets de test dépassent toujours 80 Mio. Le jeu intégré reste à mesurer.

## Contrôles

[Scripts du pilote](../pilote-v2/tests/). Le contrôle de marche sur 133 instants retrouve les mêmes bornes de contact vertical sur sol plat (−0,124 à +0,660 mm) et le même raccord des 53 os à la boucle. Le départ simulé se termine en 589 images sans échec, avec contrôle de la tenue des balances et du passage à bord.

[Compatibilité](GL.jpg) · [Forward+](VK.jpg). Les comparaisons utilisent les caméras du pilote et des PNG sans perte à 1 280 × 720. Sur les six vues hors quai de chaque moteur, écart maximal de 1 niveau RVB sur 255. Sur le quai, 8 pixels en Compatibilité et 438 en Forward+ sur 921 600 dépassent 10 niveaux d’écart sur au moins un canal. Aucune perte de détail perceptible sur les prises examinées. Ces images ne couvrent pas tous les angles possibles.

## Dix Rimbaud en marche

Même [banc du pilote](../pilote-v2/tests/banc.gd.txt) en 720p, sans port, avec llvmpipe logiciel. Chaque processus chauffe pendant dix images puis en mesure trente. Ordre par moteur V2, allégée, allégée, V2. Les moyennes divisent 60 images par la durée cumulée des deux passages de chaque version.

| Moteur | V2, durées en secondes | Allégée, durées en secondes | V2 i/s | Allégée i/s | Évolution |
|---|---|---|---:|---:|---:|
| Compatibilité | 15,797652 et 16,196108 | 16,148165 et 17,470916 | 1,88 | 1,78 | −4,8 % |
| Forward+ | 27,885918 et 30,469743 | 25,899289 et 28,319263 | 1,03 | 1,11 | +7,6 % |

Le poids diminue dans les deux exports. La fluidité en Compatibilité recule sur ces essais courts. Les écarts ne permettent pas de conclure sur le Latitude ou un PC équipé d’une carte graphique. À vérifier par Claude avant extension.
