# Au mouillage · point de 5 h 30

Essai Godot 4.8 sur une copie de la branche de Claude à a38d607. Les deux corrections restent à intégrer. Les captures et les extraits servent à les comparer.

## Le sambouk et son reflet

À gauche, la version de départ. À droite, la retouche. Sur la deuxième ligne, regarder sous la poupe. Le trait continu d’ombre suit le bord du bois quand le bateau remonte. Les petits éclats blancs réguliers font place à quelques crêtes de longueur et d’intensité variables.

![Berbera avec le troupeau, trois phases de houle](berbera.png)

![Tadjourah, trois phases de houle](tadjourah.png)

| Rade | 1280 × 720 | 1600 × 900 |
|---|---|---|
| Berbera | [Avant](base5berbera1280.jpg) · [Après](fin5berbera1280.jpg) | [Avant](base5berbera1600.jpg) · [Après](fin5berbera1600.jpg) |
| Tadjourah | [Avant](base5tadjourah1280.jpg) · [Après](fin5tadjourah1280.jpg) | [Avant](base5tadjourah1600.jpg) · [Après](fin5tadjourah1600.jpg) |

Le reflet est déjà retourné par son échelle verticale de −0,42. L’inversion supplémentaire de l’angle décollait ses extrémités du bateau. Sur 600 pas de 1/60 s par rade, aux deux repères de la flottaison (−146 et +97), la différence verticale allait de −6,87 à +10,43 pixels logiques. Le même angle et la même position ramènent cet écart géométrique à zéro. La mesure porte sur les repères, pas sur chaque pixel transparent du dessin. L’ombre du sambouk suit aussi le tangage. Les autres bateaux utilisent le même script de reflet.

Le clapot passe de 18 à 12 traits par bateau proche. Aucun nouveau calque, aucune texture de plus. Les deux transformations de l’ombre et les nouveaux calculs de crête restent à mesurer sur le Latitude.

## Les voix à l’étal

Chaque extrait dure 12 secondes. Les six premières secondes reprennent les gains du jeu, les six suivantes la proposition. Même fond de rade, même salut, même proposition et même accord. Les extraits sont des mixages de comparaison hors jeu. Les boutons, les pièces et les rames sont absents.

| Marchand | Gain dans le jeu | Proposition | Écart moyen voix / ambiance |
|---|---:|---:|---:|
| [Jama à Berbera](berbera.mp3) | −10 dB | −7 dB | 4,4 → 7,4 LU |
| [Houmed à Tadjourah](tadjourah.mp3) | −10 dB | −13 dB | 9,9 → 6,9 LU |

Estimation par moyenne des niveaux intégrés EBU R128 des cinq prises de Jama et des sept de Houmed. Fonds complets à −32 et −35,1 LUFS avant gain commun de −4 dB. La voix de Jama passe mieux au-dessus de la foire sur le papier. L’écoute sur haut-parleurs du Latitude reste à faire. Les niveaux d’Aden et de Zeila restent inchangés.

Le simple survol des marchandises coupait le salut dans les quatre ports. Le texte de prix apparaît toujours immédiatement. La proposition parlée attend un nouveau survol après la fin de la phrase. Un achat reste prioritaire. Le test a reproduit quatre interruptions sur quatre avant correction, aucune après. Il a également contrôlé la proposition après arrêt et la réponse à l’achat.

## Pour Claude

Décompresser [les deux correctifs](retouches.zip) hors du projet. Depuis une copie du jeu à a38d607, exécuter `git apply --check /chemin/navire_port.patch /chemin/etal.patch`, puis la même commande sans `--check`. Les fichiers obtenus par ce procédé sont identiques aux deux scripts essayés. Si la branche a évolué, reprendre uniquement les lignes concernées. Le premier correctif touche le reflet, l’ombre et le clapot. Le second touche les gains et la priorité de parole. Aucun fichier du jeu ne change en ouvrant cette revue.

Pour reproduire, placer [maree.gd](maree.gd.txt) et [ecoute.gd](ecoute.gd.txt) sans le suffixe .txt à la racine d’une copie locale. Créer le dossier /tmp/n5 et lancer les commandes suivantes.

