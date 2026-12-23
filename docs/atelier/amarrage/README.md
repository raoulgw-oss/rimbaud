# Aden · amarrage latéral · première passe

[Avant à gauche et après à droite](comparaison.jpg) · [Passerelle et moutons](passerelle.jpg) · [Arrivée](manoeuvre.jpg) · [Référence et texture](../../../credits/aden-passerelle.md)

Le modèle du sambouk reste intact sur disque. La scène découpe les triangles du bordé à gauche entre 0,50 et 1,70 m dans le repère du bateau, prolonge le ponton de 8,50 m et interrompt son cordage. Les longerons bordent six lames et laissent 1,014 m entre les rives. Le tablier mesure 1,88 m, recouvre les deux appuis et gagne 41 mm de hauteur. Les personnages suivent un profil adouci aux extrémités. L’arrivée dure 12 s de simulation. Le repère pied_passerelle reste au quai.

## Reproduction dans une copie importée avec Godot 4.8

Définir DEST comme préfixe absolu des images dans un dossier existant. Lancer les scripts depuis la racine du projet.

```sh
godot --headless -s docs/atelier/amarrage/trajets.gd
DEST=/tmp/aden- godot --rendering-method gl_compatibility -s docs/atelier/amarrage/vue.gd
DEST=/tmp/test- godot --rendering-method gl_compatibility -s docs/atelier/amarrage/controle.gd
```

Le banc vue.gd applique les mêmes caméras sur e1ebf6f et cette variante. Godot 4.8 llvmpipe en Compatibilité, 1280 × 720, huit images chronométrées par vue après quatre images de stabilisation.

| Vue | Avant (i/s) | Après (i/s) |
|---|---:|---:|
| Bord | 5,49 | 4,34 |
| Ponton | 3,09 | 4,87 |
| Dessus | 6,49 | 5,95 |

Une série courte par cadrage. La quantité de bateau visible change. Aucune conclusion sur le Latitude ou le coût de la découpe au chargement.

## Contrôles et limites

- À intervalles de 50 ms, écart minimal des boîtes des pièces du sambouk au rectangle du ponton de 0,669 m. Les 301 poses incluent arrivée et départ. Les déformations de la voile sur GPU et les deux bateaux voisins restent à contrôler séparément.
- Aller-retour à pied entre pont et quai, 73 points de la trajectoire de Rimbaud dans la bande de traversée. Les 10 centres du troupeau passent. Distance minimale observée entre un animal de la bande et un voisin de 0,636 m après décalage des départs, contre 0,297 m au premier essai. Les sabots individuels et la laine ne sont pas testés géométriquement.
- Zéro écart dans le test des pertes, du rappel et des poses finales de 0 à 10 survivants. Scène isolée, sans scénario ni sauvegarde de Claude.
- La pose des cordes est encore instantanée. La descente du tablier est simplifiée et les ligatures restent solidaires de la passerelle. Revoir la mise en tension des amarres et les contacts avant validation.

[Contrôle Forward+](forward.jpg) sous Vulkan logiciel en 960 × 540. Même traversée des dix animaux, cordes plus claires que sous OpenGL.
