# Marche · essai 02 · genou au passage

Départ f4bee3d. [Comparaison](Passage.jpg) en Compatibilité, mince en haut, fort en bas. Même caméra orthographique, tenue, lumière et résolution de 336 × 560 par capture que dans la revue 01. Les deux angles ajoutés montrent le passage de trois quarts et le pas opposé. Référence qualitative pour l’extension en milieu d’appui — Perry et Burnfield, *Gait Analysis: Normal and Pathological Function*, 2e édition, 2010. Les angles mesurés ici décrivent le squelette du jeu.

La hauteur du bassin limitait la distance hanche-cheville. Dans Essais/Vision15/jeu/foulee.gd, le bassin remonte de 16 mm supplémentaires à mi-pas en régime établi, avec atténuation pour les petites amplitudes. Pas de modification des cibles des pieds ni du clip. Une hausse uniforme du coefficient de .014 à .030 a porté de 192 à 224 le nombre de mesures sous 6° de flexion sur 1 806. La fenêtre centrale seule en donnait encore 193. La restriction aux pas de régime rétablit 192. Ce seuil repère les quasi-extensions du solveur, sans valeur clinique.

| Critère à 0,81 s | Mince 01 → 02 | Fort 01 → 02 |
|---|---|---|
| Flexion en appui | 27,0° → 14,3° | 27,5° → 15,2° |
| Flexion en suspension | 59,9° → 55,1° | 59,7° → 54,9° |

[Mesures](flexion.csv) obtenues avec genou.gd sur le trajet de 1,84 m, toutes les 9 ms de 0 à 2,7 s. Angle entre cuisse et jambe, 0° en extension. Départ et arrêt identiques aux précisions consignées. [Appuis](appuis.txt) sur six parcours et trois corpulences, dérive maximale 0,000989 mm et pénétration maximale 0,000232 mm sur semelles rigides. Les coordonnées Z arrondies au mm des poignets, épaules et pied droit sont identiques aux neuf instants par gabarit.

Godot 4.8 stable 6b1d9928d, Mesa llvmpipe logiciel. Utiliser les commandes du journal, remplacer test.gd par genou.gd pour les angles et gl_compatibility par forward_plus pour le second rendu. Aucun import de modèle, Blender et MPFB non utilisés. GLB inchangé, 6 852 468 octets, 147 858 triangles indexés et une matière source selon la revue 01. Temps d’image, appels de dessin, Latitude, déformation fine et contacts sur quai non évalués.

Le profil paraît moins accroupi. Le buste reste en retrait et les jambes se superposent au passage. Vérifier le rythme vertical en mouvement avant validation. Variante à examiner dans l’atelier uniquement.
