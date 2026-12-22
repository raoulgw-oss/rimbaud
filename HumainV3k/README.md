# Humain V3 · étude 11

Essai indépendant. Le visage de l’étude 10 a été écarté par Gwendal. Les deux portraits de l’étude 11 restent à juger. Retour au modelé de l’étude 07, éclairage stylisé par sommet du personnage, sol éclairé par le soleil d’Aden. Portraits en projection orthographique. Aucun changement dans le jeu.

## Marche commune

La correction intervient dans humain_v3.gd après lecture du mouvement initial. Le GLB et le fichier Blender seuls contiennent la prise avant correction. Utiliser echantillon("marche", temps) avec le script Godot pour retrouver la marche présentée. Le personnage avance localement vers +Z. Un cycle de deux pas couvre 1,08 m en 1,4583 s. Pour synchroniser le déplacement horizontal, phase = distance parcourue divisée par FOULEE, temps = phase multipliée par la durée du clip. Aucune translation automatique de la racine.

Une jambe reste en appui durant 60 % du cycle. Les départs sont décalés d’un demi-cycle. La semelle pivote autour du talon puis de la pointe. La flexion des jambes est déterminée par les longueurs des deux segments et la cible de cheville. Le haut du corps conserve le mouvement de la prise, déphasé pour l’opposition bras-jambes, avec raccord autour de la pose de préparation.

## Reproduction

Dans une copie de ce dossier, avec le patron voisin Humain53, utiliser Python avec bpy 5.3.1 et NumPy pour exécuter patron.py. Créer le dossier rendus puis importer atelier.glb dans Godot 4.8 Compatibilité. Exécuter studio.tscn puis bash planches.sh (ImageMagick). Les deux captures d’une même phase proviennent de la même image du moteur. Utiliser godot --headless -s appuis.gd et -s continuite.gd pour les mesures.

Sur 200 positions par cycle, 44 sommets de semelle par pied, trois corpulences, pénétration et dérive du pivot sous 1 mm sur plan horizontal à vitesse synchronisée. Ce contrôle ne teste ni les changements de direction, ni les pentes, ni le ressenti en jeu. La pose de repos, les vêtements et les visages ne valent pas validation.
