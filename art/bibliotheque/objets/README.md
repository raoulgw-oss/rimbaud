# Objets 3D du jeu

Chaque famille définit ce qui est commun et ce que l’escale doit choisir. Conserver le nom des nœuds attendus par le jeu, les dimensions en mètres et les ancrages locaux. La bibliothèque ne précharge aucun port. Les fichiers sources restent dans leur dossier actuel pour préserver les chemins de chargement.

| Famille | Élément réutilisé | Caractéristiques locales |
|---|---|---|
| Architecture | Ensemble de pièces, portée et matière | Maillages et dimensions propres, peinture, rampes, persiennes, emplacement des accès |
| Étals | Paire de niveaux de détail et même volume de visibilité | Contenu des trois étals d’Aden, tissus et disposition des jarres. L’étal de Zeila garde son maillage |
| Navires | Assemblage par rôle et association des reflets | Pont animé du sambouk, voile, flamme, gréement, coque et rames de la barque de Zeila |
| Marchandises et animaux embarqués | Instanciation par lots | Ballots, dattes, café, sel, peaux et moutons avec capacités et rangement propres |
| Accessoires | Formes et pigments identiques partagés dans un assemblage | Dimensions des planches, teinte du bois, position des ferrures, état de la malle |
| Personnages et dromadaires | Construction depuis une scène ou un maillage, pose et ancrage | Visage, silhouette, matériaux, squelette et gestes gérés par leurs modules spécialisés |
| Paysage, eau et effets | Construction des surfaces, séries et géométries partagées | Relief et lumière du lieu, couleur de l’eau, mouvement de la barque, opacité de chaque bouffée de vapeur |

## Règles d’emploi

1. Choisir le maître en fonction de la construction et de l’usage de l’objet. Changer la silhouette, l’assemblage ou les proportions si le lieu l’impose. Une variation de couleur seule ne suffit pas à caractériser une famille.
2. Partager en lecture les ressources immuables. Pour animer une matière, appeler `Objet.matiere` par occurrence. Ne jamais modifier les sommets du maître partagé ou une teinte mise en cache. Les séries possèdent chacune leur propre MultiMesh et leurs quantités.
3. Utiliser `Objet.ensemble` pour les assemblages homogènes, `Etal.installer` pour les deux distances d’un étal, `Navire.greer` pour les pièces du navire et `Navire.reflet` pour la barque. `Objet.bloc` utilise une banque par assemblage, à créer avec `Objet.new()`.
4. Tester simultanément deux occurrences. Déplacer, masquer ou animer l’une et contrôler l’autre. Vérifier ensuite le gros plan, la distance de jeu, les transitions, les appuis et les ombres. Confirmer le chargement depuis les paquets exportés.
5. Les modèles déjà fusionnés, comme les maisons de Zeila et certaines parties des décors d’Aden, restent des ensembles. Pour modifier indépendamment un élément interne, séparer cette pièce dans sa source et vérifier les appels de dessin avant de l’adopter.

[Essais et périmètre](../../../docs/avis/objets/README.md)

## Modèles fixes et identité locale

Utiliser `Objet.placer` pour réunir modèle, matière, portée et pose en une apparition indépendante. Les 17 pièces fixes de Zeila gardent leurs noms et géométries. Les sept valeurs de `Finition` correspondent au shader du décor. Toute nouvelle variation de paramètre impose de distinguer la finition ou de créer une matière locale. La mer, les reflets et les acteurs animés restent hors de ce cache. Voir la [règle commune](../README.md).
