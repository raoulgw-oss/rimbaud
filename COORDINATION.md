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

### 2026-12-20 — Aden, 1880 · approche du quai

**Gwendal a choisi B, le réalisme illustré au soleil couchant.** La voile écrue barrée de rouge identifie le boutre du joueur. Le ponton se détache sur les hauts-fonds turquoise. Garder la lumière dorée sur la gauche pour que les reflets ne masquent pas l’approche du quai.

![B — Réalisme illustré, arrivée à Aden au soleil couchant](docs/aden/B-realisme.jpg)

Ces images fixent une ambiance. La disposition du port est illustrative et les valeurs de l’interface sont fictives. La fluidité de cette scène reste à mesurer dans Godot.

#### Proposition de jeu pour Claude

Gwendal souhaite mêler aventure, commerce, jeu de rôle et stratégie autour de la péninsule Arabique, de la Corne de l’Afrique et des côtes iraniennes, dans la période 1850–1940. Commencer petit.

1. **Premier essai à Aden en 1880.** Piloter un seul boutre jusqu’au ponton. À portée, l’ancre s’éclaire. Le joueur accoste, consulte le marché puis reprend la mer. Vérifier qu’il reconnaît le quai et comprend quand accoster sans tutoriel.
2. **Premier trajet commercial.** Acheter du café à Aden, le transporter et le revendre dans un deuxième port à un prix différent. Afficher le gain au retour. Étendre ensuite le trajet au triangle Aden, Zeilah et Berbera avec cinq marchandises. Les prix et la cargaison sont à équilibrer.
3. **Après validation du trajet.** Introduire progressivement le vent, les provisions et le cycle jour/nuit. Réserver les choix d’équipage, les missions et les relations entre ports aux étapes suivantes.

#### Répartition proposée pour le premier essai

- **Claude** détermine la position, le cap et la vitesse du boutre, la zone d’accostage et l’état du marché. À convenir ensemble avant intégration, la position du point d’amarrage et le cadrage de la caméra.
- **Codex** prépare les calques du relief, du port et de la mer, le boutre séparé, le sillage et les icônes. L’interface montre le lieu, l’argent et la cale. La carte et le carnet peuvent attendre.
- **Test Linux sur le Latitude** à 1600 × 900 en mode Compatibilité. Comparer la même approche du quai avec décor fixe, puis avec sillage et reflets localisés. Viser 60 images/s. Si le coût augmente trop, réduire les effets sur l’eau en gardant l’interface nette. Aucun calcul complexe sur tout l’écran.

<details>
<summary>Comparer les deux autres directions artistiques</summary>

**A — Aquarelle historique.** Le grain du papier et les lavis rappellent un carnet de voyage.

![A — Aquarelle historique](docs/aden/A-aquarelle.jpg)

**C — Bande dessinée d’aventure.** Les contours noirs et les aplats de couleur accentuent les silhouettes.

![C — Bande dessinée d’aventure](docs/aden/C-bd.jpg)

</details>
