# Ventes dans les quatre escales · revue de 4 h 30

Essais Godot 4.8 sur copie de 37f67a0. Les images « après » montrent les corrections locales proposées à Claude. Aucun changement de prix ni de règle commerciale.

## Le montant annoncé au survol

- [ ] **P1 · Faire annoncer le prix de la marchandise réellement vendue.** À Aden, [Saïd annonce 250 thalers](clicaden1600.jpg) pour 20 ballots de peaux. Le bouton affiche 150 et le joueur reçoit 150. À Berbera, [Jama annonce 70](clicberbera1600.jpg) pour 20 sacs de sel, puis en paie 50. Ces vues isolent le défaut de prix après déplacement des boutons.
- [ ] Dans `scripts/etal.gd`, fonction `_annoncer_lot`, utiliser `essai.prix_achat(port_id, _jour(), m.achete)` comme dans `_maj_totaux`. Sans le troisième argument, le calcul prend la marchandise principale du port, comme le café à Aden. Conserver le calcul sac par sac sur une copie du marché.
- [x] Sur la copie corrigée, 63 comparaisons concordent entre la phrase, le total du bouton, la recette et le crédit en bourse. Sur la base, 24 écarts, dont 9 à Aden, 9 à Berbera et 6 à Zeila. Pour les trois autres cas du sel à Zeila les prix coïncidaient ce jour-là.

[Contrôle reproductible](prix4.gd.txt) · sept couples port et marchandise acceptée, jours internes 1, 10 et 24, ventes de 1, 5 et 20 unités. Le script prépare la cale, remet à zéro la saturation avant chaque essai, force le recalcul des boutons et appelle la vente. Il vérifie également les formulations françaises du prototype. Si la phrase change, adapter le contrôle. Ne pas inclure ce script dans la distribution.

## La bourse et les boutons

- [ ] **P1 · Distinguer la valeur estimée du prix offert.** À Aden, le joueur a 320 thalers et 20 ballots. [La bourse annonce que le compte y est](avant.jpg) en supposant 20 × 9. Le prix baisse tous les cinq ballots. La vente rapporte 5 × (9 + 8 + 7 + 6), soit 150. [Il reste donc 30 thalers à gagner](apres.jpg). Dans `jeu.gd`, remplacer la promesse de victoire par [« Vérifiez le total chez le marchand »](testavant.jpg). Pour un manque positif avec cargaison, écrire « Manque estimé ».
- [ ] **P1 · Dégager la bulle du marchand.** [Avant](vente.jpg), la rangée recouvre le bas des cours et utilise « sac » pour les peaux. [Après](testvente.jpg), les ventes se trouvent sous la cargaison, en face des achats. Lecture estimée de 5 à 8/10. Les lots du joueur sont plus petits, à surveiller sur le Latitude.

Repères dans `etal.gd` à 1280 × 720. Garder les achats à gauche. Placer `lots_nous` en (780, 626), largeur de bouton 144 px, hauteur 54, espace 12. Libellés avec `Reglages.unite(m.achete, n)` pour 1 et 5 et « Tout vendre » pour la cale. Ajuster la zone cliquable `ZONE_NOUS` à (790, 430, 450, 180). Dans `_cargaison`, taille 56 et ordonnée `r.end.y - 30 - rang * taille * 0.6`. Aucun nouveau calque.

| Marchandise vendue | Bourse avant | Versement | Bourse après | Deux captures du prototype |
|---|---:|---:|---:|---|
| Aden · peaux | 320 | 150 | 470 | [1600](rectifaden1600.jpg) · [1280](rectifaden1280.jpg) |
| Zeila · sel | 320 | 70 | 390 | [1600](rectifzeila1600.jpg) · [1280](rectifzeila1280.jpg) |
| Tadjourah · dattes | 320 | 90 | 410 | [1600](rectiftadjourah1600.jpg) · [1280](rectiftadjourah1280.jpg) |
| Berbera · sel | 320 | 50 | 370 | [1600](rectifberbera1600.jpg) · [1280](rectifberbera1280.jpg) |

Les huit essais injectent le survol et le clic au centre de « Tout vendre » dans la fenêtre. Dans chaque cas, les 20 unités quittent la cale et le crédit correspond au montant annoncé.

## Victoire et dialogues

