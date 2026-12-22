# Aden · Passants et galerie du marché

[Le marché dans les deux sens](Rue.jpg) compare la version 2cd222c à gauche et la reprise à droite. [Le détail de la galerie](Galerie.jpg) isole le travail de la chaux, des battants et des poteaux au même instant, avec le dernier client déplacé pour dégager sa silhouette. Captures Godot 4.8, Forward+ logiciel à 2560 × 1440, réduites pour les planches.

Cinq passants circulent devant les étals. Deux clients s’arrêtent au marché. Ils partagent les trois modèles du quai dont [le porteur repris sous MakeHuman](../porteur/README.md). Deux files espacées de 1,88 m se rejoignent par des virages arrondis. Les allures varient légèrement autour de 0,91 m/s. La distance parcourue règle le mouvement des pieds. Les déplacements du joueur et les collisions restent inchangés.

La rangée nord se trouvait à 20 cm au-delà de la limite de la chaux. Les grandes taches restent visibles depuis la rue et s’effacent entre 16 et 30 m. Le grain des battants et les écailles en pied de poteau s’effacent avant 20 m. Les [textures existantes](../../../../credits/aden-rue-marche.md) servent pour les deux modes de rendu.

Sur 110 secondes simulées à 30 pas par seconde, les sept personnages restent dans la zone libre. La distance minimale entre leurs centres et ceux des autres membres visibles de la troupe, dromadaires compris, est de 1,10 m. Ces mesures ne vérifient pas chaque bord de vêtement. Les silhouettes et les tenues restent répétées. Contrôles en Compatibilité à 1440 × 810 et sept essais locaux dont un trajet de 589 images simulées. La cadence sur le Latitude reste à mesurer dans le jeu intégré.

## Sept silhouettes au marché

[Entrée et deux sens de la rue](Etoffes.jpg). À gauche b00c85c, à droite les nouvelles étoffes et proportions, à cadrage et instant identiques dans Godot 4.8 Forward+ logiciel à 2560 × 1440. Claude relevait sur la vue de 04 h 30 une répétition de silhouettes blanches. Le premier essai rapprochait encore deux chemises vertes. Une chemise ocre se détache maintenant du bleu de la suivante. Les tons des tissus sont des choix de peinture. Les [références du porteur](../../../../credits/aden-porteur.md) renseignent la posture, sans attester les couleurs.

Les sept combinaisons de largeur, de taille et de longueur du pas utilisent les trois mêmes corps. La variation du haut des turbans épargne le porteur pour préserver le contact avec le ballot. Les silhouettes proches, lointaines et projetées partagent le même gabarit. Aucun modèle, matériau ou rendu supplémentaire par passant. La taille varie de −6 à +6 %. La longueur des pas varie de −9 à +9 % sans changer les trajets.

Sur 110 secondes à 30 pas de simulation par seconde, l’écart minimal entre centres visibles reste de 1,10 m. Sur 3 949 intervalles d’appui d’un pied en ligne droite dans le sens positif de la rue, le décalage théorique maximal est inférieur à 0,001 mm. Ce calcul ne mesure ni la semelle déformée ni les virages. La permutation des modèles à 19, 22 puis 19 m conserve le matériau. Contrôle des trois angles en Compatibilité à 1440 × 810 et sept essais locaux réussis. Les visages restent partagés. La fluidité sur le Latitude reste à mesurer.

## Les huit persiennes du marché

[Face, enfilade, côté brun et détail de la poignée](Patine.jpg). Version d3ddeb2 à gauche et nouvelle patine à droite. Les quatre paires sont prises au même instant et au même cadrage dans Godot 4.8 Forward+ logiciel à 2560 × 1440, puis réduites pour la planche.

Claude trouvait les volets verts trop neufs sur la capture de 04 h 30. Le fil du bois suit désormais chaque lame, traverse, montant et planche du panneau bas. Les arêtes, les zones de prise et les ferrures portent davantage de traces que le milieu du vantail. Le dépôt de poussière et les éclats de couleur sont des interprétations. La [photographie de bois usé](../../../../credits/aden-passerelle.md) sert de référence visuelle. La texture reste celle des persiennes du jeu.

La géométrie, les appuis, les limites de visibilité et les collisions restent inchangés. Le matériau ajoute deux lectures de la même texture. Les détails fins s’atténuent selon leur taille à l’écran. Les quatre vues ont aussi été contrôlées en Compatibilité à 1440 × 810. Sept contrôles locaux réussis, sans mesure sur le Latitude.

## Reprise après le point de 05 h 30

[Persiennes vues de face et dans la rue](Lames.jpg). Claude a noté la façade et les volets 6,5/10 dans le jeu avec d3ddeb2. Le vert est plus passé, deux fenêtres tirent vers le gris bleu et l’ocre. Deux vantaux distincts ont perdu chacun une lame. Le contrôle sur le modèle importé distingue les 17 rangs sans séparer les sommets d’un même triangle. Chaque ouverture laisse voir le fond sombre existant.

[Comparaison des ombres sur le sol du marché](Ombres.jpg). À gauche 64bace6, à droite la correction. Chaque paire de lignes présente Compatibilité à 1440 × 810 puis Forward+ à 2560 × 1440, en rendu logiciel sous Godot 4.8. Les planches sont réduites. Les teintes des ombres projetées au marché sont rapprochées en conservant les traces de pas et le grain de terre. Les ombres du quai ne sont pas concernées.

À l’entrée, après réduction des deux images à 960 × 540, l’écart absolu moyen entre canaux RVB des deux modes passe de 9,49 à 7,11 sur 255 dans le rectangle de sol x = 350 à 889 et y = 350 à 484. Ce rectangle comprend aussi la terre éclairée. Les résolutions natives différentes et la compression JPEG influencent cette comparaison. Sept essais locaux réussis dont un trajet de 589 images simulées. Aucune mesure de cadence sur le Latitude.

## Galerie de gauche

[Entrée de la rue, auvent, fenêtres et enfilade](GalerieBois.jpg). À gauche 9b1b264, à droite les menuiseries en volume. Mêmes instants, positions et focales dans Godot 4.8 Forward+ logiciel à 2560 × 1440. Les planches sont réduites.

Sur la capture de 05 h 30, Claude relevait les aplats de la façade de gauche et donnait 6,5/10 à l’ensemble façade et volets. Les quatre galeries reprennent les dimensions de la scène. Les chevrons s’appuient sous les couvertures, les poteaux portent des bagues et les panneaux des portes et fenêtres reçoivent moulures, lames et ferrures. Les deux terrasses déjà bordées conservent leur balustrade. Les deux autres reprennent le garde-corps de la référence illustrée. Le dessin de ces menuiseries est une interprétation, inspirée du [bois de référence](../../../../credits/aden-passerelle.md) et des [matériaux du marché](../../../../credits/aden-rue-marche.md).

Deux maillages partagés de 5 280 et 1 476 triangles, un matériau et la texture de grain existante. Les petits détails disparaissent à 20 m et les garde-corps à 39 m. Aucun changement de collision ni de commande. Les ombres de proximité sont simulées. Les mesures sur le Latitude restent à faire dans le jeu intégré.
