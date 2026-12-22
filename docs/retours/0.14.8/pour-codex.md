# Retours de Gwendal sur la 0.14.8, pour Codex

Photos F5 de Gwendal dans ce dossier (signalement-1 à 7). Confirmées par Gwendal : 1, 4, 5.
À faire APRÈS le lot Humain générique et la demande fluidité de #84, sauf le point 1 (déjà décidé).

1. **Ombres de Zeila : carte 2048 gardée** (Gwendal, 22/12 22 h 21). Le jeu la pose à l'ouverture
   de chaque port 3D (`port3d.gd`, `CARTE_OMBRE`). Ne pas la remonter à 4096. Filtre simple : non (rien gagné).
2. **Photo 1, arrivée à Aden sur le sambouk** : haut du bastingage rouge translucide ; ombres en courbes
   bizarres sur la passerelle ; le pont recouvre le bas de la passerelle (déjà signalé).
3. **Photo 4, échoppe de Saïd** : les gros sacs contre le mur sont blancs et plats, sans matière.
4. **Photo 5, rue à l'est d'Aden** : ombre brune opaque sur les pavés ; rayures sur le mur de gauche ;
   rochers qui traversent les marches ; vide sombre sous le muret. Gwendal : les bords de la zone 3D
   « étaient trop abrupts avant, ils sont en désordre à présent ». Voulu, pour tous les ports : des
   limites naturelles et composées (ruelle fermée par un mur, porte close, chargement, pente crédible).
   Écrit dans docs/MODELE-VUES-3D.md, point 7.
5. **Sons** : « on entend des dromadaires sur la plage de Zeila sans en voir aucun ». `zeila_ambiance.ogg`
   mélange les dromadaires à la plage, et son volume monte près de la plage. Voulu : une nappe sans
   animaux ni voix proches, et chaque bruit d'animal, de voix ou d'outil en son 3D sur sa source visible
   (les deux dromadaires du caravansérail), plus faible avec la distance. Même revue à Aden (foule, appels,
   goélands, vapeur). Côté jeu : l'ambiance du tableau peint se tait maintenant en 3D. MODELE point 8.
6. **Caméra V qui fait disparaître le capitaine** (Zeila, sans doute Aden aussi) : dans `suivre()`,
   `if recul < .29 + …: return` cache le capitaine et passe en vue subjective dès qu'un mur est derrière.
   Voulu : la caméra glisse ou se décale, le capitaine reste visible. MODELE point 9.
7. **Marche commune, cas de deux personnes** : Righas et Rimbaud doivent marcher ensemble jusqu'au
   sambouk, côte à côte, chacun à son allure, et monter à bord en même temps. Aujourd'hui seul Rimbaud
   marche (`faire_partir`). Même besoin pour Cowasjee (qui repart à pied) et Rimbaud/Righas à Zeila
   (plage → caravansérail). Côté jeu, en attendant : personne n'apparaît ni ne disparaît à la vue du
   joueur (proposition de grand principe 14), Righas s'assoit à bord après Rimbaud.
8. **Personnages à ajouter à l'Humain générique**, après Rimbaud et Abdi : l'officier de la Résidence
   (Aden, attend à la sortie du ponton quand Tolosa est à bord, repère `pnj_residence` posé par le jeu
   en (2.4, 0, 7.6)) et Tolosa (jeune Oromo, corde au poignet ; à bord caché, puis il débarque avec le
   joueur à Aden). Proposition d'ordre : Rimbaud, Abdi, Cowasjee, l'officier, Tolosa.
