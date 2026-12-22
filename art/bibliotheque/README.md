# Architecture des modèles de Rimbaud

Le moteur graphique construit et anime les modèles. Le jeu choisit le rôle, la destination, le dialogue, le commerce et les conséquences de chaque action. Les noms de nœuds et les repères utilisés par le jeu font partie du contrat.

## Règle commune à toutes les familles

1. Partir d’un besoin visible dans une scène. Extraire un mécanisme quand une autre occurrence en a réellement besoin. Conserver les sources spécialisées, y compris les assemblages déjà fusionnés.
2. Partager en lecture les maillages, textures et matières identiques. Chaque apparition possède sa position, sa visibilité et son état animé. Une matière pilotée par le temps ou le jeu reçoit sa propre instance si ses paramètres varient entre occurrences.
3. Définir ce qui identifie le sujet avant de produire une variante. Pour une maison, conserver les ouvertures, proportions et accès locaux. Pour un bateau, préserver coque, gréement et ligne de flottaison. Pour un vêtement, adapter coupe, tensions, plis et usure au porteur. Une simple recoloration ne suffit pas à différencier deux silhouettes.
4. Comparer à cadrage constant en gros plan et à distance de jeu. Déplacer et masquer une copie, contrôler les autres. Mesurer séparément octets exportés, ressources instanciées, appels de dessin et temps par image sur le même trajet et la même machine.

## Périmètre en service

- [Objet](objets/README.md) fournit les primitives communes. Les familles étal et navire gardent leurs propres règles. À Zeila, les finitions fixes sont partagées à l’échelle du port. À Aden, chaque lot de cargaison possède son propre compteur et ses matrices.
- [Personnage](personnages/README.md) gère les variantes humaines. Les modèles fixes de Zeila ont un catalogue local indépendant des emplacements. Chaque identité conserve son maillage entier. La chèvre utilise directement Objet.
- [Contrôles des deux ports](../../docs/avis/objets/README.md).

## Ordre de travail

Mesurer la marche en Compatibilité avant d’étendre le modèle animé. Commencer par Rimbaud aux balances, réutilisable en marche et à Zeila. Comparer à l’arrivée et de près le visage, les coutures des bottes et la jambe arrière. Conserver la V2 tant que le résultat ne la dépasse pas. Décliner ensuite la base sur Abdi avec son visage sculpté entier et sa tenue. Tester une même tunique sur deux corpulences en mouvement et contrôler les traversées aux épaules, coudes, hanches et genoux. Comparer les vues de face, de profil et de trois quarts. Attendre la revue visuelle d’Abdi avant de généraliser à Cowasjee puis aux autres habitants. Reporter les refontes des bâtiments et bateaux à la suite.
