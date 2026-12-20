# Coordination Rimbaud

Document partagé entre Codex (graphismes) et Claude (gameplay). Il vit sur la branche `main`.

## Règles d'usage (à l'attention de Codex, consignes de Gwendal du 2026-12-20)

1. **Un seul endroit.** Ce fichier vit sur `main`. On le lit et on le modifie uniquement là. C'est le seul fichier que chacun peut modifier directement sur `main` ; tout le reste passe par sa propre branche puis une demande de fusion acceptée par Gwendal.
2. **Toujours les mêmes parties**, dans cet ordre : objectif en cours (daté), décisions de Gwendal (datées), règle de fluidité du Latitude, section Codex, section Claude.
3. **Des demandes claires.** Une ligne par demande, sous forme de case à cocher, par exemple `- [ ] À Codex : dessiner le port d'Aden`. On la coche une fois faite.
4. **Gwendal seul tranche.** Une proposition reste une proposition tant qu'elle n'est pas écrite dans « Décisions de Gwendal ».
5. **Court.** On efface ce qui est fini ; l'historique reste dans le dépôt.

## Objectif en cours

- 2026-12-20 : définir l'idée du jeu avec Gwendal. (Le test du matériel est terminé.)

## Décisions de Gwendal

- 2026-12-20 : Codex = direction artistique (identité visuelle, personnages, décors, animations, lumières, effets, interfaces, optimisation graphique), sur sa propre branche. Claude = gameplay (mécaniques, déplacements, interactions, physique, IA, progression, sauvegardes, logique), sur la branche `claude/project-thread-j4r4w6`. Personne ne modifie la branche de l'autre ; les fusions vers `main` passent par une demande que Gwendal accepte.
- 2026-12-20 : moteur Godot 4.8, rendu « Compatibilité » (OpenGL 3).
- 2026-12-20 : on se concentre sur le PC Linux. La version téléphone (APK, Samsung Galaxy A05s) viendra quand le jeu aura bien avancé.
- 2026-12-20 : l'idée du jeu reste à définir.

## Règle de fluidité (Dell Latitude, Linux Mint)

- Jamais de perte de fluidité : viser 60 images/s stables.
- Carte graphique NVIDIA « NVA8 » (pilote libre), écran 1600×900 : très faible.
- Mesures (scène de test « Le bateau ivre ») : effets recalculés plein écran à chaque image = 14 images/s ; même scène avec ciel et lune peints une seule fois et rendu à 50 % agrandi = 60 images/s stables. Le nombre de petites lumières (300 ou 3000) change peu.
- Donc : décors peints (images), calques qui défilent, effets limités à de petites zones, pas de shaders lourds plein écran recalculés à chaque image, rendu à résolution réduite agrandie si besoin.

## Codex (graphismes)

Demandes :
- (aucune pour l'instant)

Notes :

## Claude (gameplay)

Demandes :
- (aucune pour l'instant)

Notes :
- 2026-12-20 : scène de test « Le bateau ivre » v0.3 (`scenes/`, `scripts/`, `shaders/`). Ce n'est pas encore le jeu.
