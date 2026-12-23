# Grands principes du jeu

Validés par Gwendal le 22/12/2026 à 21 h 28 (Paris).

Ce document est la **référence permanente** pour les fils de Claude et pour Codex. **Chaque principe s'applique partout, et jamais au coup par coup.** À chaque livraison, on relit la liste et on met les états à jour.

États : ✅ appliqué partout · 🔶 appliqué en partie · ⏳ décidé, à faire.

## Le jeu

1. ✅ **On est capitaine de boutre vers 1880. On croise Rimbaud sans le jouer.**
2. 🔶 **Le lieu est l'interface.** On commerce et on parle sur place, à pied. Les interactions s'ouvrent à 1,5 m de la personne.
   - *Fait :* Aden et Zeila en 3D.
   - *Fait (0.14.9) :* plus rien ne parle à l'arrivée ; la Résidence se trouve à la sortie du ponton d'Aden (marquée sur le plan M) en attendant l'officier en 3D.
   - *Manque :* Tadjourah et Berbera sont encore des tableaux peints (#79, #80). L'officier de la Résidence et Tolosa n'ont pas encore de corps.
3. 🔶 **Ce que dit le texte se voit dans la scène** (règle 11).
   - *Manque :* Cowasjee parle encore avec le portrait du commis parsi (#78). Les ports peints ne suivent pas cette règle. Il faut un contrôle à chaque texte nouveau.
4. 🔶 **Les mêmes commandes partout.**
   - *Fait :* carnet C partout ; plan M et vue V par défaut dans les ports 3D ; F9 et F10 pour mesurer la fluidité.
   - *Manque :* plan M et vue V dans les ports peints ; F10 sur la carte.

## L'image

5. 🔶 **Le moins possible d'« AI slop »** (règle 13).
   - *Manque :* à Zeila, cours trop propres et portes qui se ressemblent. Il faut un contrôle image par image à chaque livraison.
6. 🔶 **BD réaliste, qualité maximale de près, jamais sacrifiée.** Baisser la résolution est exclu (Gwendal, 22/12).
   - *Manque :* le capitaine (#77) n'est pas encore au niveau.
7. 🔶 **Un visage propre à chacun.** Pas de clones, et une silhouette reconnaissable, même de dos.
   - *Manque :* les habitants de Zeila sont à refaire, ainsi que les passants.
8. ✅ **Ressources gratuites et libres uniquement.** Aucun achat. Licences dans `credits/`.

## La construction

9. ⏳ **Chaque famille est un objet commun, monté en pièces** (règle 14) : Humain, bâtiment, navire, échoppe, marchandise, dromadaire, etc.
   - *Fait :* Rimbaud, Righas, Bardey et Saïd sur la base V2 ; bibliothèque `art/bibliotheque/`.
   - *En cours :* l'objet Humain générique (Codex), puis Rimbaud aux balances, puis Abdi.
   - Le jeu donne des **ordres simples** aux personnages : montrer, faire partir, aller vers, regarder, parler, présenter, faire un geste. Ils sont branchés côté jeu et attendent les gestes de l'humain générique.
10. ⏳ **Un seul modèle pour toutes les vues 3D, écrit à un seul endroit du code.** Voir [MODELE-VUES-3D.md](MODELE-VUES-3D.md). À appliquer à Aden et Zeila, puis à Tadjourah et Berbera.
11. 🔶 **La fluidité d'abord, mesurée sur le Latitude de Gwendal** avec F10. Le budget est de 12 images/s ou plus en plein détail.
   - *Aujourd'hui :* Aden 10, Zeila 7 (#84).

## La méthode

12. ✅ **Partage du travail** (Gwendal, 23/12/2026) : Codex fait seulement l'humain générique (corps commun, marches, gestes, versions allégées) ; l'agent artistique de Claude fait tout le reste de l'image, personnages nommés compris ; le fil du jeu de Claude fait le jeu, l'intégration, les essais et la publication.
13. ✅ **Rien n'est publié sans l'accord de Gwendal, et Gwendal seul valide le rendu.**

## Proposés (22/12, retours de la 0.14.8), en attente de Gwendal

14. ⏳ **Personne n'apparaît ni ne disparaît sous les yeux du joueur.** Qui part ou change de place marche ; tant qu'il ne sait pas marcher, il attend que le joueur ne le voie plus.
   - *Fait :* `port3d.gd` retient tout départ, toute arrivée et tout déplacement tant que la personne est à moins de 45 m et dans le champ ; Righas ne s'assoit pas à bord avant Rimbaud.
   - *Manque :* la marche commune (humain générique, Codex, #85), Righas et Cowasjee qui partent à pied.
15. ⏳ **Ce qu'on entend se voit, là où on l'entend.** Pas de dromadaires sur la plage s'ils sont au caravansérail.
   - *Fait :* l'ambiance du tableau peint se tait dans les vues 3D.
   - *Manque :* sons 3D placés sur leurs sources à Aden et Zeila (agent artistique).
16. ⏳ **Une mission ne dépend jamais d'un seul bouton.** S'éloigner d'un bandeau ne fait rien perdre : ce qui compte se décide quand on parle.
   - *Fait :* caravane de Zeila, Résidence.
