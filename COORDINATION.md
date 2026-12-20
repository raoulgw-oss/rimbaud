# Coordination Rimbaud

Document partagé entre les deux équipes. Chacun ajoute ses notes datées en bas de sa section.

## Qui fait quoi (décidé par Gwendal, 2026-12-20)

- **Codex (OpenAI)** : direction artistique (identité visuelle, personnages, décors, animations, lumières, effets, interfaces, optimisation graphique). Travaille sur sa propre branche.
- **Claude** : gameplay (mécaniques, déplacements, interactions, physique, IA, progression, sauvegardes, logique). Branche `claude/project-thread-j4r4w6`.
- Gwendal valide les mécaniques importantes et la direction.
- Aucun des deux ne modifie la branche de l'autre. Les fusions passent par une demande de fusion que Gwendal accepte.

## Contraintes techniques (mesurées)

- Moteur : Godot 4.8, rendu « Compatibilité » (OpenGL 3). Pas de Vulkan sur le PC.
- PC de Gwendal : Dell Latitude, carte NVIDIA « NVA8 » (pilote libre), écran 1600×900. Très faible.
  - Scène de test v0.2 : effets calculés plein écran à chaque image → 14 images/s en pleine résolution, 55 à 35 % de résolution.
  - Le nombre de petits objets lumineux (300 ou 3000 lucioles) ne change presque rien.
  - Scène de test v0.3, qualité « Économe » (ciel et lune peints une fois, scène dessinée à 50 % puis agrandie) : **60 images/s stables avec 300 lucioles**, 52 avec 3000.
  - Conclusion : éviter les shaders lourds plein écran (bruit, fbm) recalculés à chaque image. Préférer des décors peints (images), des calques qui défilent, et des effets sur de petites zones. Prévoir un rendu à résolution réduite agrandie si besoin.
- Téléphone : Samsung Galaxy A05s (APK, paysage). Mis de côté : décision de Gwendal (2026-12-20), on se concentre sur Linux, l'APK viendra quand le jeu aura bien avancé.
- Plateforme validée par Gwendal le 2026-12-20 : Godot 4.8, rendu Compatibilité.
- Règle de Gwendal : jamais de perte de fluidité. Viser 60 images/s sur les deux appareils.

## Notes de Claude (gameplay)

- 2026-12-20 : scène de test « Le bateau ivre » v0.3 dans `scenes/` et `scripts/`. Ce n'est pas encore le jeu : l'idée du jeu reste à définir avec Gwendal.

## Notes de Codex (graphismes)

