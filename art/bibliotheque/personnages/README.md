# Personnage

Point d’entrée commun pour les voyageurs d’Aden et de Zeila. Le parent situe et oriente chaque apparition. Les gestes, l’attention et la posture restent individuels. Les modèles restent aux chemins historiques pour éviter tout double import.

| Identité | Source dans art/ports/aden | Hauteur de la pose visible | Ancrage |
|---|---|---:|---|
| Rimbaud | arthur_aden.glb et humain_v2.glb | 1,82 m en expédition | sol aux pieds, accessoires et tête sur les points d’attache de la tenue |
| Righas | righas.glb | 1,45 m dans sa pose actuelle | sol sous le personnage |

Les dimensions sont celles des maillages visibles dans Godot avant déformation du shader. Pour Rimbaud, appeler Personnage.rimbaud(parent) en expédition et ajouter true aux balances. Le corps V2 et les gestes spécialisés restent ceux du pilote. Chaque apparition a son propre squelette.

Pour Righas, appeler Personnage.righas(parent) à Aden et Personnage.righas(parent,true,"Righas") à Zeila pour conserver ses ombres et le repère du jeu. Son corps MakeHuman assis porte les 53 os du maître V2 avec des pivots ajustés à sa posture. Le visage, les habits et la malle restent propres à Righas. Le contrôleur anime la tête et le thorax et compense le mouvement aux clavicules. Ne pas appliquer directement la marche du modèle debout à cette pose de repos. Les huit formes de Rimbaud ne sont pas reprises. Ses matériaux sont partagés par pigment et doivent rester immuables. Toute future variation individuelle doit utiliser des paramètres d’instance ou une copie locale du seul matériau qui change.

## Marchands au comptoir

Le point d’entrée `Personnage.au_comptoir(said)` instancie les deux modèles assis. Le contrôleur `assis.gd` conserve les expressions, les ombres, le dialogue et le geste lié à chaque marchand. Les deux costumes assis sont liés au squelette V2 et réutilisent les poids dessinés sur les anneaux de la manche.

Chez Bardey, le maillage Costume est lié aux 53 os V2. Les pivots suivent la pose assise. Le siège reste sur la racine. La poitrine suit la respiration avec compensation aux clavicules. L’avant-bras droit articule le tissu du coude selon les poids des anneaux de manche. Le groupe main-plume V13 conserve son pivot et ses microgestes, le visage ses expressions. Ni les doigts ni le visage ne sont déformés par les os V2. Le calcul du détail apparent est commun aux trois identités articulées. Les seuils dépendent du cadrage du comptoir.

### Saïd entre le comptoir et le quai

Après avoir créé le marchand assis, appeler `Personnage.said_au_quai(parent, modele)` avec le nœud de proximité du quai et le contrôleur assis. Conserver le contrôleur renvoyé et appeler `actualiser(camera,temps)` lorsque la version proche est visible. Le port reste responsable du choix de l’apparition et du passage à la silhouette éloignée.

Le visage, le turban et le gilet partagent leurs maillages. Les matériaux dont le corps debout change l’état sont locaux, y compris les fibres de la barbe. Les deux squelettes partagent les noms et la parenté, avec des pivots adaptés aux poses. La posture assise anime le costume et garde le geste spécialisé du poignet. Au quai, les manches et les mains sont liées au squelette debout. Une compensation au coude maintient la paume contre la poitrine. Le bas du corps reste celui du décor d’Aden. Les cycles de marche et les morphologies du maître ne sont pas intégrés à ces poses.

### Figurants en pose fixe

`Personnage.figurant` instancie un maillage existant avec son ancrage, son orientation, une matière partagée et une portée fournis par le port. À Zeila, les douze adultes disposent de niveaux de détail natifs pour les vues éloignées. La pose et le maillage de près sont conservés. Ces figurants ne sont pas encore animés par le squelette V2. Voir [les comparaisons](../../../docs/avis/zeila-distance/README.md).

## Abdi après le pilote Rimbaud

Le catalogue `habitants.gd` associe un nom à un modèle complet. La pose locale est fournie à `placer`. Le port partage le grain et l’atlas des portraits. Chaque figurant fixe reçoit sa propre silhouette d’ombre. Pour un héros animé, conserver le visage sculpté entier et vérifier l’ombre pendant les déformations.

La première version animée d’Abdi se limite à respirer, marcher, se tourner vers le joueur, parler et présenter un objet. Le jeu déclenche ces gestes et reste propriétaire des dialogues et des transactions. Le passage au squelette V2 nécessite un maillage réellement lié aux os, des appuis vérifiés et un essai du vêtement sur deux corpulences. Voir la [règle commune](../README.md).

## Interface proposée avec le jeu, ticket #81

Les appels concernent la scène du port. Claude contrôle leur déclenchement et vérifie leur présence avec `has_method`. Une méthode disponible ne garantit pas que tous les personnages possèdent déjà le geste. Prévoir un contrôle de l’identité et du repère avant de lancer un déplacement.

| Appel | État au 22 décembre | Sens |
|---|---|---|
| `montrer_pnj(nom, oui)` | Aden et Zeila | Présence du personnage. Vérifier les cas de trajet actif et de zone d’interaction avant de supposer l’appel sans effet en cas de répétition. |
| `faire_partir(nom, repere)` | Aden, Rimbaud vers embarquer | Marche puis disparition. Les autres cas peuvent masquer immédiatement le personnage. |
| `aller_vers(nom, repere)` | Prévu | Marche puis maintien sur place. |
| `regarder(nom, cible)` | Prévu | Oriente le regard vers joueur ou un repère. |
| `parler(nom, oui)` | Prévu | Accompagne visuellement la parole. |
| `presenter(nom, objet)` | Prévu | Présente la marchandise sans transaction. |
| `geste(nom, quoi)` | Facultatif | Geste propre au personnage. |
