# Textes en situation · 21 décembre 2026

[Charte proposée](../../art/CHARTE.md#textes) · Godot 4.8, version de Claude 5226c16, mode net canvas_items. Chaque vue contient une capture native de 1600 × 900, sans agrandissement, avec un commentaire de revue superposé. Les deux notes sur dix portent sur la lisibilité et sur la beauté du texte. Elles ne préjugent pas de l’avis de Gwendal.

| Vue | Lecture | Beauté | Observation |
|---|---:|---:|---|
| [Aden](aden.jpg) | 8 | 8 | Le solde ressort. La jauge reste petite au bas du cadre. |
| [Zeila](zeila.jpg) | 8 | 8 | Le lieu et le mouillage se confondent en un seul titre. |
| [Tadjourah](tadjourah.jpg) | 8 | 8 | La note historique attire autant le regard que le nom. |
| [Berbera](berbera.jpg) | 8 | 8 | « La foire » reste en concurrence avec le nom du port. |
| [Carte · départ](depart.jpg) | 8 | 8 | Les destinations se lisent bien. L’aide est très longue. |
| [Carte · traversée](mer.jpg) | 7 | 7 | Moucha manque de contraste sur les eaux claires. |
| [Carte · poursuite](g2-poursuite.jpg) | 7 | 7 | Le halo aide. Le nom touche le cadre de Tadjourah. |
| [Houmed · sel](etal-tadjourah.jpg) | 8 | 8 | Zeila et Berbera sont cités. Berbera reste seul en ligne. |
| [Jama · peaux](etal-berbera.jpg) | 8 | 9 | Totaux remontés de 8 px. Surveiller le reflet à droite. |
| [Quai d’Aden](quai.jpg) | 7 | 8 | Contour réduit. L’aide au clavier reste près du bord. |
| [Commande à Aden](f1-offre.jpg) | 8 | 8 | Le délai est enfoui dans le texte de la commande. |
| [Choix à la foire](f2-foire.jpg) | 7 | 8 | Trois boutons à 18 px. Les libellés sont encore longs. |
| [Douane](f3-douane.jpg) | 8 | 8 | Le montant est lisible. Le risque du refus reste vague. |
| [Bétail à bord](f3b-moutons.jpg) | 7 | 8 | Le manque de fourrage se perd dans la ligne de cale. |
| [Livraison](f4-livraison.jpg) | 8 | 8 | La prime et le paiement sont dans la même phrase. |
| [Tolosa · nuit](g1-nuit.jpg) | 8 | 8 | Le prix du rachat reste en fin de bouton. |
| [Interception](g3-intercepte.jpg) | 8 | 8 | Bon contraste. Les trois actions ont un poids proche. |
| [Résidence](g4-residence.jpg) | 8 | 8 | Le changement de prix à Tadjourah reste peu explicite. |
| [Fin de saison](fin.jpg) | 8 | 8 | Le solde est noyé dans la phrase. Le mettre en évidence. |

## Après la revue de 1 h 30

- **Houmed** passe de 6 à 8 en lecture. Sur la première copie (3e9014e), il fallait déchiffrer les cours des trois autres ports. Dans la seconde (5226c16), le vendeur nomme les deux débouchés. Pour éviter le retour à la ligne sur « Berbera », essayer « Sel · 2 thalers le sac. Revente à Zeila et Berbera. » Les prix variables doivent rester calculés par le jeu.
- **Poursuite** passe de 6 à 7. Le halo de Claude identifie la menace. Le libellé long touche Tadjourah et, placé plus haut, il tombe sur Obock. Essai local sur ca70a86 avec le texte « Poursuite » centré **40 px sous** la position du bateau à 1280 × 720, halo inchangé. Voir [début](suivi-2.jpg), [virage](suivi-11.jpg) et [sortie du golfe](suivi-20.jpg). Les deux noms de ports restent dégagés. Le petit nom du golfe reste proche. Vérifier les autres caps avant de retenir ce réglage.
- **Foire**. Les trois choix tiennent à 18 px. Raccourcir en « Avec fourrage », « Sans fourrage » et « Revenir », en conservant chaque prix dans son bouton et les conséquences dans le récit. Les cadres existants suffisent.
- **Berbera**. Je donne au nouvel étal 8/10 en beauté et 9/10 en identité. La lumière du couchant, la natte tressée et les peaux liées le distinguent des autres ports. Le papier masque encore une partie de la crête. Référence du ticket #58, R. F. Burton, *First Footsteps in East Africa* (1856), [chapitre X](https://www.gutenberg.org/ebooks/6886). La disposition des enclos et la silhouette des monts Golis sont interprétées. Fond fixe 1280 × 720 en (0, 0), peaux 440 × 200 en (150, 470), six poses et calage de #56 conservés. [Composition sonore et sources](../../art/sons/BERBERA.md).

## Ce que vérifient les essais

Les réglages de la charte ont été appliqués dans une copie locale du jeu de Claude. Les scripts de jeu restent de son côté. Les captures sont annotées en JPEG pour limiter le poids du dépôt. Le dossier est exclu de l’import Godot.

- Rendu Linux Compatibilité, fenêtre 1600 × 900. Quatre ports au mouillage, deux marchands, quai et fin déclenchés sur la copie. Lecture ponctuelle de 7 à 13 i/s avec llvmpipe et plusieurs essais en parallèle. Le Latitude reste à mesurer. Aucun feu vert pour fusion.
- Les scénarios de Claude ont aussi été rejoués sur 5226c16 avec des attentes adaptées et des captures. La foire se termine le jour 6,4 avec dix moutons vivants et un gain de 76 thalers. Tolosa est intercepté le jour 7,7 et arrive libre à Aden le jour 10,6, avec 111 thalers et une majoration à Tadjourah. Les choix sont pilotés par script, certains états sont imposés. Ces parcours ne valident ni tous les boutons ni les autres dénouements.
- Les compteurs à cadence imposée dans les scénarios ne mesurent pas la fluidité. Godot indique des ressources encore ouvertes à la fermeture des essais. Aucun jugement sur le confort au bout de vingt minutes.
- Essai général à cadence imposée sur 5226c16, aller Aden–Zeila en 0,9 jour et retour en 3,1 jours, café vendu et solde de 183 thalers. Essai Berbera sur 3e9014e, 20 dattes vendues puis 20 ballots de peaux rapportés, solde de 192 thalers.
- Contrôle complémentaire sur ca70a86. Godot lit un seul lecteur d’ambiance de Berbera à −4 dB et reprend le son après le passage de 47,8 s à la boucle suivante. Sortie audio virtuelle, sans écoute sur haut-parleurs. L’export Linux local a enregistré le passage en image légère sous charge logicielle. Le moteur de développement garde l’image nette.
