"""Contrôle hors jeu des GLB V2 du port. Python 3, sans dépendances."""
import json
import math
from pathlib import Path
import struct
import sys

MODELES = ("humain_v2", "righas", "bardey_assis", "said_assis", "said_quai")


def verifier(condition, message):
    if not condition:
        raise ValueError(message)


def vecteurs(doc, bloc, numero, poids):
    a = doc["accessors"][numero]
    vue = doc["bufferViews"][a["bufferView"]]
    verifier(vue["buffer"] == 0 and "sparse" not in a and a["type"] == "VEC4",
             "format de données non pris en charge")
    type_ = a["componentType"]
    entier = type_ in (5121, 5123)
    verifier((entier or (poids and type_ == 5126)) and
             a.get("normalized", False) == (poids and entier), "encodage des influences")
    fmt = struct.Struct("<4" + {5121: "B", 5123: "H", 5126: "f"}[type_])
    diviseur = {5121: 255, 5123: 65535, 5126: 1}[type_] if poids else 1
    pas = vue.get("byteStride", fmt.size)
    debut = vue.get("byteOffset", 0)
    offset = a.get("byteOffset", 0)
    verifier(pas >= fmt.size and offset >= 0 and debut >= 0 and
             offset + (a["count"] - 1) * pas + fmt.size <= vue["byteLength"] and
             debut + vue["byteLength"] <= len(bloc), "données tronquées")
    for i in range(a["count"]):
        v = fmt.unpack_from(bloc, debut + offset + i * pas)
        yield tuple(x / diviseur for x in v) if poids else v


def examiner(fichier, reference=None):
    data = fichier.read_bytes()
    magic, version, taille, n, nature = struct.unpack_from("<4sIII4s", data)
    verifier((magic, version, taille, nature) == (b"glTF", 2, len(data), b"JSON"), "GLB invalide")
    doc = json.loads(data[20:20+n])
    taille_bin, nature = struct.unpack_from("<I4s", data, 20+n)
    bloc = memoryview(data)[28+n:]
    verifier(nature == b"BIN\0" and len(bloc) == taille_bin, "bloc binaire invalide")
    nodes = doc["nodes"]
    skin, = doc["skins"]
    os = skin["joints"]
    verifier(all(0 <= i < len(nodes) for i in os), "articulation absente")
    matrices = doc["accessors"][skin["inverseBindMatrices"]]
    verifier(matrices["count"] == 53 and matrices["type"] == "MAT4" and
             matrices["componentType"] == 5126, "matrices de liaison incompatibles")
    noms = {i: nodes[i]["name"] for i in os}
    verifier(len(os) == len(set(noms.values())) == 53, "53 os distincts requis")
    liens = [(i, j) for i in os for j in nodes[i].get("children", []) if j in noms]
    parents = {j: noms[i] for i, j in liens}
    hierarchie = {nom: parents.get(i) for i, nom in noms.items()}
    verifier(len(liens) == len(parents) == 52 and hierarchie.get("Root", 1) is None,
             "parenté invalide")
    for nom in hierarchie:
        visites = set()
        while nom is not None:
            verifier(nom not in visites, "cycle dans le squelette")
            visites.add(nom)
            nom = hierarchie[nom]
    verifier(reference is None or reference == hierarchie, "squelette différent du maître")
    actifs = set()
    surfaces = sommets = 0
    for node in nodes:
        if "skin" not in node:
            continue
        verifier(node["skin"] == 0, "peau non reconnue")
        for prim in doc["meshes"][node["mesh"]]["primitives"]:
            a = prim["attributes"]
            verifier("WEIGHTS_1" not in a and "JOINTS_1" not in a, "influences supplémentaires")
            total = doc["accessors"][a["POSITION"]]["count"]
            verifier(total > 0 and all(doc["accessors"][a[k]]["count"] == total
                     for k in ("JOINTS_0", "WEIGHTS_0")), "nombre de sommets incohérent")
            for indices, poids in zip(vecteurs(doc, bloc, a["JOINTS_0"], False),
                                      vecteurs(doc, bloc, a["WEIGHTS_0"], True)):
                verifier(all(i < len(os) for i in indices), "indice hors squelette")
                verifier(all(0 <= w <= 1 for w in poids) and
                         math.isclose(sum(poids), 1, abs_tol=1e-5), "poids non normalisés")
                actifs.update(i for i, w in zip(indices, poids) if w > 0)
            surfaces += 1
            sommets += total
    verifier(surfaces > 0, "aucune surface liée")
    print(fichier.stem, taille, surfaces, sommets, len(actifs), sep="\t")
    return hierarchie


if __name__ == "__main__":
    racine = Path(sys.argv[1] if len(sys.argv) > 1 else ".") / "art/ports/aden"
    print("Modèle\tOctets\tSurfaces\tSommets\tOs pondérés")
    ref = None
    for modele in MODELES:
        try:
            resultat = examiner(racine / (modele + ".glb"), ref)
        except (ValueError, KeyError, IndexError, struct.error) as exc:
            sys.exit(f"{modele} — {exc}")
        if ref is None:
            ref = resultat
