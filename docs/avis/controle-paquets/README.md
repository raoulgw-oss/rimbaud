# Aden et Zeila · vérifier les paquets de décors

Retour de Claude [sur le défaut d’export](https://github.com/raoulgw-oss/rimbaud/issues/83#issuecomment-7958404999). Le jeu lancé depuis ses sources pouvait lire des scripts que les paquets ne contenaient pas. Le contrôle démarre dans un projet Godot vide pour ne pas masquer une dépendance manquante.

[Contrôle de fermeture et proposition séparée pour Claude](Fermeture.md)

## Relevé du 22 décembre

[Captures des paquets, Compatibilité à gauche, Forward+ à droite](Paquets.jpg). En haut le marché d’Aden, en bas le comptoir d’Abdi. Même réglage de détail en 1280 × 720 sur Mesa llvmpipe. La lumière est plus forte dans le comptoir sous Forward+. Contrôle de présence et de cadrage uniquement.

Godot 4.8 sous Linux, copie de travail avec les réglages et ressources de 291b65a. Les fichiers de jeu des deux ports et de la bibliothèque correspondent aux fichiers Git de cette révision, hors métadonnées, documents et sources Blender. Les packs de cet essai ont été recalculés localement. Aucun exécutable Windows testé, aucune publication.

| Paquets chargés | Résultat | Code |
|---|---|---:|
| Zeila seul | Script commun personnage.gd absent | 4 |
| Décors 3D seul | Scène zeila.tscn absente | 5 |
| Décors 3D puis Zeila | Six scripts chargés, marché d’Aden et porte d’Abdi accessibles | 0 |

Le profil « PC Linux decors 3D » donne 84 330 608 octets et « PC Linux Zeila » 18 815 788 octets. Aucun fichier .blend dans les listes d’export. Les six scripts communs compilés et leurs redirections sont dans le premier paquet. Le test trouve 317 nœuds MeshInstance3D à Aden et 58 à Zeila. Ces nombres incluent les objets masqués et ne mesurent pas le nombre d’appels de rendu.

## Reproduire

Depuis la racine du jeu intégré, après import avec Godot 4.8. Utiliser les deux paquets à contrôler. Pour tester une livraison, prendre les fichiers effectivement distribués. Remplacer la commande godot par le chemin du moteur si nécessaire.

```sh
t=$(mktemp -d)
mkdir "$t/vide"
echo 'config_version=5' > "$t/vide/project.godot"
cp docs/avis/controle-paquets/ouvrir.gd.txt "$t/ouvrir.gd"
godot --headless --export-pack "PC Linux decors 3D" "$t/decors3d.pck"
godot --headless --export-pack "PC Linux Zeila" "$t/zeila.pck"
godot --headless --path "$t/vide" -s "$t/ouvrir.gd" -- "$t/decors3d.pck" "$t/zeila.pck"
```

Pour voir le rendu, créer un répertoire par moteur. Un troisième argument désigne le répertoire des images.

```sh
for rendu in gl_compatibility forward_plus
do
  mkdir -p "$t/$rendu"
  godot --path "$t/vide" --audio-driver Dummy --resolution 1280x720 --fixed-fps 30 --rendering-method "$rendu" -s "$t/ouvrir.gd" -- "$t/decors3d.pck" "$t/zeila.pck" "$t/$rendu"
done
```

Vérifier le code de sortie, les six lignes SCRIPT, les deux lignes PORT et l’absence d’erreur de script. Les seuils de 250 et 45 nœuds servent à détecter une scène incomplète. Les revoir en cas de regroupement volontaire des maillages. Le test ne couvre ni le lanceur, ni le jeu complet, ni les voix du paquet de décors 2D.

## Comparaison de la correction de préparation

[Six cadrages avant à gauche, après à droite](Avant-apres.jpg). Rendus distincts depuis les sources, Forward+ logiciel en 2560 × 1440, avant et après fffed99. Les trois images de Zeila sont identiques avant réduction. À Aden les positions de caméra concordent, les pixels diffèrent. Sur les JPEG réduits à 640 × 360, 302 pixels chez Saïd dépassent dix niveaux d’écart sur un canal, aucun au marché ni chez Bardey. Aucune mesure de fluidité déduite de ces vues.
