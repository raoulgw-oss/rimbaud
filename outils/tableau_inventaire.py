#!/usr/bin/env python3
"""Fabrique les données du tableau de validation des éléments à modéliser.

Lit docs/inventaire/*.md (chaque ligne qui commence par un repère **XXX-nn**),
écrit build/tableau/elements.json, les vignettes (img/) et les sons (son/).
La page elle-même est outils/tableau_inventaire.html, copiée en index.html.

À relancer à chaque changement de l'inventaire, puis republier le tableau :
    python3 outils/tableau_inventaire.py
"""
import glob, hashlib, json, os, re, shutil, subprocess
from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INV = os.path.join(RACINE, "docs", "inventaire")
SORTIE = os.path.join(RACINE, "build", "tableau")
DEPOT = os.path.join(INV, "tableau")  # copie dans le dépôt (lisible sur GitHub)
NOMS_CHOIX = {"valide": "✅ Validé", "revoir": "🔶 À revoir", "attente": "En attente"}
ULTRA = "/mnt/project-files/ultra-aden/"

FAMILLES = {
    "personnages": ("PER", "Personnages"), "animaux": ("ANI", "Animaux"),
    "bateaux": ("NAV", "Bateaux"), "batiments": ("BAT", "Bâtiments"),
    "vegetation": ("VEG", "Végétation"), "paysages": ("PAY", "Paysages"),
    "objets": ("OBJ", "Objets et marchandises"), "interieurs": ("INT", "Intérieurs"),
    "ciel-lumiere": ("CIE", "Ciel et lumière"), "effets": ("EFF", "Effets"),
    "sons": ("SON", "Sons et voix"),
}
PORTS = ["Aden", "Zeila", "Tadjourah", "Berbera", "En mer"]