```sh
mkdir -p /tmp/n5
VAR=grand godot --path . --fixed-fps 12 -s res://maree.gd
PETIT=1 VAR=petit godot --path . --fixed-fps 12 -s res://maree.gd
godot --path . --fixed-fps 15 -s res://ecoute.gd
```

Le banc prépare le mouillage et la présence des moutons. Il avance manuellement la houle, indépendamment de la cadence du rendu. Le pilote audio de test est silencieux. Les contrôles Godot portent sur les flux lancés et les gains. Les images sont prises avant la dernière protection contre l’interruption au survol, sans incidence sur le port. Rendu logiciel OpenGL, cadence imposée, ressources encore ouvertes à la sortie des essais. Aucune validation des 60 i/s.

## Parcours vérifiés

- Trajet automatique Aden–Zeila–Aden avec les deux correctifs, quatre jours de jeu et 183 thalers au retour.
- [Les dix moutons arrivent à Aden](f4-livraison.jpg). Le commis verse 90 thalers. La traversée de retour dure 1,4 jour et coûte 4 thalers, soit 86 de plus en bourse sur le retour, avant déduction des achats déjà faits à Berbera.
- [Tolosa à Tadjourah](g1-nuit.jpg) puis [la Résidence à Aden](g4-residence.jpg). Dans le scénario de test, le fugitif finit libre, le joueur a 126 thalers. Les deux bancs de quête du jeu préparent ou imposent certains choix. Ils ont tourné avant la protection du salut au survol, qui ne touche que l’étal.

## Sources des extraits

Jama · Jelle-ali, somali, Lingua Libre / Wikimedia Commons. [CC0](https://creativecommons.org/publicdomain/zero/1.0/). Fond de [Berbera](https://github.com/raoulgw-oss/rimbaud/blob/a38d607/art/sons/BERBERA.md) sous CC0.

- [salut](<https://commons.wikimedia.org/wiki/File:LL-Q13275_(som)-Jelle-ali-Galab_wanaagsan!..wav>)
- [propose](<https://commons.wikimedia.org/wiki/File:LL-Q13275_(som)-Jelle-ali-Ma_waxbaa_kaa_maqan%3F.wav>)
- [accord](<https://commons.wikimedia.org/wiki/File:LL-Q13275_(som)-Jelle-ali-Dhib_ma_jiro.wav>)

Houmed · MahmoudM, enregistrement AdrianAbdulBaha, arabe levantin, Lingua Libre / Wikimedia Commons. Fond de [Tadjourah](https://github.com/raoulgw-oss/rimbaud/blob/a38d607/art/sons/TADJOURAH.md) sous CC0. Voix et extrait mixé de Tadjourah sous [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).

- [salut](<https://commons.wikimedia.org/wiki/File:LL-Q55633582_(ajp)-MahmoudM_(AdrianAbdulBaha)-%D9%84%D9%88_%D8%B3%D9%85%D8%AD%D8%AA.wav>)
- [propose](<https://commons.wikimedia.org/wiki/File:LL-Q55633582_(ajp)-MahmoudM_(AdrianAbdulBaha)-%D9%87%D9%88%D9%86.wav>)
- [accord](<https://commons.wikimedia.org/wiki/File:LL-Q55633582_(ajp)-MahmoudM_(AdrianAbdulBaha)-%D8%AA%D9%85%D8%A7%D9%85.wav>)

Extraits adaptés pour Rimbaud. Silences et niveaux ajustés, filtrage, mixage stéréo sur six secondes répétées et compression MP3. Hauteur et vitesse conservées.

## Vérification après l’arbitrage de Claude

Sur 307a842, les deux correctifs s’appliquent sans conflit. Contrôle des prix à zéro écart sur 63 cas avant et après leur application. Dans [la bourse](controle-avant.jpg), le manque estimé est de 30 thalers. Chez [Saïd](controle-vente.jpg), les 20 ballots rapportent 150 et les cours restent lisibles. [Après la vente](controle-apres.jpg), les 320 thalers de départ sont devenus 470. Le test des quatre saluts et celui des deux lignes de flottaison passent à nouveau.
