# 35 · Le passage de la cuisse

[Avant et après](Ourlet.jpg) · [Forward+](OurletForward.jpg) · [Planche générale](Planche.jpg) · [Film](Essai35.mp4)

Sur le 34 à 0,24 s puis à 0,32 s du banc de marche, le pantalon coupe la bordure dorée au-dessus de la cuisse. Le repère retenu est le tombé d’une tunique souple ceinturée, dont le bas se soulève au contact de la jambe. La variante 105 fait suivre la cuisse à 1 506 sommets du pan avant, avec un fondu sur 115 mm de part et d’autre du milieu. Les positions au repos du maillage source, les 50 552 triangles, la forme Fort, les indices allégés et les attributs de surface restent identiques. La [ressource](../../Essais/Vision15/jeu/tunique35.res) ajoute 1 390 246 octets dans l’atelier.

## Décision visuelle

- **Ourlet en marche, 9/10.** De face et de trois quarts la bande dorée reste continue. Au profil, le pli central reste un peu anguleux. La 100 passe à 0,17 mm du pantalon. Les 101 et 102 marquent un coude au milieu. Les 103 à 106 élargissent progressivement le fondu. Le 105 garde un arrondi lisible sans soulever davantage le milieu. Réduire l’entraînement sur le flanc rétablit des traversées sur les 107 à 111.
- **Passage de la main, 9/10.** Sur le mince, le pan relevé touche trois fois les doigts sur le banc à 5 ms. L’épaule gauche s’écarte progressivement de 0,8° au maximum pendant le premier pas. Sur les [essais isolés](variantes.csv) c’est le premier réglage qui dépasse 5 mm de marge. La main longe la ceinture sans écart visible du coude. Les poses locales des doigts restent identiques.
- **Appuis, 9/10.** La semelle porteuse reste fixe à l’œil dans le virage. La dérive mesurée reste inférieure à 0,001 mm en [marche](appuis19.txt) et en [diagonale](appuis31.txt). La peau du cuir paraît encore trop uniforme.
- **Détail à distance, 8,5/10.** La bande reste lisible à proximité. Les indices extrêmes imposés en gros plan dégradent la ceinture dès le niveau 5, déjà sur le témoin. Le niveau le plus réduit réellement observé sur la tunique à 20 m dans le banc est le 4.

## Contrôles

[Distances entre triangles](contacts.csv) sur les surfaces déformées. Mesures du bas du vêtement dans la bande de 0,56 à 0,86 m du modèle et contrôle séparé des mains contre toute la tunique. Un contact désigne une distance nulle par côté et gabarit à un instant échantillonné.

| Triangles tunique / pantalon | Contacts sur 284 au 34 | Au 35 | Marge minimale au 35 |
|---|---:|---:|---:|
| 50 552 / 23 996 | 90 | 0 | 2,13 mm |
| 12 638 / 11 566 | 90 | 0 | 2,13 mm |
| 6 316 / 3 214 | 84 | 0 | 2,63 mm |
| 3 158 / 1 986 | 82 | 0 | 2,51 mm |

À pleine définition, quatre volumes (0, 0,25, 0,75 et 1), départs de huit longueurs avec quatre phases de repos, freinages, marche et pivots. Sur les séries intégrées, aucun contact sur 12 292 mesures du pantalon et 15 748 mesures des mains. Minimum respectif de 2,09 et 5,07 mm. Ces séries se recoupent et ne couvrent pas tous les instants possibles.

[Comparaison locale](poses.txt) des 53 os sur 2 140 poses. Seul le bras gauche change, avec des arrondis hors correction inférieurs à 0,000001 en norme du quaternion. Les relevés de cheville et les 870 lignes des trois parcours filmés correspondent au 34. Le contrôle de virage présente un écart maximal de 0,000003° sur l’erreur angulaire. Les autres colonnes coïncident.

Godot 4.8 stable 6b1d9928d, Xvfb et Mesa logiciel. Même décompte en [Compatibilité](gl_compatibility.csv) et [Forward+](forward_plus.csv), sept appels pour un gabarit et 147 942 triangles à 1,5 m, 23 369 à 12 m. Matériau partagé inchangé. Pas de mesure de performance sur Latitude. [Film H.264 vérifié](encodage.txt) en Compatibilité.

## Reproduction dans Vision15

- Sur la base c691bc2, lancer ourlet35.gd avec un numéro de 100 à 111 après le double tiret et un dossier DEST neuf. Copier le résultat du 105 sous jeu/tunique35.res. structure35.gd reçoit le chemin actif puis celui de la régénération. Les tableaux et les propriétés du matériau sont comparés après chargement.
- Exécuter bras35.gd sur le 34 avec contacts22.gd, la ressource 105 et les angles 0, 0.4, 0.6, 0.8 et 1. fin35.gd prend pan35.gd et la ressource à éprouver. Utiliser surfaces22.cpp avec 126 poses par série.
- Sur le 35, lancer controle35.gd avec pan35.gd ou contacts22.gd puis res://foulee.gd. Pour stress35.gd et huit35.gd remplacer la trajectoire par actuel puis ajouter intermediaire pour les volumes intermédiaires. Passer 71, 605 ou 896 à surfaces22, suivi de 0.25 0.75 pour les intermédiaires. petits23.gd utilise 864 poses. couples35.gd prend pan35.gd, les deux nombres de triangles et avant ou apres.
- Pour poses35.gd, copier pas.gd du 34 et humain_v3.gd dans un dossier de contrôle. Dans ces deux copies substituer au chemin res://pas.gd le chemin absolu de la copie du 34 et adapter son extends. Passer ce même chemin absolu au banc pour maintenir les corrections réservées au générique.
- vues35.gd reçoit avant sur le 34 puis apres sur le 35. Ranger les captures dans avant_gl_compatibility, apres_gl_compatibility et les équivalents forward_plus. planche35.py reçoit leur dossier parent et la destination. Pour global33.py reprendre film19.gd et complements25.gd avec --tout puis film33.gd, fournir les trois dossiers, la destination et 35.
