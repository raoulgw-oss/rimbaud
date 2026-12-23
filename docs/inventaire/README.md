# Inventaire de tout ce qu'il faut modéliser

Demandé par Gwendal le 21 décembre 2026. Ces listes sont tirées du jeu tel qu'il est : des textes, des quêtes et des décors existants. **Claude les tient à jour à chaque changement** (nouveau texte, nouvelle quête, nouveau port). L'agent artistique s'en sert pour savoir quoi modéliser.

Ordre de travail voulu par Gwendal :

1. [Personnages](personnages.md)
2. [Animaux](animaux.md)
3. [Bateaux](bateaux.md)
4. [Bâtiments](batiments.md)
5. [Végétation](vegetation.md)
6. [Paysages : rochers et mer](paysages.md)
7. [Objets et marchandises](objets.md)
8. [Intérieurs](interieurs.md)
9. [Ciel et lumière](ciel-lumiere.md)
10. [Effets](effets.md)
11. [Sons et voix](sons.md)

## Les repères

Chaque élément a un **repère court et fixe** pour qu'on puisse le citer dans un commentaire (« PER-04 : turban trop raide »). Un repère ne change jamais : un nouvel élément prend le numéro suivant, un élément retiré garde son repère avec la mention « retiré ».

| Préfixe | Liste |
|---|---|
| **PER** | Personnages |
| **ANI** | Animaux |
| **NAV** | Bateaux (navires) |
| **BAT** | Bâtiments |
| **VEG** | Végétation |
| **PAY** | Paysages |
| **OBJ** | Objets et marchandises |
| **INT** | Intérieurs |
| **CIE** | Ciel et lumière |
| **EFF** | Effets |
| **SON** | Sons et voix |

Les priorités sont les mêmes partout :
- **P1** : déjà visible dans le port d'Aden en 3D.
- **P2** : décrit dans une scène des autres ports ou sur la carte.
- **P3** : seulement cité dans un texte.

Règle 15 : tout ce qu'un texte décrit dans un lieu doit s'y voir.

## Le tableau de validation

Copie lisible sur GitHub : [tableau/README.md](tableau/README.md).

Gwendal valide chaque élément dans un tableau en ligne (validé, à revoir, en attente, avec un commentaire) : https://claude.ai/artifact/AkChRHzRs8Jt6NrP1L5e4d (identifiant 4eea7041-f1be-4a60-a226-dbf6b45eaed6). Ses choix sont gardés dans la collection « avis » du tableau, un document par repère.

À chaque changement de ces listes : `python3 outils/tableau_inventaire.py`, puis remettre en ligne le dossier `build/tableau/` sur le même tableau (ses choix restent attachés aux repères).
