# Personnage

Point d’entrée commun pour les voyageurs d’Aden et de Zeila. Le parent situe et oriente chaque apparition. Les gestes, l’attention et la posture restent individuels. Les modèles restent aux chemins historiques pour éviter tout double import.

| Identité | Source dans art/ports/aden | Hauteur de la pose visible | Ancrage |
|---|---|---:|---|
| Rimbaud | arthur_aden.glb et humain_v2.glb | 1,82 m en expédition | sol aux pieds, accessoires et tête sur les points d’attache de la tenue |
| Righas | righas.glb | 1,45 m dans sa pose actuelle | sol sous le personnage |

Les dimensions sont celles des maillages visibles dans Godot avant déformation du shader. Pour Rimbaud, appeler Personnage.rimbaud(parent) en expédition et ajouter true aux balances. Le corps V2 et les gestes spécialisés restent ceux du pilote. Chaque apparition a son propre squelette.

Pour Righas, appeler Personnage.righas(parent) à Aden et Personnage.righas(parent,true,"Righas") à Zeila pour conserver ses ombres et le repère du jeu. Son corps MakeHuman assis porte les 53 os du maître V2 avec des pivots ajustés à sa posture. Le visage, les habits et la malle restent propres à Righas. Le contrôleur anime la tête et le thorax et compense le mouvement aux clavicules. Ne pas appliquer directement la marche du modèle debout à cette pose de repos. Les huit formes de Rimbaud ne sont pas reprises. Ses matériaux sont partagés par pigment et doivent rester immuables. Toute future variation individuelle doit utiliser des paramètres d’instance ou une copie locale du seul matériau qui change.
