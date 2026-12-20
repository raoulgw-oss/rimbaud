# De la rue d’Aden à la commande de Harar

## Références de production

- BASES.md, « La vérité des escales », et Richard F. Burton, [First Footsteps in East Africa](https://www.gutenberg.org/ebooks/6886), 1856, chapitres I et II sur Zayla. Rivage bas, échanges avec Aden et marchands indiens. Le récit précède la scène d’environ 25 ans.
- Alfred Bardey, Barr-Adjam, souvenirs du commerce en mer Rouge et dans la Corne de l’Afrique, entrées de 1880 à Aden et Zeila. Comptoir, toiles et sacs de café. Les vêtements de travail et les poses du quai sont des interprétations.
- Arthur Rimbaud, lettres à sa famille d’Aden du 17 août 1880 et de Harar du 13 décembre 1880. La lettre, son adresse et le sceau sont des accessoires de fiction. Les deux commis sont inventés. Le registre et le turban suivent la commande #43.
- Échelle et lumière selon [la charte](../../art/CHARTE.md). Quai #41, profils vers la droite, poses 0 à 7, ancrage (32,128), huit cases de 64 × 128. Linge au vent suspendu par le bord haut. Portraits et lettre fixes de face 240 × 300, ballot en trois quarts 64 × 64 au centre.

## Vérification en jeu

- [Charte et proportions](../charte/echelle.png) · [Aden](../charte/aden.jpg) · [Zeila](../charte/zeila.jpg) · [Tadjourah](../charte/tadjourah.jpg) · [Rue](../charte/quai.jpg).
- [Lettre](r1-lettre.jpg) · [Agent](r2-agence.jpg) · [Commis](r3-banian.jpg) · [Livrer](r5-merci.jpg) · [Vendre](r6-vendue.jpg). Portraits fixes illustrés avec assistance générative. L’icône du [ballot](../../art/icones/ballot.png) est fournie séparément, le dialogue actuel affiche le nombre en texte.
- [Marche](k2-marche.jpg) · [Bardey](k3-bardey.jpg). Le capitaine arrive en (1215,564) à la porte de l’agence. Conserver les ombres au sol côté jeu. Ombres de Claude visibles dans la seconde passe.
- Godot 4.8 Compatibility, copie de 6072418, puis b49d006 pour la vue du quai et les trois rades. Essai général Aden–Zeila–Aden, essai_quete3 et essai_quai terminés. Les deux fins donnent respectivement 33 et 90 thalers. Les captures des parcours utilisent un pas imposé pour les tests, les valeurs du compteur sur ces images ne mesurent donc pas la fluidité. En temps réel sur Mesa llvmpipe 1280 × 720, la [rue](../charte/quai.jpg) indique 10 i/s, minimum de séance 8. À mesurer sur le Latitude avant fusion. Godot signale encore des ressources à la fermeture.

## Seconde passe après la critique sur les mannequins

[La rue dans le jeu](quai-revu.jpg) · [Le porteur devant Bardey](k2-marche.jpg) · [Au départ](k1-quai.jpg). Les trois bandes de jeu sont des reprises peintes des anciens passants avec assistance générative. Visages de profil, broderies et plis sont dessinés à la lumière du soir. Le porteur soutient le sac à deux mains. Les études de volume Blender sont conservées et contiennent le guide peint masqué, distinct du rendu brut. Les bandes gardent huit poses sur 512 × 128. Vérifier la régularité des foulées, notamment la main de la passante.

Essai sur 3690b3f avec UTILISER_QUAI activé dans la copie locale. Ombres, linge et taille désormais gérés par le jeu. Entrée chez Bardey vérifiée une seconde fois. Rendu logiciel hors pas imposé, 8 i/s, minimum de séance 7 au premier contrôle. Le Latitude reste à mesurer.