# Images choisies à la main : art/…, vues ULTRA du port d'Aden (ultra:)
# ou rendus de Codex sur ses branches (codex:<branche>:<chemin>).
U = "ultra:"
CX = "codex:aden-3d-demo:docs/"
IMAGES = {
    "PER-04": ["art/portraits/said.png", U + "echoppe-said-gestes.jpg"],
    "PER-06": ["art/portraits/agent_bardey.png", U + "07-comptoir_bardey.jpg"],
    "PER-07": ["art/rimbaud/portrait.png", "art/rimbaud/marche.png"],
    "PER-08": ["art/rimbaud/righas.png", "art/rimbaud/righas_pont.png"],
    "PER-10": ["art/portraits/commis_parsi.png"],
    "PER-11": ["art/portraits/officier_residence.png"],
    "PER-13": ["art/portraits/abdi.png"], "PER-14": ["art/portraits/banian.png"],
    "PER-15": ["art/portraits/abban.png"], "PER-16": ["art/portraits/abou_bakr.png"],
    "PER-18": ["art/rimbaud/pont.png", "art/rimbaud/righas_pont.png"],
    "PER-19": ["art/zeila/caravane.png"], "PER-20": ["art/zeila/barque_rames.png"],
    "PER-21": ["art/portraits/houmed.png"], "PER-22": ["art/portraits/tolosa.png"],
    "PER-26": ["art/portraits/jama.png"], "PER-28": ["art/portraits/douanier.png"],
    "PER-02": [U + "02-vue_boutre.jpg"], "PER-01": [U + "01-arrivee_bateau.jpg"],
    "ANI-01": ["art/navires/moutons_pont.png"],
    "ANI-02": [U + "08-vue_marche.jpg", "art/zeila/caravane.png"],
    "NAV-01": [U + "02-vue_boutre.jpg", "art/navires/sambouk.png"],
    "NAV-02": ["art/zeila/barque.png", "art/navires/barque_nuit.png"],
    "NAV-04": ["art/navires/baghlah.png"], "NAV-05": ["art/navires/beden.png"],
    "NAV-06": ["art/ui/carte/vapeur.png"], "NAV-07": [U + "10-vue_rade.jpg"],
    "BAT-01": [U + "04-porte_said.jpg", U + "06-porte_bardey.jpg"],
    "BAT-02": [U + "05-comptoir_said.jpg", U + "1505-02-comptoir_said.jpg"],
    "BAT-03": [U + "07-comptoir_bardey.jpg", "art/aden/agence_bardey.png"],
    "BAT-04": [U + "03-pied_passerelle.jpg", U + "09-vue_bout_du_quai.jpg"],
    "BAT-05": [U + "08-vue_marche.jpg"],
    "BAT-14": ["art/etals/zeila/fond.png"], "BAT-16": ["art/tadjourah/ville.png"],
    "BAT-19": ["art/etals/tadjourah/fond.png"], "BAT-23": ["art/etals/berbera/fond.png"],
    "BAT-11": ["art/zeila/ville.png"], "BAT-21": ["art/berbera/ville.png"],
    "INT-01": [U + "05-comptoir_said.jpg"], "INT-03": [U + "07-comptoir_bardey.jpg"],
    "INT-02": [U + "07-comptoir_bardey.jpg"],
    "INT-06": ["art/etals/zeila/fond.png"], "INT-07": ["art/etals/tadjourah/fond.png"],
    "INT-09": ["art/etals/berbera/fond.png"], "INT-10": [U + "02-vue_boutre.jpg"],
    "OBJ-01": [U + "05-comptoir_said.jpg"], "OBJ-07": ["art/icones/thaler.png"],
    "OBJ-11": ["art/rimbaud/righas.png"],
    "PAY-01": [U + "00-arrivee-panorama.jpg"], "PAY-02": [U + "10-vue_rade.jpg"],
    "PAY-03": [U + "09-vue_bout_du_quai.jpg"], "PAY-04": ["art/ports/aden/ciel.png"],
    "PAY-05": ["art/zeila/ville.png", "art/zeila/eau.png"],
    "PAY-06": ["art/tadjourah/montagnes.png"], "PAY-07": ["art/berbera/plage.png"],
    "PAY-08": ["art/navires/barque_nuit.png"], "PAY-09": ["art/carte/fond_large.png"],
    "PAY-10": ["art/carte/fond_large.png"],
    "CIE-01": [U + "00-arrivee-panorama.jpg"], "CIE-02": [U + "05-comptoir_said.jpg"],
    "CIE-03": ["art/zeila/ciel.png"], "CIE-04": ["art/tadjourah/ciel.png"],
    "CIE-05": ["art/berbera/ciel.png"], "CIE-07": ["art/carte/fond_large.png"],
    "EFF-01": [U + "10-vue_rade.jpg"], "EFF-08": [U + "08-vue_marche.jpg"],
}
# Compléments (21 déc., 15 h 35 : Gwendal signale des images manquantes).
EN_PLUS = {
    "PER-01": ["art/personnages/capitaine_face.png", "art/personnages/capitaine_profil.png",
               "art/personnages/capitaine_dos.png", CX + "aden15/gilet.jpg"],
    "PER-02": ["art/personnages/marcheur.png", "art/personnages/quai_marcheur.png"],
    "PER-04": [CX + "aden044/said.png", CX + "aden15/gestes.jpg", "art/ports/aden/marchand.png",
               "art/etals/aden/marchand_salut.png"],
    "PER-05": ["art/personnages/porteur.png", "art/personnages/quai_porteur.png"],
    "PER-06": [CX + "aden044/bardey.png", "art/ports/aden/agent_bardey.png"],
    "PER-07": [CX + "aden15/bardeyapres100.jpg"],
    "PER-09": [CX + "aden15/bardeyapres100.jpg", "art/personnages/femme.png",
               "art/personnages/quai_femme.png"],
    "PER-13": ["art/etals/zeila/marchand_salut.png"], "PER-21": ["art/etals/tadjourah/marchand_salut.png",
               "art/portraits/marchand_tadjourah.png"],
    "PER-26": ["art/etals/berbera/marchand_salut.png"], "PER-25": ["art/carte/poursuivant.png"],
    "ANI-01": ["art/icones/mouton.png"],
    "NAV-01": ["art/navires/sambouk_mouille.png", "art/carte/sambouk_droite.png"],
    "NAV-03": ["art/carte/poursuivant_droite.png"], "NAV-04": ["art/ui/carte/baghlah_droite.png"],
    "BAT-03": [CX + "aden15/bardeyapres100.jpg"], "BAT-04": ["art/aden/quai/fond.png"],
    "BAT-05": ["art/aden/quai/facades.png"], "BAT-12": ["art/zeila/ville.png"],
    "BAT-15": ["art/zeila/caravane.png"],
    "INT-02": [CX + "aden15/bardeyapres100.jpg"], "INT-03": [CX + "aden044/bardey.png"],
    "INT-01": [CX + "aden044/said.png"],
    "OBJ-01": ["art/icones/dattes.png", "art/etals/aden/marchandise.png"],
    "OBJ-02": ["art/icones/cafe.png", U + "07-comptoir_bardey.jpg", "art/etals/zeila/marchandise.png"],
    "OBJ-03": ["art/icones/sel.png", "art/etals/tadjourah/marchandise.png"],
    "OBJ-04": ["art/icones/peaux.png", "art/etals/berbera/marchandise.png"],
    "OBJ-05": ["art/icones/ballot.png"], "OBJ-06": ["art/icones/fourrage.png"],
    "OBJ-08": [CX + "aden044/said.png", U + "07-comptoir_bardey.jpg"],
    "OBJ-09": [CX + "aden044/bardey.png"], "OBJ-10": [CX + "aden15/bardeyapres100.jpg"],
    "OBJ-17": ["art/navires/barque_nuit.png"], "OBJ-21": [U + "05-comptoir_said.jpg"],
    "OBJ-22": [U + "05-comptoir_said.jpg"], "OBJ-23": [CX + "aden15/bardeyapres100.jpg"],
    "OBJ-24": [U + "05-comptoir_said.jpg"], "OBJ-25": [U + "03-pied_passerelle.jpg"],
    "OBJ-26": [CX + "aden15/bardeyapres100.jpg"], "OBJ-27": [U + "05-comptoir_said.jpg"],
    "OBJ-28": ["art/zeila/caravane.png"],
    "PAY-01": ["art/relief/aden_basalte.png"], "PAY-02": ["art/eau.png"],
    "PAY-09": ["art/carte/fond_region.png"], "PAY-12": ["art/carte/fond_large.png"],
    "CIE-06": ["art/navires/barque_nuit.png"],
    "EFF-02": ["art/eau.png"], "EFF-04": ["art/carte/sambouk_faseye.png"],
    "EFF-08": ["art/relief/ombre_sambouk.png"], "EFF-09": ["art/relief/aden_brume.png", "art/relief/zeila_brume.png"],
    "ANI-03": [U + "10-vue_rade.jpg"], "BAT-06": [U + "00-arrivee-panorama.jpg", U + "08-vue_marche.jpg"],
    "EFF-03": ["/mnt/project-files/captures-0-11/carte-golfe.jpg"], "EFF-05": [U + "10-vue_rade.jpg"],
    "EFF-07": [U + "02-vue_boutre.jpg"], "EFF-10": ["art/navires/barque_nuit.png"],
    "EFF-11": ["/mnt/project-files/captures-0-11/carte-region.jpg"],
    "VEG-04": ["art/icones/fourrage.png"], "VEG-05": ["art/icones/dattes.png", "art/icones/cafe.png"],
}
for _k, _v in EN_PLUS.items():
    IMAGES[_k] = IMAGES.get(_k, []) + [x for x in _v if x not in IMAGES.get(_k, [])]


