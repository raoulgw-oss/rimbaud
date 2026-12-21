# Aden • Le marché et l’embarquement de Rimbaud

Lot graphique du 21 décembre 2026. Reprendre la branche codex/aden-moteur jusqu’à 051f800 inclus dans la [demande de fusion 69](https://github.com/raoulgw-oss/rimbaud/pull/69). La simulation de fusion Git avec cf84a94 est propre. Les changements sont limités à art/ports/aden. Importer le nouveau dromadaire.glb avec Godot 4.8 avant export du jeu. Aucun changement de sauvegarde ou de commande.

## Images de la scène Godot 4.8

- [Marché](Marche.jpg) présente en haut la vue du joueur avant et après. En bas, la planche de référence approuvée est à gauche et le modèle en jeu à droite.
- [Dromadaires](Dromadaires.jpg) montre les quatre angles. Les deux animaux partagent le même maillage de 1,80 Mo. Le pelage, les paupières, les franges, les sangles et les ballots sont en volume. Au repos, le cou, les oreilles, la mâchoire, la queue et les pompons bougent.
- [Rimbaud](Rimbaud.jpg) montre les phases de la marche, la pause assise, le lever et la station debout. [Mouvements](Mouvements.jpg) compare le premier essai local à gauche et cette révision à droite.
- [Quai](Quai.jpg) et [Sambouk](Sambouk.jpg) comparent la base précédente à gauche avec le rendu actuel à droite.
- [Ultra](Ultra.jpg) regroupe les captures Forward+ sous Vulkan logiciel. Les autres vues utilisent Compatibilité. Les instantanés rapprochés des personnages et animaux viennent de rendus 2560 × 1440 en Compatibilité. Les vues des poses sont prises à des phases choisies dans la scène d’Aden. La simulation continue est contrôlée séparément.

## À vérifier dans le jeu

L’appel faire_partir("rimbaud","embarquer") suivi de montrer_a_bord("rimbaud",true) est déjà prévu dans scripts/port3d.gd. La scène diffère l’apparition sur le pont jusqu’à la fin des 24,92 m de marche. Rimbaud se lève à moins de 1,50 m, puis se rassoit à partir de 1,76 m. Une demande de départ anticipé termine sa marche. Le trajet est fixe et ne contourne pas les passants. Les animaux restent sur place.

Le contrôle de scène sur import propre vérifie les quatre repères, V, M, les obstacles fixes, les changements de présence, le lever, la reprise de l’arrivée et le départ anticipé. Les pas de simulation de 1/12, 1/30 et 1/60 s donnent 19,58 à 19,67 s pour la marche. Ces valeurs décrivent la durée de l’action. La fluidité réelle sur le Latitude et le déroulement complet de la mission avec dialogues restent à contrôler par Claude.
