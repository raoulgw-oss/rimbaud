# Index des personnages (la seule liste qui fait foi)

Créé le 22 déc. 2026, à la demande de Gwendal (« refait l'index tout de suite »). Chaque ligne a été vérifiée dans les scènes (`art/`) et dans le code du jeu (`scripts/`), branche `claude/project-thread-j4r4w6` à 3be7ecd (contient `codex/aden-moteur` jusqu'à d24d07e).

**Deux règles :**
1. **Une clé par personne**, la même partout : nom du fichier du modèle, nom du nœud dans la scène, repère `pnj_<clé>`, code du jeu, portrait `art/portraits/<clé>.png`.
2. **Qui touche un personnage met sa ligne à jour dans le même envoi** (agent artistique pour le modèle et l'état, fil du jeu pour le rôle, le port et les repères ; Codex seulement pour l'humain générique).

Les codes PER sont ceux de l'ancien inventaire (`docs/inventaire/personnages.md`, qui renvoie ici). Ils ne changent jamais.

**États :** *aucun* (ni modèle ni portrait) · *portrait* (image 2D seulement) · *figé* (modèle 3D sans squelette, ne marche pas) · *animé* (modèle 3D propre, qui bouge) · *Humain commun* (base humaine partagée V2 de Codex).

## Personnages nommés