def nettoie(t):
    t = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", t)
    return t.replace("**", "").replace("`", "").strip()


def port_de(texte, section):
    trouve = [p for p in PORTS[:4] if p.lower() in texte.lower()]
    if re.search(r"\b(carte|en mer|mer ouverte|navigation)\b", texte, re.I):
        trouve.append("En mer")
    if not trouve and section:
        trouve = [p for p in PORTS[:4] if p.lower() in section.lower()]
        if re.search(r"mer|carte", section, re.I):
            trouve.append("En mer")
    return trouve or ["Partout"]


def etat_de(existe, ident, section, prio):
    e = existe.lower()
    if ident.startswith("PER"):
        if "Aden" in section and prio == "P1":
            return "3D"
        return "2D" if ident in IMAGES else "Rien"
    if "3d" in e:
        return "3D"
    if "2d" in e or "art/" in e or ".ogg" in e or "voix" in e:
        return "2D" if not ident.startswith("SON") else "Son"
    if ident.startswith("SON") and "ambiance" in e:
        return "Son"
    return "Rien"


def image(src, nom):
    os.makedirs(os.path.join(SORTIE, "img"), exist_ok=True)
    if src.startswith(U):
        chemin = os.path.join(ULTRA, src[len(U):])
    elif src.startswith("codex:"):
        _, branche, fichier = src.split(":", 2)
        chemin = os.path.join("/tmp", "tableau_" + nom + os.path.splitext(fichier)[1])
        r = subprocess.run(["git", "-C", RACINE, "show", "origin/codex/" + branche + ":" + fichier],
                           capture_output=True)
        if r.returncode:
            return None
        open(chemin, "wb").write(r.stdout)
    else:
        chemin = os.path.join(RACINE, src)
    if not os.path.exists(chemin):
        return None
    im = Image.open(chemin)
    if im.mode in ("RGBA", "LA", "P"):
        im = im.convert("RGBA")
        # Bandes d'animation : on garde la première image.
        if im.width >= 3 * im.height and ("personnages/" in src or "carte/" in src):
            im = im.crop((0, 0, im.height, im.height))
        # Calques peints sur fond transparent : on recadre sur ce qui est dessiné.
        boite = im.getchannel("A").point(lambda a: 255 if a > 8 else 0).getbbox()
        if boite:
            im = im.crop(boite)
        if max(im.size) < 360:
            k = 360 / max(im.size)
            im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
        fond = Image.new("RGBA", im.size, (38, 33, 52, 255))
        fond.alpha_composite(im)
        im = fond
    im = im.convert("RGB")
    im.thumbnail((1100, 800))
    sortie = os.path.join(SORTIE, "img", nom + ".jpg")
    im.save(sortie, quality=82)
    # Empreinte dans l'adresse : le navigateur ne garde pas une ancienne image du même nom.
    return "img/" + nom + ".jpg?v=" + hashlib.md5(open(sortie, "rb").read()).hexdigest()[:8]


