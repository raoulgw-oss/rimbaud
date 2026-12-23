# Essai 21 · Pas court au clavier

[Comparaison de profil](Impulsion.jpg) sur les deux gabarits. Appui de 100 ms à 0,45 m/s, caméra fixe. En brun le comportement précédent, en vert le réglage retenu. Le temps est compté depuis la pression de touche.

Un appui très bref engageait un pas de 46 cm, même à la vitesse minimale. Si la touche est relâchée ou le cap modifié dans les 45 premiers pour cent du premier pas, la cible du pied se rapproche progressivement, avec un minimum de 7 cm. Le talon achève sa réception et les pieds se rassemblent. L’allure choisie au repos est disponible dès le départ.

| Mesure à 120 Hz après 100 ms de commande à 0,45 m/s | Avant | Après |
|---|---:|---:|
| Distance totale | 46 cm | 9,11 cm |
| Temps entre relâchement et arrêt | 1,95 s | 0,692 s |

[Avant](avant.csv) · [Première variante](variante.csv) · [Après](apres.csv). 108 cas par version sur les deux gabarits, neuf durées d’appui, trois allures et deux fréquences. La première variante accélérait trop tôt le rassemblement. À basse vitesse le maximum de vitesse verticale de tête à 120 Hz passait de 0,069 à 0,087 m/s. Le réglage retenu adapte la durée à la longueur du pas et retrouve 0,069 m/s. Aucun recul mesuré du corps, dérive de la semelle porteuse rigide inférieure à 0,001 mm. La colonne tete_ms indique des mètres par seconde.

[Touches injectées dans Godot](touches21.txt), essai à 30, 60 et 120 Hz avec changement de cap. [Virages](virages.txt) et [64 couples de directions](caps19.txt) contrôlés. Le relevé du parcours filmé au 19 est inchangé. Captures Godot 4.8 Compatibilité et Forward+ logiciels. Géométrie et matériaux inchangés.

Limite principale, passé le début du premier pas, le personnage achève toujours le pas engagé avant l’arrêt. La mesure de latence exclut le clavier physique et l’affichage. Reproduction par impulsion21.gd et vues21.gd avec DEST défini puis planche21.py avec les deux dossiers de captures et la destination JPEG.