| PER | Clé | Nom affiché dans le jeu | Vit à | Modèle 3D aujourd'hui (fichier, port de la scène) | Repère actuel → voulu | État | Rôle |
|---|---|---|---|---|---|---|---|
| PER-01 | `capitaine` | Le capitaine (vous) | à bord | [capitaine.gd](../art/bibliotheque/personnages/capitaine.gd), le même à Aden et à Zeila (`Personnage.capitaine`) | — | Humain commun V2, trois allures réglées sur la vitesse du jeu (`marcher`), souffle au repos | Le héros, qu'on dirige à pied |
| PER-31 | `cowasjee` | Cowasjee Dinshaw | Aden | `art/bibliotheque/personnages/cowasjee/cowasjee.tscn` (Codex a87e4e9), posé par le jeu (`rue_aden.gd`) | `pnj_cowasjee` (posé par le jeu, sortie du ponton) | Humain V3, attente, regarder (tête ±46°), parler (bouche et tête), marche avec canne (aller_vers et faire_partir sur sol plat, en ligne droite), sans geste de présentation · portrait `cowasjee.png` | Loue le sambouk, le revend après 3 paroles tenues. À la sortie du ponton. Codex part de l'image fournie à Gwendal (#78) |
| PER-10 | `commis_parsi` | Le commis parsi (muet : Cowasjee parle) | Aden | Aden : `decors.res` (pièces 32 et 42 du décor) | `pnj_commis_parsi` (posé par le jeu, un pas derrière Cowasjee) | figé · portrait `commis_parsi.png` | Commis de Cowasjee : commande les moutons, attend leur arrivée. Doit se tenir un pas derrière Cowasjee |
| PER-03 | — | « Le propriétaire du sambouk » | — | — | — | **à fusionner avec PER-31** | Ancienne fiche : c'est Cowasjee depuis le palier 1 |
| PER-07 | `rimbaud` | Rimbaud | Aden, puis Zeila | Aden : `arthur_aden.glb` + `humain_v2.glb` (`Personnage.rimbaud`) · Zeila : même modèle, nœud **`Expedition`** | `pnj_rimbaud` ; aux balances : clé **`rimbaud_entrepot`** | Humain commun (V2) | Commis de Bardey : caravane vers Harar |
| PER-08 | `righas` | Righas | Aden, puis Zeila | `art/ports/aden/righas.scn`, posé à Aden et à Zeila | `pnj_righas` | figé, avec son propre script de pose (`righas.gd`) | Compagnon de Rimbaud |
| PER-04 | `said` | Saïd | Aden | `said_assis.glb` (échoppe) + `said_quai.glb` (quai, clé **`said_quai`**) | `porte_said`, `pnj_said_quai` | animé (assis / debout) · portrait `said.png` absent | Marchand de dattes ; rachète le café de Harar |
| PER-06 | `agent_bardey` | L'agent de la maison Bardey | Aden | `bardey_assis.glb` (assis au bureau) | `porte_bardey` | animé (assis) · portrait `agent_bardey.png` | Donne la mission Bardey, reçoit lettre et café. **À Zeila la même clé désigne PER-14** |
| PER-14 | `commis_banian` | Le commis de Bardey | Zeila | Zeila : `agent.res`, nœud **`Agent`**, debout devant le divan ([atelier](atelier/personnages/README.md)) | **`pnj_agent_bardey`** → `pnj_commis_banian` | Debout, respire, suit le joueur des yeux (`vivant.gd`), ne marche pas · visage et tenue du portrait `banian.png` | Reçoit les ballots |
| PER-13 | `abdi` | Abdi | Zeila | Zeila : `abdi.res` ([atelier](atelier/personnages/README.md)) | `pnj_abdi`, `comptoir_abdi` | Debout, respire, suit le joueur des yeux, ne marche pas · visage et tenue du portrait `abdi.png` | Marchand de café de Zeila |
| PER-15 | `abban` | L'abban | Zeila | Zeila : `abban.res` ([atelier](atelier/personnages/README.md)) | `pnj_abban` | Debout, respire, suit le joueur des yeux, ne marche pas · lance, bouclier et visage du portrait `abban.png` | Chef de caravane, refuse de partir sans dattes |
| PER-16 | `abou_bakr` | Abou Bakr pacha | Zeila | Zeila : `gouverneur.res`, nœud **`Gouverneur`** | **`pnj_pacha`** → `pnj_abou_bakr` | figé · portrait `abou_bakr.png` | Gouverneur de Zeila |
| PER-17 | `aine`, `cadet`, `garde` | Les fils du pacha, un garde | Zeila | Zeila : `aine.res`, `cadet.res`, `garde.res` | — | figés | Figurants près du pacha |
| PER-21 | `houmed` | Houmed, marchand de sel | **Tadjourah** | **posé à Zeila** : `houmed.res` (présent à Zeila dans le jeu) | `pnj_houmed` (Zeila) | figé · portrait `houmed.png` | Vend le sel ; conseille la nuit en rade. **Décidé (Gwendal, 22/12 23 h 55) : vit seulement à Tadjourah** (Abdi est le marchand de Zeila). Retiré de Zeila quand Tadjourah sera en 3D, pas avant |
| PER-22 | `tolosa` | Tolosa | Tadjourah (fuit son maître) | **posé à Zeila** : `tolosa.res`, toujours caché | `pnj_tolosa` (Zeila) ; voulu : Tadjourah, puis Aden | Aden : `art/bibliotheque/personnages/quai_residence/tolosa.tscn`, debout, tend la main, `regarder(point)`, `parler(oui)`, ne marche pas · portrait `tolosa.png` | Esclave en fuite, caché sous les sacs, affranchi à Aden |
| PER-11 | `officier_residence` | L'officier de la Résidence | Aden | `art/bibliotheque/personnages/officier_residence/officier_residence.tscn` (agent artistique, monté sur l'humain générique V3 de Codex) | `pnj_officier_residence` (posé par le jeu, 4,2 ; 0 ; 7,4) | Humain V3 : respire, change d'appui, `regarder(point)`, `parler(oui)`, version allégée de loin ; ne marche pas encore · portrait `officier_residence.png` | Fin de la mission Tolosa. Tenue et visage accordés au portrait : coutil écru, pattes rouges et or, favoris roux, casque de liège |
| PER-12 | `interprete_somali` | L'interprète somali | Aden | `art/bibliotheque/personnages/quai_residence/interprete.tscn` | `interprete` (posé par le jeu, à la droite de l’officier, 3,42 ; 0 ; 7,05) | Debout, respire, `regarder(point)`, `parler(oui)`, ne marche pas · sans portrait | Traduit pour Tolosa devant l'officier de la Résidence |
| PER-23 | `maitre_tolosa` | Le maître de Tolosa | Tadjourah | — | — | portrait (`marchand_tadjourah.png`) | Réclame Tolosa |
| PER-26 | `jama` | Jama | Berbera | — | — | portrait `jama.png` | Marchand de la foire |
| PER-27 | `berger` | Le berger de l'Ogaden | Berbera | modèle prêt dans l'atelier (`galerie.py berger`), à poser quand Berbera sera en 3D | — | portrait `berger.png`, tiré de ce modèle | Vend les moutons de la garnison |
| PER-28 | `douanier` | L'officier égyptien | Berbera | — | — | portrait `douanier.png` | Douane du khédive |
| PER-32 | `nusserwanjee` | Nusserwanjee | Aden | — | — | **aucun** (portrait annoncé, absent) | Changeur parsi (palier 1, pas encore en jeu) |
| PER-33 | `sultan_tadjourah` | Le sultan de Tadjourah | Tadjourah | — | `pnj_sultan` (#79) | aucun | À venir |
| PER-36 | `chef_foire` | Le chef de la foire | Berbera | — | `pnj_chef_foire` (#80) | aucun | À venir |

## Tailles (seule table qui fait foi)

Mesures dans le jeu, debout, coiffe comprise (`scripts/test/mesure_tailles.gd`, 23 déc.). « Tête » : base du crâne, le repère le plus sûr pour comparer deux personnes.

| Personnage | Sommet | Tête | Réglage côté jeu |
|---|---|---|---|
| `cowasjee` (Aden) | 1,91 m | 1,64 m | × 1,08 (`rue_aden.gd`) : ne plus y toucher (Gwendal, 23 déc.) |
| `commis_parsi` (Aden) | 1,89 m | sans squelette | aucun |
| `capitaine` (Aden) | 1,83 m | 1,63 m | × 1,07 (`port3d.gd`, `TAILLE_CAPITAINE`) ; 1,71 m sans réglage |
| `capitaine` (Zeila, ancien modèle) | 1,83 m | sans squelette | × 1,03 (`port3d.gd`) ; 1,78 m sans réglage |
| `rimbaud` (Aden, aux balances) | 1,81 m | 1,47 m, penché | aucun |
| `rimbaud` (Zeila) | 1,80 m | — | aucun |
| `abdi` (Zeila) | 1,84 m | — | aucun |
| `houmed` (Zeila) | 1,73 m | — | aucun |

Quand un nouveau modèle arrive, on le mesure avant de l'intégrer, on règle sa taille ici, et on retire l'ancien réglage du jeu.

## Groupes et figurants

| PER | Clé | Qui | Modèle aujourd'hui | État |
|---|---|---|---|---|
| PER-02 | `equipage` | L'équipage du sambouk | — | aucun |
| PER-05 | `porteurs_said` | Porteurs de Saïd | — | aucun |
| PER-09 | `trieuses` | Trieuses de café | Aden : `trieuses.glb` | figé |
| — | `flaneur0-2` | Passants d'Aden | Aden : `flaneur0.res` à `flaneur2.res` | figés, marchent en glissant |
| — | `indigo`, `jarreiere`, `enfant`, `chamelier` | Habitants de Zeila | Zeila : `.res` du même nom | figés |
| PER-18, 19, 20, 24, 25, 29, 30, 34, 35, 37, 38, 39 | — | Chameliers, rameurs, cadi, poursuivants, nakhodas, gardes, caravaniers, marchands indiens, soldats, pêcheurs | — | aucun (fiches dans l'ancien inventaire) |

Bêtes : `dromadaire` (Aden `dromadaire.glb`, `art/bibliotheque/animaux/dromadaire`, réemployé à Zeila), `chevre` (Zeila).

## Incohérences relevées (à régler au raccordement, rien n'est renommé pour l'instant)

1. Cowasjee et le commis ont désormais chacun leur modèle et leur repère (0.14.10).
2. **PER-03 et PER-31 sont la même personne.**
3. **`agent_bardey` désigne deux personnes** : l'agent d'Aden (PER-06) et le commis banian de Zeila (PER-14).
4. **Personnages de Tadjourah posés à Zeila** : Houmed (présent et parlant à Zeila) et Tolosa (toujours caché).
5. **Noms de nœuds différents de la clé à Zeila** (`zeila.gd` VISIBLES) : rimbaud → `Expedition`, pacha → `Gouverneur`, agent_bardey → `Agent`.
6. **Deux modèles du capitaine** (Aden et Zeila).
7. **Portraits appelés par le jeu mais absents** (le jeu prend un portrait de secours) : `berger`, `nusserwanjee`.
8. **Rimbaud porte deux clés** à Aden (`rimbaud`, `rimbaud_entrepot`), et Saïd aussi (`said` à l'échoppe, `said_quai`).

## Renommages à faire

- Scène d'Aden : nouveau `cowasjee` + repère `pnj_cowasjee` ; le commis garde `pnj_commis_parsi`, un pas derrière. Jeu : `rue_aden.gd` nomme chacun correctement.
- Scène de Zeila : nœuds `Expedition` → `Rimbaud`, `Gouverneur` → `AbouBakr`, `Agent` → `CommisBanian` ; repères `pnj_pacha` → `pnj_abou_bakr`, `pnj_agent_bardey` → `pnj_commis_banian`. Jeu : `rue_zeila.gd`, `quete_bardey.gd`, plan M.
- Houmed et Tolosa : à sortir de Zeila quand Tadjourah sera en 3D (#79). Houmed vit seulement à Tadjourah (Gwendal, 22/12 23 h 55) ; retirer alors aussi sa présence et sa réplique dans `rue_zeila.gd`.
- Fusionner PER-03 dans PER-31 dans l'ancien inventaire.
