# 29 · Fin du dernier appui

[Ralenti ×10](Pose.mp4) · [Profil et dos](Pose.jpg) · [Parcours entier](Essai29.mp4) · [Planche générale](Planche.jpg)

Le 28 corrige la torsion de cheville mais le pied qui rejoint l’autre arrive presque à plat. La pointe remonte même légèrement par rapport au talon dans les dernières dizaines de millisecondes. Sur le 29, la pointe se pose d’abord et le talon termine la descente. À 500 ms sur le pas de référence, l’avant est fixe et le talon reste à 5,30 mm du sol. Il rejoint le sol à 540 ms. Le changement est discret à vitesse normale.

## Mesures

Les deux gabarits ont effectué cinq rassemblements de longueur différente par variante. Le banc suit les sommets avant et arrière de la semelle rigide tous les 2 ms. Les valeurs suivantes concernent le gabarit mince après 1,84 m de marche, entre 270 et 540 ms du dernier pas. [Tous les réglages](mesures.csv) · [Témoin](avant.csv) · [Retenu](apres.csv)

| Mesure | 28 | 29 |
| --- | ---: | ---: |
| Descente maximale de la pointe dans les 60 dernières ms | 182 mm/s | 56 mm/s |
| Descente maximale de la pointe sur toute la seconde moitié | 263 mm/s | 275 mm/s |
| Descente maximale du talon | 675 mm/s | 600 mm/s |
| Accélération longitudinale maximale de la pointe | 16,0 m/s² | 13,6 m/s² |
| Accélération angulaire maximale de la flexion | 7 743 °/s² | 2 570 °/s² |

La variante z40 avance une partie de la descente. Son pic de vitesse de pointe en vol augmente de 12 mm/s, tandis que le contact est plus doux. Les essais fin84 à fin92 enfonçaient la pointe dans le sol. Les interpolations cubiques pose et var freinaient plus brutalement dans le sens de la marche. Les réglages s laissaient la pointe descendre plus vite. Parmi z32, z40 et z48, le réglage médian limite le pic de descente de l’avant. Les résultats décrivent les poses simulées et restent sensibles au pas de mesure.

Le [test des appuis](appuis19.txt) conserve une dérive du pied porteur inférieure à 0,001 mm. La [torsion sur les pivots](angles.csv) reste inférieure à 2°. Les contrôles de clavier, de virage, d’arrêt et de vitesse passent. Les 420 positions et caps du premier parcours correspondent au 28. Les maillages, les matériaux et les distances de simplification sont inchangés.

## Images et reproduction

Godot 4.8 logiciel en Compatibilité, puis contrôle de 14 vues en Forward+. Pour le film général, les poses de chaque gabarit et la caméra sont comparées au 28. Les [indices](indices.csv) indiquent les 214 images recalculées, dont le plan de distance entier. Les autres reprennent le rendu précédent à pose identique. Les contrôles recalculés à pose inchangée donnent des PNG identiques. Les deux MP4 ont été décodés entièrement.

- Dans un dossier de travail, enregistrer foulee.gd de 53e9f66 sous le nom base. Les générateurs de variantes prennent en arguments le réglage et le chemin du script de sortie dans une copie de rendu. Pour fin et pose, indiquer .84, .88 ou .92. Pour var, indiquer .92 puis ajouter en troisième argument -0., -1. ou -2. Pour s et z, indiquer les deux chiffres du réglage. Utiliser roule29.gd avec un DEST distinct par essai et bilan29.py avec le CSV de sortie et les dossiers.
- Pour le ralenti, dupliquer les scripts pas, foulee et humain_v3 du 28 en ajoutant _temoin29 avant .gd et adapter ces trois noms dans leurs chemins internes. Lancer ralenti29.gd puis planche29.py avec le dossier des captures et le dossier de revue. Les deux séquences avancent de 4 ms par image à 25 images par seconde. La vue de dos permet de contrôler le talon opposé.
- Pour refaire toutes les images du film, utiliser le protocole de la revue 25 avec le numéro 29.
