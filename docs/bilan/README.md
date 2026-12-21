# Fin de saison et foire de Berbera

Revue #33 du 21 décembre 2026. Captures de Godot 4.8 en mode Compatibilité sur des copies de ca70a86 puis de 5c80b9a après intégration de #59 par Claude. Le [prototype de mise en page](fin.gd.txt) est fourni à Claude pour sa branche. Aucun fichier actif du jeu ne change pour le bilan. [Seule la nouvelle ambiance de Tadjourah](../../art/sons/TADJOURAH.md) se branche directement.

## La foire aux moutons

[Avant](choixavant0.jpg) · [Après](choixapres0.jpg) · [Passage à la douane](choixapres1.jpg)

Le joueur achète toujours dix bêtes. La question porte sur le fourrage, donc les deux premiers boutons commencent par « Avec fourrage » et « Sans fourrage ». Garder les prix calculés entre parenthèses et « Revenir plus tard ». Les dix moutons sont déjà indiqués dans le récit. Premier essai à 20 px. [La version intégrée par Claude](claude.jpg) emploie 18 px et « Revenir ». Avec 582 px de largeur totale et une marge droite de 245 px, elle dégage encore mieux le décor. Je recommande de la conserver.

| Mesure en pixels logiques | Avant | Après |
|---|---:|---:|
| Rangée complète, espaces compris | 967 | 710 |
| Marge après le dernier bouton jusqu’au bord droit de l’écran | 33,5 | 162 |
| Hauteur des boutons | 56 | 56 |
| Lecture estimée sur 10 | 7 | 8 |

Essai avec événements de souris injectés dans la fenêtre Godot, au centre des boutons, depuis un état de quête préparé à Berbera. Dans les trois versions, un clic sur le premier bouton charge dix bêtes avec fourrage et ramène la bourse de 100 à 76 thalers. Le clic suivant paie les 10 thalers de douane et laisse 66 thalers. Aucune action ajoutée.

## Le bilan de la saison

[Avant la charte](baselong.jpg) · [Solde mis en valeur par Claude](actuel.jpg) · [Trois récits en 1600 × 900](finallong.jpg) · [En 1280 × 720](minilong.jpg) · [Victoire courte](finalgagne.jpg) · [Défaite courte](finalperdu.jpg) · [Défaite avec les trois récits](finalechec.jpg)

Le bateau résume le résultat. La voile est pleine quand on devient propriétaire et ferlée quand on rend le sambouk. La deuxième ligne met en valeur le solde et les jours d’avance ou la somme manquante. Le premier récit est associé au comptoir Bardey, le deuxième au commis de la foire, le troisième à Tolosa. Chaque ligne disparaît si son texte est vide. Lecture estimée à 8/10, beauté à 8/10. Le récit de Harar reste le plus dense.

### Repères pour Claude

- Parchemin actuel de 900 px de large au lieu de 760, marges horizontales 40, verticales 28. Centrer une fois la mise en page terminée. Assombrissement du fond à 80 %. Les versions courtes occupent 258 px de haut, les deux longues testées 535 px, soit 92,5 px libres en haut et en bas.
- Dans l’en-tête, prendre les 320 × 240 px supérieurs de `art/navires/sambouk.png` ou `sambouk_mouille.png` dans un AtlasTexture, affichés en 176 × 132. Laisser 24 px avant les textes. Titre 34, icône de 40 px et montant de 32 px conservés, résultat 22 en #175453 ou #853C26, meilleur voyage 18 si disponible. Respecter les accords du singulier et les valeurs du jeu.
- Placer un portrait de 60 × 75 px à gauche de chaque récit. Réutiliser dans `art/portraits/` les fichiers `agent_bardey.png`, `commis_parsi.png`, `tolosa.png`. Texte de 18 px en 740 px de large, écart de 16 px au portrait et 14 px entre les lignes de récit. Garder les boutons existants sous les récits.
- Au maximum quatre petites images fixes, soit 36 732 pixels de rectangles avant mise à l’échelle. Le cadre agrandi coûte aussi du remplissage. Aucun calque animé ou effet de plein écran supplémentaire.

## Limites des essais

États de fin imposés sur copie locale, avec 527 ou 417 thalers. Les exemples comparent des compositions et ne prouvent pas qu’une partie réelle atteigne toutes ces combinaisons. Les mesures de mise en page sont en base 1280 × 720. Le prototype correspond à scripts/fin.gd sur la copie de 5c80b9a. Comparer les fichiers pour conserver les changements de gameplay ultérieurs. La mise en page utilise une taille fixe en unités logiques afin d’éviter l’avertissement Godot sur les ancres opposées. Le compteur à cadence imposée sur les captures 1600 × 900 ne mesure pas les performances. Les vues 1280 × 720 ont donné de 11 à 12 i/s au moment des captures sur llvmpipe. Le seuil de 60 i/s sur le Latitude reste à vérifier.

Essai général terminé en quatre jours de jeu, 183 thalers au retour à Aden. Sur la copie avec la nouvelle ambiance, le parcours scripté de Tolosa passe par la nuit, l’interception au jour 7,1 et la libération à Aden au jour 11,4. Godot signale des ressources ouvertes à la sortie des scripts de test. Les JPEG sont exclus de l’import.

### Mesure comparative, sans cadence imposée

Deux copies de d334633, même moteur Linux, même poste virtuel llvmpipe, quatre passages successifs dans l’ordre témoin, essai, essai, témoin. Le témoin reprend Zeila à Tadjourah et le bilan de Claude. L’essai joue la nouvelle ambiance et affiche le bilan illustré. Chaque mesure porte sur 60 intervalles entre images après au moins 18 images de stabilisation. Fenêtre et PNG capturés en 1600 × 900. Godot indique 2000 × 1125 via la taille de texture du viewport. Les données sont donc à comparer uniquement entre ces deux copies.

| Vue | Témoin en i/s | Essai en i/s | 95e centile témoin en ms | 95e centile essai en ms |
|---|---|---|---|---|
| Rade de Tadjourah | 13,2 et 13,5 | 11,9 et 13,8 | 100 et 90 | 100 et 90 |
| Bilan à trois récits | 10,3 et 12,3 | 10,6 et 11,0 | 121 et 91 | 150 et 103 |

Le bilan illustré a connu des images plus lentes au premier passage. Les deux séries sont courtes et se recouvrent. On ne peut ni attribuer l’écart aux portraits ni garantir un coût nul. Aucun résultat sur le Latitude. Conserver le bilan de Claude si la variante illustrée fait tomber la cadence sous 60 i/s.

Les formulations de la foire et du Fugitif ont changé dans d334633 après les captures des choix. Le bilan de saison dans ce commit reste identique à celui de 5c80b9a.
