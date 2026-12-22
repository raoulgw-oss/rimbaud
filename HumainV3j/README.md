# Humain commun V3 · étude 10

Atelier indépendant. La branche sources-blender conserve les jalons sans fusion dans le jeu.

## Schéma de l’objet

Un patron humain adulte partagé porte un squelette de 53 os, les animations repos et marche et la même topologie pour les deux corpulences. Chaque exemplaire possède son état de pose. Les six maillages visibles ou optionnels réutilisent leurs ressources. Le corps complet masqué reste dans Blender, seule la peau exposée par la tenue est exportée avec les autres modules.

| Attribut | Réglage dans Godot | Portée |
|---|---|---|
| Corpulence | ajuster(0.0 à 1.0) | De normal à corpulent, tête, cou, mains, jambes et tenue |
| Visage | visage_b(false ou true) | Deux visages témoins entiers avec leur implantation capillaire |
| Couleur de peau | choisir_peau(Color) | Couleur de base sRGB avant éclairage, visage, cou, mains. La teinte initiale est ac8278 |
| Cheveux et moustache | configurer_pilosite(bool, bool) | Visibilité indépendante |
| Mouvement | echantillon(clip, temps) | repos et marche partagés, horloge par exemplaire |

Appeler visage_b et configurer_pilosite après insertion dans la scène. Les teintes sont partagées par couleur sur 8 bits par canal. Utiliser une palette stable pour éviter d’accumuler des matériaux. Une teinte supplémentaire crée un matériau de peau partagé, sans dupliquer les maillages. Le mélange des pigments est calculé par sommet. Le masque dans l’alpha des couleurs protège les éléments internes de la tête. Le shader ne charge aucune texture.

## Ordre de travail

1. Vérifier le choix du portrait et la marche commune, notamment les appuis et les glissements.
2. Traiter ensuite la taille, l’âge puis le choix de vêtements, actuellement absents. Une seule tunique de contrôle.
3. Avant de passer à Rimbaud, vérifier les gestes et le portrait de référence.

## Reproduction

Le lanceur historique appelait le Blender système 4.3.2. L’étude 10 impose bpy 5.3.1 pendant la construction. Le patron d’entrée Humain53/Adulte.blend est conservé. Dans une copie de ce dossier, lancer avec Python équipé de bpy 5.3.1 et NumPy la commande `python patron.py`. Elle ouvre le patron et reconstruit source/Humain-V3.blend et atelier.glb. Garder source/.gdignore.

Ouvrir project.godot dans Godot 4.8 Compatibilité après création de rendus. Utiliser studio.tscn pour les captures. Soleil, ambiance et brume repris des réglages extérieurs d’Aden, décor neutre, portraits à 1,50 m de l’axe, champ vertical de 17°. Le mode de mesure utilise `--disable-vsync --resolution 1280x720 --max-fps 0 -- --mesure`, deux personnages en marche avec deux teintes, 20 images de chauffe et 100 intervalles de rendu. Aucun test sur le Latitude.

Mesure llvmpipe Mesa 25.0.7 en logiciel, quatre cœurs alloués, MSAA 2×. Moyenne 3,03 i/s, médiane 322,1 ms, 95e centile 398,2 ms. Une seule série, insuffisante pour attribuer un gain à la migration. Les extensions de compression optionnelles Draco et MeshOptimizer sont absentes, export GLB standard. Le fichier Blender est compressé.
