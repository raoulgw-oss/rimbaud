# Sources Blender de Rimbaud

Branche autonome sources-blender. Ne jamais fusionner avec le jeu. Une sauvegarde par étape importante, inférieure à 20 Mo si possible et strictement sous 100 Mo par fichier. Conserver les originaux de travail.

## Humain commun V3 · étude 08

Ouvrir HumainV3h/source/Humain-V3.blend dans Blender 4.3.2. Corps est le patron complet masqué. Humain.001 est la peau exposée. Utiliser la clé Fort sur les modules pour changer la corpulence. Moustache et Cheveux sont indépendants. La moustache est visible pour inspection dans Blender, optionnelle dans Godot.

Pour reconstruire dans une copie, depuis HumainV3h avec le sous-dossier source présent, lancer `blender -b ../Humain53/Adulte.blend --python-exit-code 1 -P patron.py`. Cette commande régénère le fichier Blender et le GLB. Les scripts Godot fournis décrivent le rendu de référence.

Contrôle après restauration depuis la racine de cette branche avec `sha256sum -c SHA256SUMS`.

## Modèles et décors

Atelier25 contient Bardey V13. Atelier16 contient Saïd assis et au quai. Nuit22 contient Arthur, Righas, les trieuses et des accessoires. Atelier10 à 14 et Exterieurs regroupent les sources des intérieurs, du port, des passants, du sambouk et du dromadaire. Ces jalons de modélisation peuvent précéder les ajustements du moteur. Pour Zeila, utiliser `xz -dk Zeila22/Zeila-Base.blend.xz` avant ouverture.

## Étude 09 · deux identités et deux corpulences

Le nouveau jalon est dans HumainV3i. Voir son README pour les curseurs indépendants, la reconstruction et le protocole de mesure. Le fichier Blender précède le rendu Godot. Le jeu reste séparé.

## Étude 10 · version de travail

Utiliser HumainV3j avec bpy 5.3.1 et Godot 4.8 Compatibilité. Le schéma inclut la couleur de peau. Les études 08 et 09 restent les jalons historiques sous Blender 4.3.2.

## Étude 11 · marche commune
HumainV3k contient la correction des appuis dans Godot et des portraits expérimentaux. Le visage de l’étude 10 est écarté.

[Reprise du jeu par Claude, Humain étude 15 et Cowasjee V2](Relais/README.md)
