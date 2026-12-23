# Réserve de Saïd · Aden

[Compatibilité](jute.jpg) et [Forward+](vulkan.jpg). À gauche, le décor précédent. À droite, les dix sacs refaits. Les deux côtés et le seuil sont visibles en détail. Le décor lointain est inchangé.

Un patron de toile varie par sa charge, sa largeur, ses plis, son marquage et l’inclinaison de son col. Les doubles liens et les extrémités de corde suivent chaque col. Le bas est posé à y = 0, le plus haut col atteint 1,020 m sous la tablette. Les dix sacs sont réunis dans un maillage opaque. Les ombres de contact partagent le support du quai. Aucun traitement supplémentaire à chaque image pour les placer.

Le décor 9, style 2, utilise 6 720 sommets. Les triangles 640 à 1 599 sont les dix anciens sacs. Revoir cette plage et les dix ancrages dans creer_appuis si le décor source est réexporté. Les murs et collisions restent en place.

Pour refaire le maillage, exécuter jute.py avec NumPy dans un dossier de travail puis cuire.gd sous Godot 4.8 dans une copie du projet, en passant après -- le chemin absolu de sacs.bin. L’image fil.bin doit être à côté. Le motif est calculé localement. Les deux ressources produites pèsent 255 135 octets. Le nouveau maillage compte 10 840 triangles contre 960 précédemment, plus 20 triangles pour les appuis.

Le script sacs.gd utilise DEST comme préfixe absolu des quatre captures de 1280 × 720. Il force la version proche et masque la version lointaine. Les deux premiers essais non retenus ont révélé un chevauchement des niveaux de détail dans le banc et des cols trop hauts. Les planches utilisent le banc corrigé des deux côtés. Deux appels de dessin supplémentaires dans chaque vue. Cadence sur Latitude inconnue.
Les quatre vues Forward+ ont été enregistrées avant et après. Fermeture du banc logiciel non validée, délai de 200 s dépassé sur le nouveau modèle et témoin encore ouvert à 150 s. Compatibilité terminée normalement.
