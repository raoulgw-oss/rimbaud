# Zeila · novembre 1880

La scène `art/ports/zeila/zeila.tscn` représente une interprétation du port et de ses trois lieux de rencontre. La disposition des maisons et les visages dessinés sont des propositions artistiques. Les planches de personnages ont été réalisées pour le projet avec génération d’images et direction artistique de Gwendal. Les portraits sont projetés sur les volumes en trois dimensions des huit personnages principaux de Zeila.

Les treize nouveaux personnages utilisent le corps hm08 de [MakeHuman](https://www.makehumancommunity.org/), Data Collection AB, Joel Palmius et Jonas Hauquier, 2020, [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/), posé avec [MPFB](https://github.com/makehumancommunity/mpfb2) dans Blender. Les costumes, accessoires, décors, effets de matière, barque et chèvre ont été construits pour Zeila.

Le capitaine reprend le maillage 46 des décors d’Aden. [Arthur](aden-arthur.md), [Righas](aden-righas.md) et le [dromadaire](aden-dromadaire.md) partagent leurs ressources avec Aden. Le dromadaire au repos conserve sa tête, son corps et le bât du modèle commun, avec les membres repliés remodélisés. Le sambouk lointain est évoqué en silhouette. Les sons viennent de l’ambiance de Zeila et des rames d’Aden.

## Intégration

Monter les paquets communs et Aden avant Zeila. Importer les ressources dans Godot 4.8. `Reperes` regroupe les vingt points du ticket 76. Les sept rencontres se déclenchent à 1,5 m. Le décor émet `repere_atteint`, `accoste` et `parti`. Le jeu pilote `attente_rade`, `arriver()`, `bloquer_marche()`, `montrer_pnj()` et `partir()`. La touche V change de vue. Les flèches dirigent la marche et le regard, le glissement sur le pavé tactile oriente le regard. F6 et F7 règlent la résolution.

La vérification porte sur la scène isolée. Les déplacements des figurants, les transitions narratives, l’achat et la vente, les voix, la carte et les performances sur machine physique restent à contrôler ou à compléter avec l’intégration.