- [x] Ancien défaut corrigé dans 321e773. Sur 37f67a0, le nouveau barème reproduit la superposition de #61 dans les deux résolutions. Avec 410 + 90 pour la foire ([1600](seuilfoire.jpg), [1280](petitseuilfoire.jpg)) et 460 + 40 pour Tolosa ([1600](seuiltolosa.jpg), [1280](petitseuiltolosa.jpg)), le bilan et la rencontre occupent simultanément les calques 15 et 12. Ces essais isolent l’arrivée à Aden par des états préparés.

## Nouvelle vérification après arbitrage · 321e773

Les essais suivants remplacent les constats sur le déroulement de la victoire pour 37f67a0. Le calcul des prix et le placement des lots n’ont pas changé entre ces deux versions.

- [x] **Résidence, livraison et bilan dans le bon ordre.** Avec 400 thalers, Tolosa rapporte 40 et la foire 90. Le [bilan à 530](fin1600-400.jpg) apparaît après le dernier choix. Avec 460 au départ, même quand la [Résidence](res1280-460.jpg) atteint déjà 500, on peut [livrer les moutons](liv1280-460.jpg) puis voir le [bilan à 590](fin1280-460.jpg). Quatre essais par clics simulés, les deux soldes de départ à 1280 × 720 et 1600 × 900. Aucun dialogue restant à l’affichage du bilan.
- [x] **Une date limite commune.** Pour chaque instant, essai distinct d’achat puis de livraison. Aux jours internes 19,99, 20,00, 20,01 et [20,99](date20.99.jpg), commande ouverte et 90 thalers pour dix bêtes. À [21,00](date21.0.jpg) et 21,01, le 22 novembre, commande fermée et seulement 40 thalers si le troupeau est déjà embarqué.
- [x] Sans fourrage, dix bêtes à 1,99 jour, [neuf à deux jours](perte2.0.jpg), [aucune à onze jours](perte11.0.jpg). Recettes respectives de 90, 54 et 0. Le singulier et le bouton « Nettoyer la cale » sont en place.
- [x] [Poursuite dans le golfe](golfe11.jpg). Décalage progressif repris, contrôlé en trois positions. Le petit nom de Moucha reste à revoir ultérieurement comme décidé.
- [x] À [20 thalers](achat1600-20.jpg), le risque de la douane est annoncé. Le [sceau du pacha](achat1600-25.jpg) est annoncé puis [proposé à la douane](douane1600-25.jpg) avec 25 thalers au départ, dont 24 dépensés à la foire.
- [ ] **À compléter entre 30 et 33 thalers sans sceau.** À [30 thalers](achat1600-30.jpg), la taxe est indiquée. L’option à 24 en laisse 6, donc [seul le passage de nuit reste possible](douane1600-30.jpg). L’option à 20 permet encore de payer les 10 de douane. Essayer [cet avertissement](varachat1600-30.jpg) si l’achat avec fourrage est proposé et si lui seul empêche de payer les droits. Texte testé « Avec le fourrage, il faudra passer de nuit, à vos risques. » Aucun changement des règles.

### Calage complémentaire

Dans une [cale mixte à Aden](mixaden1280.jpg), le marchand n’achète qu’une sorte à la fois. Ne réserver « Tout vendre » qu’à une cale contenant un seul produit. Sinon, nommer la marchandise du lot, par exemple « Tout le café ». Mettre les libellés à jour au changement de marchandise ou de composition de la cale, sans recréer les boutons.

## Reproduire et interpréter les essais

Sur une copie locale du jeu, placer le fichier de contrôle à la racine sous le nom `prix4.gd`, puis lancer `godot --path . -s res://prix4.gd`. La ligne `MATRICE 63 0` indique que les 63 cas concordent. Les 35 captures sont des vues du jeu, regroupées dans un dossier marqué `.gdignore`.

Sur 321e773, le trajet automatique Aden–Zeila–Aden prend quatre jours de jeu et se termine avec 183 thalers. Les contrôles des quêtes partent de situations préparées et isolent chaque choix. Godot 4.8 en mode Compatibilité, rendu logiciel et cadence imposée. Le son est désactivé pour ces essais. Les compteurs sur les images ne mesurent donc pas les performances du Latitude. Godot signale des ressources encore ouvertes à la fermeture du banc d’essai. Les 60 images/s restent à vérifier sur le Latitude avant toute fusion.

Nouvel essai sur a38d607 avec le dossier de revue présent. Même trajet et même bourse. Dans l’échoppe, trois clics donnent trois sacs de dattes et 91 thalers, puis « Le plein » donne vingt sacs et 40 thalers. Les 24 écarts au survol persistent sur cette version.
