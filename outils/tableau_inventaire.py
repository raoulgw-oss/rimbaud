#!/usr/bin/env python3
"""Fabrique les données du tableau de validation des éléments à modéliser.

Lit docs/inventaire/*.md (chaque ligne qui commence par un repère **XXX-nn**),
écrit build/tableau/elements.json, les vignettes (img/) et les sons (son/).
La page elle-même est outils/tableau_inventaire.html, copiée en index.html.

À relancer à chaque changement de l'inventaire, puis republier le tableau :
    python3 outils/tableau_inventaire.py
"""
import glob, json, os, re, shutil, subprocess
from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INV = os.path.join(RACINE, "docs", "inventaire")
SORTIE = os.path.join(RACINE, "build", "tableau")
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

# Images choisies à la main (art/… ou vues ULTRA du port d'Aden).
U = "ultra:"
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
    "ANI-01": ["art/navires/moutons_pont.png"], "ANI-02": ["art/zeila/caravane.png"],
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
    else:
        chemin = os.path.join(RACINE, src)
    if not os.path.exists(chemin):
        return None
    im = Image.open(chemin)
    if im.mode in ("RGBA", "LA", "P"):
        im = im.convert("RGBA")
        fond = Image.new("RGBA", im.size, (38, 33, 52, 255))
        fond.alpha_composite(im)
        im = fond
    im = im.convert("RGB")
    im.thumbnail((1100, 800))
    sortie = os.path.join(SORTIE, "img", nom + ".jpg")
    im.save(sortie, quality=82)
    return "img/" + nom + ".jpg"


def son(ogg, nom):
    os.makedirs(os.path.join(SORTIE, "son"), exist_ok=True)
    sortie = os.path.join(SORTIE, "son", nom + ".mp3")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", ogg, "-t", "25",
                    "-ac", "1", "-b:a", "64k", sortie], check=True)
    return "son/" + nom + ".mp3"


def main():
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
            for i, src in enumerate(IMAGES.get(ident, []) + re.findall(r"art/[\w/.-]+\.png", existe)):
                if src in [s for s, _ in el.get("_src", [])]:
                    continue
                chemin = image(src, f"{ident}-{i}")
                if chemin:
                    el.setdefault("_src", []).append((src, chemin))
            el["images"] = [{"src": c, "source": s.replace(U, "vue ULTRA d'Aden : ")}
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
    print(len(elements), "éléments,",
          sum(len(e["images"]) for e in elements), "images,",
          sum(len(e["sons"]) for e in elements), "sons")


if __name__ == "__main__":
    main()