def son(ogg, nom):
    os.makedirs(os.path.join(SORTIE, "son"), exist_ok=True)
    sortie = os.path.join(SORTIE, "son", nom + ".mp3")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", ogg, "-t", "25",
                    "-ac", "1", "-b:a", "64k", sortie], check=True)
    return "son/" + nom + ".mp3"


def main():
    avis_depot = {}
    chemin_avis = os.path.join(DEPOT, "avis.json")
    if os.path.exists(chemin_avis):
        avis_depot = json.load(open(chemin_avis, encoding="utf-8"))
    if os.path.isdir(SORTIE):
        shutil.rmtree(SORTIE)
    os.makedirs(SORTIE)
    elements = []
    for fichier, (prefixe, famille) in FAMILLES.items():
        section, entetes = "", []
        for ligne in open(os.path.join(INV, fichier + ".md"), encoding="utf-8"):
            ligne = ligne.rstrip("\n")
            if ligne.startswith("## "):
                section = nettoie(ligne[3:])
                continue
            if ligne.startswith("| Repère"):
                entetes = [nettoie(c) for c in ligne.strip("|").split("|")]
                continue
            m = re.match(r"^\| \*\*([A-Z]{3}-\d+)\*\*", ligne)
            if not m:
                continue
            cellules = [c.strip() for c in ligne.strip().strip("|").split("|")]
            ident = m.group(1)
            champs = dict(zip(entetes, cellules))
            nom = nettoie(cellules[1])
            prio = nettoie(champs.get("P", "")) or ("P1" if ident in ("PER-01", "PER-02") else "P3")
            existe = champs.get("Ce qui existe aujourd'hui") or champs.get("Fichier aujourd'hui") \
                or champs.get("Fichiers aujourd'hui") or ""
            ou = " ".join(champs.get(k, "") for k in ("Où", "Où on le voit", "Port", "Quand", "Personnage"))
            details = [[k, nettoie(v)] for k, v in champs.items()
                       if k not in ("Repère", "P", entetes[1]) and nettoie(v) not in ("", "—")]
            el = {"id": ident, "nom": nom, "famille": famille, "prio": prio,
                  "ports": port_de(ou + " " + section, section),
                  "etat": etat_de(existe, ident, section, prio),
                  "section": section, "details": details, "images": [], "sons": []}
            # Images déposées par Codex : docs/inventaire/images/<repère>*.png|jpg (passent en premier).
            de_codex = sorted(os.path.relpath(f, RACINE) for f in glob.glob(os.path.join(INV, "images", ident + "*"))
                              if f.lower().endswith((".png", ".jpg", ".jpeg", ".webp")))
            # Règle de Gwendal (21 déc., 16 h) : d'abord l'image source vue de face, jamais le rendu en jeu.
            def rang(src):
                if src.startswith("docs/inventaire/images/"):
                    return 0
                if src.startswith(("art/portraits/", "art/rimbaud/portrait", "art/rimbaud/righas.png")):
                    return 1
                if src.startswith("art/"):
                    return 2
                return 3 if src.startswith("codex:") else 4
            sources = sorted(de_codex + IMAGES.get(ident, []), key=rang)
            for i, src in enumerate(sources + re.findall(r"art/[\w/.-]+\.png", existe)):
                if src in [s for s, _ in el.get("_src", [])]:
                    continue
                chemin = image(src, f"{ident}-{i}")
                if chemin:
                    el.setdefault("_src", []).append((src, chemin))
            el["images"] = [{"src": c, "source": s.replace(U, "vue ULTRA d'Aden : ").replace("codex:aden-3d-demo:", "rendu 3D de Codex : ")}
                            for s, c in el.pop("_src", [])]
            if prefixe == "SON":
                oggs = []
                for motif in re.findall(r"art/[\w/.*-]+", existe):
                    oggs += sorted(glob.glob(os.path.join(RACINE, motif if "*" in motif or motif.endswith(".ogg") else motif + "*.ogg")))
                for i, ogg in enumerate([o for o in oggs if o.endswith(".ogg")][:3]):
                    el["sons"].append({"src": son(ogg, f"{ident}-{i}"),
                                       "source": os.path.relpath(ogg, RACINE)})
            elements.append(el)
    with open(os.path.join(SORTIE, "elements.json"), "w", encoding="utf-8") as f:
        json.dump(elements, f, ensure_ascii=False)
    shutil.copy(os.path.join(RACINE, "outils", "tableau_inventaire.html"),
                os.path.join(SORTIE, "index.html"))
    json.dump(avis_depot, open(os.path.join(SORTIE, "avis.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    # Copie dans le dépôt + version Markdown lisible sur GitHub.
    if os.path.isdir(DEPOT):
        shutil.rmtree(DEPOT)
    shutil.copytree(SORTIE, DEPOT)
    open(os.path.join(DEPOT, ".gdignore"), "w").close()
    lignes = ["# Tableau de validation des éléments", "",
              "Copie du tableau de Gwendal (version en ligne : https://claude.ai/artifact/AkChRHzRs8Jt6NrP1L5e4d).",
              "Choix et commentaires recopiés par Claude après chaque série de retours.",
              "Pour la version interactive hors ligne : ouvrir `index.html` de ce dossier avec un petit serveur",
              "(`python3 -m http.server` dans ce dossier, puis http://localhost:8000).", ""]
    famille = None
    for e in elements:
        if e["famille"] != famille:
            famille = e["famille"]
            lignes += ["", "## " + famille, "",
                       "| Image | Repère | Élément | Lieu | P | Existe | Choix de Gwendal | Commentaire |",
                       "|---|---|---|---|---|---|---|---|"]
        a = avis_depot.get(e["id"], {})
        img = f'<img src="{e["images"][0]["src"].split("?")[0]}" width="120">' if e["images"] else ""
        com = (a.get("commentaire") or "").replace("|", "/").replace("\n", " ")
        lignes.append(f'| {img} | **{e["id"]}** | {e["nom"].replace("|", "/")} | {", ".join(e["ports"])} '
                      f'| {e["prio"]} | {e["etat"]} | {NOMS_CHOIX.get(a.get("statut", "attente"))} | {com} |')
    open(os.path.join(DEPOT, "README.md"), "w", encoding="utf-8").write("\n".join(lignes) + "\n")
    print(len(elements), "éléments,",
          sum(len(e["images"]) for e in elements), "images,",
          sum(len(e["sons"]) for e in elements), "sons")


if __name__ == "__main__":
    main()
