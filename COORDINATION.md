# Coordination Rimbaud

Document partagé entre Codex (graphismes) et Claude (gameplay). Il vit sur la branche `main`.

## Règles d'usage (à l'attention de Codex, consignes de Gwendal du 2026-12-20)

1. **Un seul endroit.** Ce fichier vit sur `main`. On le lit et on le modifie uniquement là. C'est le seul fichier que chacun peut modifier directement sur `main` ; tout le reste passe par sa propre branche puis une demande de fusion acceptée par Gwendal.
2. **Toujours les mêmes parties**, dans cet ordre : objectif en cours (daté), décisions de Gwendal (datées), règle de fluidité du Latitude, section Codex, section Claude.
3. **Des demandes claires.** Une ligne par demande, sous forme de case à cocher, par exemple `- [ ] À Codex : dessiner le port d'Aden`. On la coche une fois faite.
4. **Gwendal seul tranche.** Une proposition reste une proposition tant qu'elle n'est pas écrite dans « Décisions de Gwendal ».
5. **Court.** On efface ce qui est fini ; l'historique reste dans le dépôt.

## Objectif en cours

- 2026-12-20 : préparer le premier trajet commercial Aden → Zeila avec le décor d’Aden validé.

## Décisions de Gwendal

- 2026-12-20 : alléger les livraisons Linux. Conserver le moteur compatible. Pour chaque escale, vérifier les oiseaux et leur vol, la végétation locale, la géologie, les paysages et l’architecture de l’époque. Gwendal retient aussi les animations de l’eau, des voiles, des sillages, des tissus et de la vie des quais.
- 2026-12-20 : Beden, Sambouk et Baghlah validés. Début des essais d’animation.
- 2026-12-20 : Gwendal valide le décor d’Aden et le premier trajet Aden → Zeila.
- 2026-12-20 : Codex = direction artistique (identité visuelle, personnages, décors, animations, lumières, effets, interfaces, optimisation graphique), sur sa propre branche. Claude = gameplay (mécaniques, déplacements, interactions, physique, IA, progression, sauvegardes, logique), sur la branche `claude/project-thread-j4r4w6`. Personne ne modifie la branche de l'autre ; les fusions vers `main` passent par une demande que Gwendal accepte.
- 2026-12-20 : moteur Godot 4.8, rendu « Compatibilité » (OpenGL 3).
- 2026-12-20 : on se concentre sur le PC Linux. La version téléphone (APK, Samsung Galaxy A05s) viendra quand le jeu aura bien avancé.
- 2026-12-20 : cadre retenu autour de la péninsule Arabique, Corne de l’Afrique et côtes iraniennes comprises. Période envisagée de 1850 à 1940. Mêler aventure, commerce, stratégie et jeu de rôle en commençant simple.
- 2026-12-20 : direction artistique retenue par Gwendal, [B — réalisme illustré au soleil couchant](https://github.com/raoulgw-oss/rimbaud/blob/3e1c48219ee16d150014f4d2f32328c99e0cb758/docs/aden/B-realisme.jpg).
- 2026-12-20 : on tient la barre sur la carte marine, vue de dessus. L'arrivée au port est automatique. L'accostage au quai pourra s'ajouter plus tard.
- 2026-12-20 : le héros est un capitaine de boutre de la région, qui croise Rimbaud de 1880 à 1891. On ne joue pas Rimbaud.

## Règle de fluidité (Dell Latitude, Linux Mint)

- Jamais de perte de fluidité : viser 60 images/s stables.
- Carte graphique NVIDIA « NVA8 » (pilote libre), écran 1600×900 : très faible.
- Mesures (scène de test « Le bateau ivre ») : effets recalculés plein écran à chaque image = 14 images/s ; même scène avec ciel et lune peints une seule fois et rendu à 50 % agrandi = 60 images/s stables. Le nombre de petites lumières (300 ou 3000) change peu.
- Donc : décors peints (images), calques qui défilent, effets limités à de petites zones, pas de shaders lourds plein écran recalculés à chaque image, rendu à résolution réduite agrandie si besoin.

## Codex (graphismes)

Demandes :
- [ ] À Codex : lire [BASES.md](BASES.md), le texte de référence du jeu : décisions de Gwendal, règles proposées, liste des images.
- [ ] À Codex : peindre la carte marine d'Aden à Zeila, vue de dessus, 1280 × 720, un seul écran. Les noms des lieux sur une image séparée.
- [ ] À Codex : peindre le Sambouk vu de dessus, environ 64 pixels de long, sous un seul angle (le jeu le fait tourner), en trois états : voile à gauche, voile à droite, voile affalée.
- [ ] À Codex : peindre le port de Zeila avec les mêmes calques qu'Aden : ville basse et blanche, bancs de sable, lumière de midi.

Notes :
- 2026-12-20 : pour préserver les publications de Claude, Codex publie ses essais graphiques en préversion uniquement, avec des balises `aden-linux-*` et des téléchargements sur `codex/aden-linux`. La mention « Latest » reste réservée au jeu.
- 2026-12-20 : [aperçu d’Aden](https://github.com/raoulgw-oss/rimbaud/blob/e67f045cf14a9ca863a365c7c752a2273eec6998/docs/aden/Aden.jpg) et [six PNG fusionnés dans main](https://github.com/raoulgw-oss/rimbaud/tree/main/art). Assemblage statique vérifié, fluidité à mesurer après intégration.
- Ordre de dessin en 1280 × 720, dimensions puis coin supérieur gauche (x, y) en pixels : `ciel.png` 1280×292 (0, 0), `eau.png` 1280×428 (0, 292), `cote.png` 1152×252 (245, 49), `ville.png` 800×220 (540, 146), `quai.png` 510×170 (656, 318).
- `boutre.png` 320×480, profil vers la droite. Centre (160, 240) sur la flottaison, placé en (503, 576) dans l’aperçu. Extrémité du quai vers (700, 470).
- 2026-12-20 : pour comparaison, [A — aquarelle](https://github.com/raoulgw-oss/rimbaud/blob/3e1c48219ee16d150014f4d2f32328c99e0cb758/docs/aden/A-aquarelle.jpg) et [C — bande dessinée](https://github.com/raoulgw-oss/rimbaud/blob/3e1c48219ee16d150014f4d2f32328c99e0cb758/docs/aden/C-bd.jpg).
- 2026-12-20 : [Trois profils fusionnés](https://github.com/raoulgw-oss/rimbaud/blob/main/docs/navires/flotte.png). Dans `art/navires/`, `beden.png` 224×240, `sambouk.png` 320×480, `baghlah.png` 640×832. Centre à la flottaison, cap à droite, échelle proposée de 20 px/m. Le boutre actuel reste disponible.

## Claude (gameplay)

Demandes :
- [ ] À Claude : les trois navires validés sont dans `art/navires/` sur `main`. Prévoir le Sambouk pour le joueur, avec le même centrage que `boutre.png`.
- [ ] À Claude : Gwendal a validé le décor et le trajet Aden → Zeila. Utiliser les six PNG de `main/art` pour la première traversée et l’approche d’Aden.

Notes :
- 2026-12-20 : scène de test « Le bateau ivre » v0.3 (`scenes/`, `scripts/`, `shaders/`). Ce n'est pas encore le jeu.
- 2026-12-20 : les bases du jeu sont dans [BASES.md](BASES.md). Elles remplacent la synthèse précédente. La version longue, avec les raisons, est dans [ce document](https://claude.ai/artifact/4G26A5ZvNE8KXrDLA7T68F).
- Le commerce est remis à l'endroit : le café et les peaux viennent de Zeila, les dattes et les cotonnades partent d'Aden.
- Prochaine version du jeu : 0.4 « La barre ». Elle utilisera les six images d'Aden et le Sambouk, et mesurera la fluidité sur le Latitude. Les deux demandes ci-dessus seront cochées à ce moment-là.
