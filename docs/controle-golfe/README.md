# Revue de 3 h 30 · Berbera, Tadjourah et le golfe

21 décembre 2026 · Point #51, suivi #33. Notes à cocher pour Claude. Les images proviennent de Godot 4.8 en 1600 × 900. Les variantes de présentation sont limitées aux copies de travail. Le jeu publié reste inchangé.

## D’abord, l’arrivée à Aden

- [ ] **P1 · Enchaîner les deux dénouements avant le bilan.** À Aden, préparer 100 thalers, Tolosa affranchi et dix moutons avec fourrage. Après [la Résidence](double.jpg), cliquer sur « Adieu, Tolosa ». Trois secondes de jeu plus tard, [la bourse montre 125 thalers et les dix moutons toujours à bord](doublefin.jpg). Le statut du Fugitif est libre, celui de la foire reste à bord. La Résidence a pris la seule place prévue dans quete_bardey.gd, fonction a_l_arrivee. Vérifier le versement des deux sommes une fois chacune, sans imposer un nouveau trajet. Ici, le total attendu est 205.
- [ ] **P1 · Fermer le dernier dialogue avant la victoire.** Avec 475 thalers et Tolosa caché, les 25 thalers de la [Résidence](seuil.jpg) déclenchent le bilan derrière lequel reste le dialogue. Même résultat pour [420 thalers et dix moutons livrés](seuilfoire.jpg). Dans les deux essais, les calques 12 et 15 sont présents ensemble. Dans residence et livrer, verifier_but précède la création de la rencontre. Montrer le résultat de la quête, puis le bilan après le dernier choix. Vérifier aussi « Continuer à naviguer ».
- [ ] **P1 · Employer la même date pour le contrat, le journal, la clôture des achats et le paiement.** L’offre dit « avant le 21 », la bourse affiche le 21. La table ci-dessous montre deux prix au cours du même jour affiché. Choisir une limite explicite et vérifier juste avant, à la limite et juste après.

| Temps interne | Date affichée | Achat encore ouvert | Paiement pour dix bêtes avec fourrage |
|---|---|---|---|
| 19,99 | 20 novembre | oui | 80 |
| 20,00 | 21 novembre | oui | 80 |
| 20,01 et 20,99 | 21 novembre | non | 80 |
| 21,00 | 22 novembre | non | [80](date21.0.jpg) |
| 21,01 | 22 novembre | non | [40](date21.01.jpg) |

Chaque ligne utilise deux états préparés distincts, avant achat puis avec un troupeau déjà à bord. Le contrôle d’achat compare au jour 20, celui de livraison au jour 21 inclus.

## Sur le marché

- [ ] **P1 · Prévenir du coût de la douane avant l’achat.** Avec [20 thalers](juste.jpg), cliquer sur « Sans fourrage » vide la bourse et [seul le passage risqué](nuitseule.jpg) reste possible sans sceau. Deux essais locaux montrent le message [avec 20](revujuste.jpg) et [avec 30 thalers](revutrente.jpg). À 30, on peut payer les droits seulement si on renonce au fourrage. Garder les montants calculés. Si le sceau dispense des droits, ne pas annoncer un passage forcé.
- [ ] **P2 · Accorder les pertes et traiter le troupeau vide.** Sans fourrage, à 1,99 jour il reste dix bêtes, à 2 jours il en reste neuf et le joueur reçoit 54 thalers. [La phrase au singulier](perte2.0.jpg) devrait dire « Un mouton est mort en mer. » À 11 jours, [le commis compte zéro mouton qui descend la planche en bêlant](perte11.0.jpg). Préférer « Aucun mouton n’a survécu. Le commis ne vous paie rien. » Adapter aussi le bouton et l’épilogue.
- [x] Neuf places libres ou 19 thalers, seul « Revenir » est accessible. Avec 34 thalers, l’achat avec fourrage puis le paiement des droits donnent 10 puis 0 thaler. [Le sceau du pacha](pacha.jpg) conserve les 10 thalers.
- [x] Avec [59 thalers](sansrachat.jpg), le rachat est absent. Avec [60](rachat.jpg), cliquer sur « Racheter » puis [« Emmener Tolosa à Aden »](acte.jpg) laisse 0 thaler et le statut affranchi.

## Carte

- [ ] **P2 · Dégager le nom du golfe sous le bateau poursuivant.** La position de Claude évite les cartouches de Tadjourah et d’Obock. À la sortie du port, « Poursuite » touche encore « Golfe de Tadjourah ». Lecture estimée 6/10 avant, 8/10 après. Comparer le [virage avant](golfe11.jpg) et [après](finGolfe11.jpg), puis la [sortie avant](golfe20.jpg) et [après](finGolfe20.jpg). Au [début](finGolfe2.jpg), l’écart reste proche de 40 px.
- [ ] **P3 · Moucha reste fragile.** Le nom peint en clair est court et sous la trajectoire du sambouk. Garder le nom et l’île sur la même rive du chenal. Un prochain essai de lettrage devrait tester un filet sombre à 1280 × 720. Aucun changement de géographie proposé.

Dans carte.gd, conserver le centrage horizontal et l’étiquette existante. Sur la copie, le décalage vertical passe progressivement de 40 à 72 px selon la position du poursuivant, sans texture supplémentaire. Test à trois positions, pas sur tous les caps.

```gdscript
var p_nav: Vector2 = poursuite.pos
var zone := (1.0 - smoothstep(350.0, 400.0, p_nav.x)) * smoothstep(415.0, 445.0, p_nav.y) * (1.0 - smoothstep(460.0, 490.0, p_nav.y))
nom.position = p_nav + Vector2(-nom.size.x * 0.5, 40.0 + 32.0 * zone - nom.size.y * 0.5)
```

## Portée des essais

Copies de d334633 avec le lot #60 puis de 8aa2bd9. Les scripts de quête et de carte sont identiques entre ces deux révisions. Les cas isolent les états de départ, avec événements de souris sur les boutons et appels directs pour les dates et les arrivées. Les parcours croisés ne prouvent pas la fréquence de ces situations en saison normale. L’essai général sur 8aa2bd9 termine Aden–Zeila–Aden en quatre jours, avec 183 thalers. Le compteur des captures à cadence imposée ne mesure pas la fluidité. Pas de mesure du Latitude. Godot signale des ressources non libérées à la fermeture des essais.
