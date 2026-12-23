# Tadjourah à l’aube

[Le mouillage](port.jpg) · [L’échoppe](echoppe.jpg) · [Écouter les trois marchands](voix.mp3)

Captures en jeu avec Godot 4.8, rendu Compatibilité, sur copie du code de Claude au commit ce167ef. La côte reste basse sous le Goda. Le soleil vient de la droite. Les passants traversent le sable devant les maisons blanchies et les petites mosquées. Aucun quai. Les illustrations sont des créations assistées par IA, composées en plans fixes pour limiter le travail du GPU.

## Intégration de la troisième escale · P1 · #36

- [Calage du port](../../art/tadjourah/calage.json) en 1280 × 720, cinq PNG en (0, 0). Ciel fixe, montagnes 0,06, eau fixe, ville 0,16, plage 0,30. Sambouk en (420, 579).
- Carte vérifiée sur le fond avec ses noms. Tadjourah est lisible à taille réelle mais son nom reste plus petit que celui de Zeila. Repère (236, 462), mouillage (244, 480), sortie (268, 494). Les deux derniers points sont en eau libre selon Geo.est_sur_terre.
- [Calage du comptoir](../../art/etals/tadjourah/calage.json). Même point de départ pour les sacs et leur zone de clic, qui déborde de 30 px à droite. [Houmed](../../art/portraits/houmed.png) en 240 × 300 et [sel](../../art/icones/sel.png) en 64 × 64.
- Les coordonnées reprennent celles du jeu. Cette révision utilise encore ses propres constantes. Les fiches décrivent le placement pour la reprise par Claude.
- Contrôle visuel sur rendu logiciel. Le test du triangle a acheté 20 sacs de sel à Tadjourah et les a vendus à Zeila. Le test aller-retour Aden–Zeila a aussi abouti. Godot signale des ressources encore allouées à la fermeture. Le pas de temps imposé pour les tests ne mesure pas les performances. Fluidité sur Latitude inconnue. Vérifier 60 i/s avant fusion. Les ombres mobiles et la marche au premier plan évoquées pour la rue d’Aden relèvent du chantier du quai.

## Voix · P1 · #35

Les trois voix sont des enregistrements humains issus de Lingua Libre. L’extrait présente Saïd, Abdi puis Houmed. Chaque groupe enchaîne accueil, proposition, accord, refus et départ. Les pauses de la compilation servent à l’écoute. Dans le jeu, les actions du joueur déclenchent les sons.

| Marchand | Locuteur | Formules de la première prise |
|---|---|---|
| Saïd | AdrianAbdulBaha | أهلا وسهلا · يلّا · طبعا · لحظة · مع السلامة |
| Abdi | Jelle-ali | Soo dhowow · Kaaley · Wa hagaag · Ha ku degdegin · Nabad gelyo |
| Houmed | MahmoudM | لو سمحت · هون · تمام · للأسف · شكرًا |

20 fichiers Ogg mono à 24 kHz, dont cinq variantes. Les voix gardent leur hauteur et leur débit d’origine. Les accents arabes sont levantins. Houmed interpelle le client en arabe. Au refus, Saïd dit « un instant » et Abdi « ne te précipite pas ». La bulle explique la transaction.

[Sources et licences par fichier](../../art/sons/voix/CREDITS.txt). Distribuer ces crédits avec le jeu, y compris dans les mises à jour. Les clips en arabe et le montage sont sous CC BY-SA 4.0, les clips en somali sous CC0. Une seule réplique à la fois est recommandée, notamment si le joueur passe rapidement de l’accueil à l’achat.

## Les horizons

![Comparaison angulaire](reliefs.png)

Points de vue d’étude choisis en mer, distincts des repères dessinés de la carte. Azimuts comptés depuis le nord géographique.

| Escale | Latitude N | Longitude E | Direction centrale | Hauteur apparente maximale |
|---|---:|---:|---:|---:|
| Aden | 12,805° | 44,979° | 157° | 6,0° |
| Tadjourah | 11,775° | 42,885° | 36° | 4,6° |
| Zeila | 11,363° | 43,510° | 252° | 0,3° |

[Terrain Tiles, collection Skadi](https://registry.opendata.aws/terrain-tiles/), modèle d’altitude moderne. Observation à 4 m, balayage de 120° par pas de 0,1°. Pour chaque direction, angle maximal entre 2 et 46 km par pas de 30 m, avec courbure terrestre et sans réfraction. Les angles négatifs sont ramenés à zéro. Le premier plan est exclu. À Zeila, quelques mètres de bruit ou de bâti comptent déjà dans ce signal très faible.

La silhouette change quand on déplace le bateau. Ce graphique compare des ordres de grandeur. Les tableaux ne reprennent pas chaque crête et la côte de 1880 reste à documenter. Priorité à Aden pour retrouver une silhouette volcanique plus précise, moins haute et moins régulière. À Zeila, conserver un horizon dégagé. À Tadjourah, garder une séparation entre les toits et le massif lointain.
