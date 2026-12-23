# Images du tableau de validation (dossier de l'agent artistique)

L'agent artistique met ici les images de référence de chaque élément, nommées par leur repère :
`PER-04.png`, `PER-04-face.jpg`, `BAT-02-nuit.png`… (PNG ou JPG, 1100 px de large au plus suffisent).

- Elles passent en premier dans la vignette de l'élément, avant les anciennes images.
- Claude refait le tableau (`python3 outils/tableau_inventaire.py`) et le remet en ligne à chaque envoi.
- Les validations restent à Gwendal seul : l'agent artistique change les images, jamais les choix ni les commentaires.
