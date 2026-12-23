# Fermeture du jeu avec un écran en réserve

Proposition pour Claude. La scène 3D et la navigation sont inchangées dans la branche graphique. Le test utilise une sous-classe temporaire du jeu. Le script de base `scripts/jeu.gd` de la copie est identique à celui de 291b65a. La correction testée ne se trouve pas dans les paquets.

Dans `_montrer`, le jeu retire de l’arbre soit la carte, soit le port. C’est nécessaire pour pouvoir réafficher cet écran. Quand le jeu lui-même est détruit, l’écran en réserve n’a plus de parent et échappe à la destruction des enfants. La variante B le libère à la notification `NOTIFICATION_PREDELETE` si la référence est encore valide et si aucun nœud n’en est devenu parent. Rien à libérer pendant la traversée ou dans `_exit_tree`.

| Fermeture | Écran détaché | Nœuds orphelins supplémentaires A | B |
|---|---|---:|---:|
| À quai à Aden | Carte | 1 | 0 |
| Sur la carte après le départ | Port | 58 | 0 |
| Après arrivée à Zeila | Carte | 95 | 0 |

Le trajet a rejoint la carte et Zeila dans les deux variantes. Une instance RefCounted est encore signalée à la fermeture sur la carte en B. Le compteur de nœuds ne recouvre donc pas toutes les ressources. Ce test exerce `jeu.queue_free()` dans Godot 4.8 sans affichage. La fermeture par le gestionnaire de fenêtres et la sauvegarde ne sont pas testées. Les deux scènes sont chargées avant le scénario pour isoler le cycle des écrans. Les premiers essais interrompant le chargement en arrière-plan à la sortie ont produit des erreurs de ressources et un arrêt anormal. Ils sont écartés. Contrôler aussi cette fermeture rapide séparément.

## Reproduire depuis une copie du jeu intégré avec les ressources importées

La variante A est le témoin. La variante B ajoute seulement la [sous-classe de contrôle](essai_fermeture.gd.txt). Elle ne remplace aucun fichier du projet.

```sh
d=docs/avis/controle-paquets
t=$(mktemp -d)
cp "$d/fermeture.gd.txt" "$t/fermeture.gd"
cp "$d/essai_fermeture.gd.txt" "$t/essai_fermeture.gd"
for lieu in port carte retour
do
  for mode in B A
  do
    godot --headless --audio-driver Dummy --fixed-fps 30 --verbose -s "$t/fermeture.gd" -- "$t" "$mode" "$lieu"
  done
done
```

Lire les lignes ETAPE, CARTE, RETOUR et FIN. La variante B demande que les deux écrans ne soient plus valides après la libération du jeu et que le nombre d’orphelins revienne à sa valeur initiale. Les avertissements de sortie se contrôlent aussi dans le journal.
