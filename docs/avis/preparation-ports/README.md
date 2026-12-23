# Aden et Zeila · préparation des scènes

Quand le jeu prépare une escale puis libère cette instance avant de l’afficher, Godot détruit les enfants de la scène. Les nœuds construits dans les variables du script et attachés seulement dans `_ready()` restaient en mémoire. Le script de mesure de Zeila reproduit ce chemin en chronométrant une première instance, puis en la libérant avant d’afficher le port.

Les deux ports créent maintenant ces nœuds au moment où la scène devient prête, via `@onready`. Le chemin d’affichage, les parents, les modèles et les réglages restent inchangés. La vue V peut toujours être sélectionnée avant `add_child(scene)`. Une intégration externe qui voudrait accéder directement à la caméra d’Aden ou au capitaine de Zeila doit attendre `ready`.

| Scène | Orphelins avant pour 16 cycles | Après | Script avant → après en octets |
|---|---:|---:|---:|
| Aden | 224 | 0 | 115 678 → 115 777 |
| Zeila | 16 | 0 | 12 857 → 12 866 |

Les 14 nœuds d’Aden par cycle comprennent la cargaison et sa malle, la caméra, le soleil, cinq groupes du décor, deux textes, le lecteur sonore, les sternes et l’ombre du capitaine. À Zeila, il s’agit du capitaine. Le surcoût total des scripts est de 108 octets. Aucun maillage ni texture ajouté. Aucune conversion de squelette dans ce lot.

## Reproduction

Godot 4.8, exécutable avec débogage. Le test compare les identifiants de nœuds orphelins avant et après chaque création et libération hors de l’arbre. Il libère les résidus produits par chaque cycle pour éviter leur accumulation pendant le test. Une passe de chauffe, puis 16 passages par port. Exécuter dans une copie isolée du jeu avec les ressources importées, avant puis après le changement.

```sh
cp docs/avis/preparation-ports/orphelins.gd.txt /tmp/controle-ports.gd
godot --headless -s /tmp/controle-ports.gd
```

## Essai de matériaux laissé hors du jeu

Dans une copie de Zeila, 17 objets fixes et deux reflets passent de 19 matériaux à 8. Temps médian de construction des 19 éléments seuls, 127,55 → 95,15 µs sur quatre séries de 100 répétitions par variante après préchauffage. La création des scènes et leur destruction sont exclues de ce chronométrage.

En Compatibilité, quatre cadrages sur cinq sont identiques en pixels bruts, tout comme en Forward+ à 2560 × 1440. Au caravansérail, sept pixels en Compatibilité et trois en Forward+ dépassent dix niveaux d’écart sur les JPEG réduits à 640 × 360. Le temps médian d’image en rendu logiciel passe de 463 à 344 ms à la plage, de 325 à 379 ms à la porte d’Abdi et de 288 à 577 ms au caravansérail. Cette dispersion ne justifie pas le changement. L’autre essai qui spécialise le shader par matériau change légèrement les couleurs et ne convainc pas devant Abdi.

## Contrôle du jeu

Dans la copie du jeu, les scripts de Claude sont lancés successivement en Compatibilité 1280 × 720 sur llvmpipe, sans autre rendu. Le parcours de Zeila instancie d’abord le port hors de l’arbre puis le libère. L’erreur de libération de l’instance 3D disparaît. L’alerte passe de 77 à 76 objets et le signalement d’un CanvasItem persiste. Il reste donc un travail distinct sur la fermeture du jeu.

| Repère de Zeila | Référence 72a3060 en i/s | Après en i/s | Primitives après |
|---|---:|---:|---:|
| Arrivée | 2,4 | 1,7 | 455 k |
| Porte d’Abdi | 2,5 | 2,2 | 394 k |
| Caravansérail | 2,2 | 2,5 | 350 k |
| Gouverneur | 2,0 | 1,6 | 323 k |

Ces parcours sont des relevés successifs à des heures différentes. Ils ne démontrent aucun gain de cadence. L’effet mesuré porte sur les ressources de scènes préparées puis abandonnées.

| Repère d’Aden | Référence da56dad en i/s | Après en i/s |
|---|---:|---:|
| Arrivée | 3,1 | 2,7 |
| Porte de Saïd | 1,0 | 1,3 |
| Marché | 2,2 | 1,3 |
| Comptoir de Saïd | 1,6 | 2,2 |
| Bureau Bardey | 2,3 | 2,7 |

Le marché mérite une contre-mesure. Le nombre de primitives diffère entre les passages (428 k et 408 k). La référence Aden a coïncidé avec un envoi Git, sans autre rendu. Le test A-B-B-A du marché reste à la main de Claude. Aucun résultat sur Latitude.

[Comparatif Godot, avant à gauche et après à droite](Ports.jpg). Cadrages 1280 × 720, scène isolée en Compatibilité. Les personnages utilisent aussi l’horloge réelle pour leur regard et leurs gestes. Ces prises vérifient le cadrage et la présence des modèles. Elles ne garantissent pas des poses identiques. Le parcours complet Forward+ reste à contrôler.
