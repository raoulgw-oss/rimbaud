# Vérification de la bibliothèque Objet

Comparaison Godot 4.8 sur copie isolée du jeu intégré. Le témoin utilise les scripts graphiques de 25bb775, identiques à ceux de 7cee959. Les 39 appels directs à la création de maillages, de séries ou de scènes dans les scripts graphiques des ports et de la bibliothèque passent par [Objet](../../../art/bibliotheque/objets/README.md). Ce comptage ne porte ni sur les écrans 2D ni sur la génération interne de géométries spécialisées comme les sternes.

Le test de partage compte 15 pièces distinctes sur la malle, avec 6 maillages et 7 matériaux au lieu de 15 de chaque. Les sept bouffées de vapeur partagent une sphère et gardent leurs propres matériaux. Les six lots du pont se remplissent indépendamment. Les rames et la coque ont chacune leur reflet. Le contrôle vérifie également les identités séparées d’Abdi et de l’agent.

## Comparaisons avant et après

Compatibilité, llvmpipe 1280 × 720, cadence de simulation fixe à 30. Dans les deux copies de contrôle uniquement, les deux appels à Time.get_ticks_msec() dans assis.gd et atelier.gd ont été remplacés par 4125 pour comparer les mêmes poses. Sans synchroniser cette horloge, les gestes de Bardey et Saïd varient. Le jeu garde ses animations normales. Les huit empreintes des images brutes coïncident et les huit paires de JPEG sont identiques octet pour octet.

| Port et repère | Empreinte avant et après | Primitives | Appels |
|---|---:|---:|---:|
| Zeila · Abdi | 2656542930 | 145 356 | 18 |
| Zeila · Tolosa | 3802470702 | 157 425 | 32 |
| Zeila · agent de Bardey | 3555314093 | 253 153 | 39 |
| Zeila · arrivée | 911790172 | 313 419 | 32 |
| Aden · marché | 1223797482 | 465 576 | 74 |
| Aden · Bardey | 839756844 | 532 255 | 130 |
| Aden · Saïd | 2979342701 | 292 387 | 64 |
| Aden · arrivée | 1260991883 | 214 594 | 122 |

Exports Linux ordinaires, horloges rétablies. Les deux paquets montés ensemble dans un projet vide chargent les neuf scripts communs, 317 MeshInstance3D à Aden et 58 à Zeila. Aden passe de 84 330 608 à 84 334 816 octets et Zeila de 18 815 788 à 18 815 532 octets par rapport au dernier export de contrôle. Variation combinée de +3 952 octets. Aucune conclusion sur la fréquence d’affichage ou la mémoire vidéo.

## Reproduction

Copier les fichiers .gd.txt en .gd dans un dossier externe au projet. Depuis la copie du jeu importée, lancer les deux premiers contrôles. Le dernier se lance depuis un projet Godot vide.

```sh
godot --headless --audio-driver Dummy -s "$t/controle.gd"
godot --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 30 --audio-driver Dummy -s "$t/cadrages.gd" -- "$t" essai
godot --headless --audio-driver Dummy --path "$vide" -s "$t/ouvrir.gd" -- "$t/3D.pck" "$t/Zeila.pck"
```

Le contrôle d’export couvre le chargement des paquets Linux, pas un exécutable Windows. Le lot conserve les silhouettes existantes de Zeila. Leur refonte artistique et leur passage au squelette V2 constituent un travail distinct.

## Contrôle de la séparation entre modèle et apparition

Témoin 8267586, même protocole Godot 4.8 Compatibilité à temps synchronisé. Les huit empreintes brutes, les huit JPEG, les primitives et les appels de dessin coïncident. Les tests de scène vérifient 13 modèles humains distincts à Zeila, une seconde apparition indépendante d’Abdi, la séparation de la chèvre, les ombres, 17 pièces fixes pour 7 matières au lieu de 17 et les capacités et matières des six lots du pont.

| Paquet Linux | Avant en octets | Après en octets |
|---|---:|---:|
| Décors 3D | 84 334 816 | 84 335 008 |
| Zeila | 18 815 532 | 18 816 380 |
| Total | 103 150 348 | 103 151 388 |

Les deux paquets rechargés dans un projet vide donnent 317 maillages à Aden et 58 à Zeila. Le gain concerne le nombre de matières instanciées. La cadence fixe sert à comparer les images. La fluidité en marche reste à mesurer sur la machine cible.
