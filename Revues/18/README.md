# Essai 18 · Changements de vitesse au clavier

[Profil à 14,633 s](Profil.png). La même commande échantillonnée à 30, 60 et 120 Hz donnait des poses différentes. Le contrôleur appliquait la vitesse finale pendant tout l’intervalle. Il calcule maintenant la distance parcourue pendant l’accélération et le temps restant pour le pivot après le dernier contact. La longueur de pas de 46 cm, la plage de vitesse et le clip sont conservés.

| Écart maximal entre 30 et 120 Hz | Avant | Après |
|---|---:|---:|
| Position de la tête sur le trajet droit | 5,202 mm | 0,000 mm |
| Hauteur de la tête sur le trajet droit | 1,164 mm | 0,000 mm |
| Position des six os contrôlés avec virages | 68,826 mm | 0,000 mm |

Ces écarts comparent deux simulations au même instant. Ils ne mesurent ni le glissement du pied ni les oscillations normales de la tête. Le trajet avec virages dure 17 s, avec deux quarts de tour opposés, un demi-tour, cinq changements d’allure et un arrêt. Mesure à 30 instants par seconde sur bassin, tête, mains et pieds. Les vues de profil à l’instant du plus grand écart antérieur sont identiques au pixel près entre 30 et 120 Hz après correction, sur les deux gabarits en Compatibilité et Forward+ logiciels.

- Trajet droit avec allures18.gd, [avant](avant.txt) et [après](apres.txt).
- Trajet avec virages avec virages18.gd, [avant](virages-avant.txt) et [après](virages-apres.txt). Fournir un répertoire DEST existant et ajouter -- --vues pour les captures. planche18.py prend les deux dossiers puis la destination PNG.
- [Événements clavier injectés](pilotage13.txt) avec pilotage13.gd. Les scénarios à fréquence variable pilotent directement la direction et la vitesse demandée.

Godot 4.8. Le maillage et les matières restent inchangés. Les entrées tombent à des instants communs aux trois fréquences. Le délai réel d’un clavier physique et les performances sur Latitude restent à mesurer.
