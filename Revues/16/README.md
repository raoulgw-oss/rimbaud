# Essai 16 · Le capitaine du joueur

[Film au clavier](Essai16.mp4) · [Portraits](Portrait.jpg) · [Marche](Marche.jpg) · [Futa](Futa.png)

Ouvrir Essais/Vision15/jeu avec Godot 4.8. Lancer capitaine.tscn avec F6 ou clavier.tscn pour le générique. Flèches ou ZQSD et touches + et −. Les deux scènes utilisent la même marche. Le film injecte les mêmes événements dans Godot pour les deux personnages, à 100 pas de simulation par seconde et 25 images par seconde. La caméra accompagne le déplacement au sol. Le décor et les collisions du jeu sont hors de cet essai.

## Identité et poids

La copie du capitaine reprend son visage sculpté, son turban, sa barbe et sa tenue depuis art/bibliotheque/personnages. Aucune nouvelle ressource externe. Voir les crédits Rimbaud V2. Le générique garde son visage, ses mains et sa tunique du 09. Deux identités contrôlées, aucun autre personnage converti. Le capitaine a un seul gabarit visible. Ses deux maillages utilisent le squelette du générique, avec les mêmes noms et matrices pour les 53 liaisons. Les maillages du générique sont masqués chez le capitaine et occupent toujours de la mémoire.

| Vue | Triangles indexés | Octets du maillage |
|---|---:|---:|
| Proche, face ou profil | 32 366 | 523 710 |
| Dos lointain | 6 062 | 100 786 |

Un matériau et une surface par maillage. Seuils de passage au dos léger et de retour à la version complète de 4,5 et 4 m équivalents à 720 px et 45° en perspective. Le film orthographique garde le détail complet. Les planches montrent aussi la vue de dos à 5 m. Le témoin utilise le code d’origine sur copie, avec son propre cycle. Les positions des jambes peuvent donc différer à temps égal.

## Corrections vérifiées

- La première tentative affichait la pose de liaison. Le maillage est maintenant rattaché explicitement au squelette.
- Les semelles du capitaine entraient de [1,831 mm](avant.txt) dans le sol. Une hausse de 1,832 mm du squelette sur la copie donne une [dérive inférieure à 0,001 mm](semelles.txt) sur les deux maillages. Calcul sur sommets pondérés sous 35 mm en pose de référence, 25 échantillons par pas, deux quarts de tour, demi-tour et pas court inclus.
- [Trajectoire de tête](clavier.txt) identique à la précision mesurée à phase égale après compensation de cette hauteur. Les deux réglages de volume du test concernent le squelette de base.
- Le pantalon gris traversait la futa au départ. Élargir le tissu à chaque pas laissait une pointe visible. Le shader de la copie resserre maintenant la partie couverte du pantalon. Dans une bande fixe de 138 × 35 pixels de la futa sur les 88 premières images, [16 images avec pixels gris suspects avant, aucune après](futa.csv). Ce contrôle local ne garantit pas l’absence de traversées sous tous les angles. Vérifier aussi le passage de la main droite contre la sacoche.

Godot 4.8 stable, Mesa logiciel. Captures de contrôle en Compatibilité et Forward+. Performances matérielles sur Latitude, expression en parole et intégration au jeu non testées.

## Reproduction

Lancer avec -s les scripts de Essais/Vision15 depuis le projet jeu importé. semelles16.gd mesure les contacts et pilotage13.gd accepte -- --capitaine. Pour portrait16.gd et film16.gd, définir DEST vers un dossier existant. Pour ajouter le témoin du jeu à portrait16.gd, copier dans le projet temporaire en gardant leurs chemins art/ports/aden/humain_v2.glb et les fichiers capitaine.gd, capitaine.gdshader, capitaine.res, capitaine_dos.res, marche_v3.res et repos_v3.res de art/bibliotheque/personnages, puis importer. montage16.py reçoit le dossier du film puis la destination MP4. futa16.py compare deux dossiers de captures, avec le shader d’origine puis avec celui de l’atelier.
