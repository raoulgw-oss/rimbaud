# Quitter pendant le chargement d’un port

Essais Godot 4.8 Linux sans affichage sur copie du jeu 291b65a, avec la [libération expérimentale de l’écran détaché](Fermeture.md) dans toutes les variantes. Aucun changement du jeu ou des paquets. Cette fois, aucune des deux scènes de port n’est mise en cache avant le test.

## Ce qui reste à la fermeture

| Moment de la demande | État du chargement de Zeila | Attente mesurée après retrait du jeu | Nœuds orphelins ajoutés | Objets signalés à la sortie |
|---|---|---:|---:|---:|
| Au retour de l’initialisation d’Aden | Absent | — | 0 | 75 |
| Dès le départ | En cours | 770 ms | 0 | 117 |
| À l’apparition de la carte | Terminé, à récupérer | 2 ms | 0 | 117 |
| À quai à Zeila | Déjà récupéré | — | 0 | 117 |

Le pilote de test retire le jeu, laisse tourner l’arbre et récupère les demandes restantes avant de le fermer. Il n’y a eu aucune erreur de ressource dans ces quatre parcours. Le journal détaillé signale encore des RefCounted. Le zéro des nœuds ne suffit donc pas. En laissant passer cinq secondes au lieu de 350 ms après récupération, les deux premières lignes restent à 75 et 117. Le temps du chargement restant au départ varie de 172 à 770 ms sur ces deux essais. Ne pas figer la navigation pour attendre ce chargement.

Avec les deux demandes en arrière-plan et leur option use_sub_threads passée à false, les avertissements passent à 74 puis 115, 115, 115. Les quatre parcours gardent zéro nœud orphelin supplémentaire. Cette option seule ne règle pas le problème.

## Contrôle du chargement initial d’Aden

A lance la demande d’origine, consommée dès la première entrée à terre. B omet seulement cette demande. Le chemin existant dans port3d.gd charge alors la scène directement. Mesure de root.add_child(jeu) à son retour, hors lancement du processus et hors première image.

| Ordre | Chargement | Durée | Objets signalés |
|---|---|---:|---:|
| A | Arrière-plan | 2 906 ms | 75 |
| B | Direct | 3 613 ms | 0 |
| B | Direct | 3 872 ms | 0 |
| A | Arrière-plan | 3 869 ms | 75 |

Le chargement direct élimine les avertissements sur ce contrôle. L’écart moyen de +355 ms avec deux essais par mode est trop variable pour conclure sur la vitesse. Ne pas généraliser ce changement à la traversée. Il faut encore vérifier les paquets exportés, la fermeture par la fenêtre et la mémoire après des voyages répétés. Un avertissement à l’arrêt ne prouve pas une accumulation en jeu. Un essai annexe de chargement de la scène de Zeila seule hors jeu a dû être interrompu après des erreurs de chemins vides. Il est exclu des mesures.

## Reproduire les parcours et le contrôle A/B

Depuis la racine d’une copie importée du jeu intégré, avec les fichiers de ce dossier dans la variable d. Les variantes sont temporaires et externes. Le délai de cinq secondes dans le script limite le sondage, pas la durée de la récupération finale. Vérifier le journal complet même si FIN vaut true.

```sh
set -eu
d=docs/avis/controle-paquets
t=$(mktemp -d)
mkdir "$t/A" "$t/B"
cp "$d/sortie_rapide.gd.txt" "$t/test.gd"
cp "$d/essai_fermeture.gd.txt" "$t/A/essai_fermeture.gd"
sed '/ResourceLoader.load_threaded_request(aden,/s/ResourceLoader.load_threaded_request(aden, "PackedScene", true)/pass/' scripts/jeu.gd > "$t/B/essai_fermeture.gd"
tail -n+2 "$t/A/essai_fermeture.gd" | perl -pe 's/^( +)/"\t"x length($1)/e' >> "$t/B/essai_fermeture.gd"
tester_sortie() {
  godot --headless --verbose --audio-driver Dummy --fixed-fps 30 -s "$t/test.gd" -- "$t/$1" "$2"
}
for lieu in initial depart carte retour
do
  tester_sortie A "$lieu"
done
for mode in A B B A
do
  tester_sortie "$mode" initial
done
```

## Quatre ouvertures successives dans le même processus

Le [contrôle des cycles](cycles.gd.txt) instancie le jeu quatre fois, vérifie la scène 3D d’Aden, retire le jeu et relève les compteurs après 350 ms. Avec les mêmes variables shell que ci-dessus, copier le fichier dans "$t/cycles.gd" et exécuter pour chaque mode la commande suivante.

```sh
cp "$d/cycles.gd.txt" "$t/cycles.gd"
for mode in B A
do
  godot --headless --verbose --audio-driver Dummy --fixed-fps 30 -s "$t/cycles.gd" -- "$t/$mode"
done
```

| Variante | Objets après chaque cycle | Octets de mémoire statique Godot aux cycles 2, 3 et 4 | Avertissement final |
|---|---|---:|---:|
| B | 2 182 → 2 186 → 2 186 → 2 186 | 309 966 337 | 0 |
| A | 2 262 → 2 265 → 2 265 → 2 265 | 310 338 424 | 75 |

537 ressources et zéro nœud orphelin supplémentaire à chaque relevé. Aucune croissance observée du deuxième au quatrième passage. Cela ne mesure ni la mémoire vidéo ni des traversées répétées. Conserver le démarrage actuel en attendant une mesure sur machine cible.

La mesure séparée du jeu intact via scripts/test/mesure_aden.gd donne 3,2 / 2,0 / 2,2 / 3,2 / 2,2 i/s en Compatibilité llvmpipe 1280 × 720, contre 3,6 / 1,6 / 3,0 / 4,0 / 2,9 auparavant à code identique. Les deux exécutions signalent un CanvasItem et 76 objets. Aucune attribution de gain de rendu à ce contrôle de fermeture.
