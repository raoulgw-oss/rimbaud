# Le sambouk à l’ancre • #48

- [Port d’Aden, années 1890](https://commons.wikimedia.org/wiki/File:Port_of_Aden_1890%27s.png). Disposition des navires dans la rade. Pour le détail du gréement, [boutres au mouillage de Zanzibar](https://commons.wikimedia.org/wiki/File:Anderson-Morshead_1909_Dhows_in_Zanzibar_Harbour_historyofuniver00ande_0291.jpg), Anderson-Morshead, ouvrage publié en 1909. Les deux vues sont postérieures à 1880.
- Profil droit, vergue apiquée et toile liée, deux hommes assis. Variante peinte à partir du sprite du jeu en l’absence de source Blender de cette coque. Cadre 320 × 480, ancrage (160,240), moitié inférieure transparente, reflet et câble gérés par le jeu.
- Zeila, complément de #34. Les deux dromadaires du décor existent déjà à droite de la ville. Groupe supplémentaire couché sur le sable à gauche de Rimbaud. Burton, First Footsteps in East Africa, chap. II et III, départ des caravanes depuis Zayla. Profil, charge en ballots de cotonnades, soleil de midi, pieds au sol. Le point (1062,318) reste dégagé.

## Contrôle dans le jeu

[À Aden](port-aden.jpg) · [À Zeila](port-zeila.jpg) · [À Tadjourah](port-tadjourah.jpg) · [Carte](carte.jpg) · [Caravane](plage.jpg).

Godot 4.8 Compatibility, copie de la branche de Claude au 3690b3f. Captures via captures_port.gd et banc général aller-retour, 5,5 jours de jeu. Le repère peint de Tadjourah est en (236,462), supprimer le rond provisoire dans carte.gd comme dans notre copie. Cartouche entièrement sous la boussole, de y 436 à 482. Le parcours à pas imposé ne mesure pas les performances du Latitude.

Le calque de #34, 1280 × 720, est peint avec assistance générative. Le placer en (0,0), profondeur 0,16 avec la même visibilité que rimbaud_plage, dromadaires couchés sur la plage de x 943 à 1039. Le jeu ne le charge pas encore sans cette adaptation locale. Essai de la quête 2 terminé par les deux voies (174 et 149 thalers), puis déplacement des bêtes vers la gauche pour éviter les reflets. Vérification du nouveau placement en temps réel sur Mesa logiciel. Godot signale des ressources à la fermeture.

[#24 · Marche de Rimbaud](../../art/rimbaud/marche.png) et [source Blender](../../art/bibliotheque/personnages/rimbaud/fiche.md). Huit cases chargées et affichées dans Godot par un essai local, sans changer la silhouette immobile du pont. La marche en situation reste à brancher par Claude. Bibliothèque à exclure des exports selon ee338eb.
