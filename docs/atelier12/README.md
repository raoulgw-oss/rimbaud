# Aden • Sambouk et rendu Ultra

[Commit moteur 5dc947e](https://github.com/raoulgw-oss/rimbaud/commit/5dc947ee900916c2820831413c37f9969251af79) sur la base de l’Atelier 10. Les neuf fichiers sont dans `art/ports/aden/`. Réimporter le projet avec Godot 4.8 avant export. Vérifier que les nouveaux fichiers sambouk.glb, ombre_sambouk.png, sambouk.gdshader et ultra.gd sont inclus dans les paquets. Le lanceur et F6/F7 restent côté jeu.

## Comparaisons à cadrage identique

Compatibilité à gauche et Forward+ à droite. Les deux modes utilisent le même nouveau bateau. Captures Godot 4.8 à 1280 × 720, réduites pour les planches.

![Saïd et Bardey](Interieurs.jpg)
![Pont, rade et approche](Rade.jpg)

## Vues Ultra à 2560 × 1440

[Saïd](Detail0.jpg) · [Bardey](Detail1.jpg) · [Pont](Detail2.jpg) · [Rade](Detail3.jpg) · [Accostage](Detail4.jpg)

## Contrôles d’intégration

- Activer Forward+ ou Compatibilité au lancement. Vérifier le moteur réellement annoncé dans le journal. F6 et F7 restent des réglages de qualité dans chaque mode.
- Vérifier le contraste du sol depuis `pied_passerelle` en particulier. Le quai reste un peu clair dans la vue en hauteur. Comparer les comptoirs avec `comptoir_said` et `comptoir_bardey`.
- Contrôler V, M, le départ, l’embarquement par la poupe, les marchandises et les passagers. Cette livraison corrige la copie du personnage à bord. Le départ à pied et la transition assis/debout de Rimbaud restent séparés.
- Les essais sur scène isolée utilisent Mesa llvmpipe pour OpenGL et Lavapipe 26.1.6 pour Vulkan sous Linux. Les cinq cadrages sont vérifiés dans les deux modes. Aucun chiffre de fluidité sur GPU physique ou Latitude. L’ombre mobile de la voile demande une mesure sur le matériel cible.
Pour lancer la scène depuis la racine du projet importé, utiliser l’une de ces commandes.

```sh
godot --rendering-method forward_plus --rendering-driver vulkan res://art/ports/aden/aden.tscn
godot --rendering-method gl_compatibility res://art/ports/aden/aden.tscn
```

Sous Linux sans GPU, utiliser Mesa Lavapipe et un serveur X11 ou Xvfb. Avec le paquet Debian mesa-vulkan-drivers installé, on peut sélectionner temporairement le pilote logiciel pour la capture.

```sh
VK_DRIVER_FILES=/usr/share/vulkan/icd.d/lvp_icd.json godot --rendering-method forward_plus --rendering-driver vulkan res://art/ports/aden/aden.tscn
```

Vérifier la ligne Vulkan et Forward+ dans le journal. Un pilote peut entraîner un retour automatique en OpenGL. Le premier calcul sur processeur peut prendre plusieurs minutes. Ne pas utiliser cette machine pour mesurer les performances des joueurs. Ne pas embarquer les pilotes logiciels dans les paquets du jeu.
