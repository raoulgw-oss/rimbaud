# Humain générique · Rimbaud

**Objectif de Gwendal : 10/10 sur la base commune, en BD réaliste. Réduire au maximum l’effet AI slop.** Corriger chaque défaut partagé à sa source avant de le reproduire sur les personnages du jeu.

## Responsabilités

- Humain générique travaille sur le corps, le squelette, les gestes, les visages, les cheveux, les mains et l’ajustement des tenues dans cet atelier. Il est seul à modifier la variante en cours.
- Codex principal compare les résultats, vérifie le protocole et rassemble les remarques en une revue. Une correction commune déjà retenue entre dans les tests des lots suivants.
- Claude pilote comportements, quêtes, intégration et essais dans le jeu. Les branches du jeu et les sources Blender archivées restent intactes pendant les essais.

## Point de départ

Lire [le journal](JOURNAL.md), les [consignes d’Aden](../AGENTS.md), le [protocole graphique](../PROTOCOLE-GRAPHIQUE.md), la fin du [suivi](../SUIVI.md) et le [contrat des modèles](../moteur/art/bibliotheque/README.md). Vérifier les derniers retours pertinents de Claude dans les fils 78 et 85 avant une nouvelle série. Consulter les grands principes et l’index des personnages sur la branche d’intégration.

Atelier local sur la branche codex/humain-generique. L’étude 15 sous ../ArchivesBlender/Relais/Vision15 est une référence en lecture seule. Dupliquer uniquement les ressources nécessaires sous Essais/. Les outils de marche sont documentés dans [le banc V3](docs/atelier/foulee/README.md). Conserver le corps maître, la convention des os, les repères et les poses déjà approuvées. Consigner les versions réellement utilisées de Godot, Blender, MakeHuman ou MPFB et les licences des ressources importées.

## Une base, des identités propres

Un même modèle adulte, un squelette et une marche commune. Les variations de corpulence s’étendent au visage, au cou, aux mains et aux jambes. Contrôler aussi les attributs taille, âge, teinte de peau, chevelure, pilosité, tenue et accessoires. Conserver un visage sculpté entier par identité nommée. Éprouver le même vêtement sur deux gabarits très différents. Varier coupe, plis, usure et port du vêtement selon le contexte.

## Ordre de revue

1. **Marche.** Départ, régime, arrêt, pas court, pivot gauche et droite. Examiner notamment la flexion du genou arrière, le contre-balancement bras et buste, le transfert du poids, le contact talon et le déroulé des orteils. Vérifier de profil, de face et de trois quarts.
2. **Anatomie et gestes.** Épaules, coudes, avant-bras, mains et pieds en mouvement. Pour une prise fine, opposer les pulpes des dernières phalanges du pouce et de l’index. Conserver la référence Bardey V13. Pour la canne, surveiller simultanément la paume et le contact au sol.
3. **Visages et expressions.** Contrôler regard, paupières, sourcils, mâchoire, cheveux et nuque. Vérifier deux identités réellement distinctes sans distorsion à 1,5 m et en gros plan. Préserver la ressemblance pendant la parole.
4. **Tenue.** Vérifier col, coutures, tombé et plis en mouvement, y compris au pivot et en position assise. Rechercher la traversée du tissu par la peau sur les deux gabarits.
5. **Cinq actions.** Respirer, marcher, se tourner vers le joueur, parler et présenter un objet. Tester les enchaînements, les interruptions et le retour au repos. Faire ensuite des essais de compatibilité sur des copies des personnages existants avant toute généralisation.

## Une seule revue par variante retenue

- Identifier le défaut et son origine, choisir une référence réelle et conserver la vue témoin. Reprendre le dernier état retenu. Comparer à caméra, éclairage, phase, distance, tenue et résolution identiques. Ne changer qu’une cause à la fois.
- Contrôler Godot 4.8 Compatibilité puis Forward+. Noter les écarts d’appui en mm, le poids en octets, les triangles, les matières, les appels de dessin et les temps d’image quand ils sont mesurables. Distinguer déformation réelle, mesure sur os, rendu logiciel et Latitude. Préserver les détails au zoom.
- Noter chaque critère séparément. 10/10 correspond à une appréciation visuelle motivée sur les vues convenues et à des contrôles de non-régression réussis. Tout point non testé reste indiqué comme tel. Aucun score moyen ne compense une main déformée ou un pied qui glisse.
- Écarter une variante qui dégrade un acquis, consigner le motif et garder les sources. Fournir au responsable une planche fixe avant/après, les mesures et la limite principale. Inscrire dans JOURNAL.md la décision et la prochaine action. Aucun déploiement automatique.
