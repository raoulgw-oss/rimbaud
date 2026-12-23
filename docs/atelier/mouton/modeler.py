"""Mouton de Somalie à tête noire (ANI-01), modelé en volumes fondus.
Repère Godot : x côté, y haut, z vers la tête. Mètres. Garrot 0,64 m.
python3 docs/atelier/mouton/modeler.py /tmp/mouton_brut.npz  (scikit-image)
UV.x = poids de la tête et du cou, UV.y = poids de la patte.
COLOR = (jour dans les plis, oeil, corne du sabot)."""
import sys
import numpy as np

import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modeler_volumes import ellipsoide, cone, fondre, tourner, mailler

def tronc(p):
    d = cone(p, (0,.478,-.30), (0,.478,.21), .150, .138)
    d = fondre(d, ellipsoide(p, (0,.432,-.04), (.166,.158,.30)), .05)
    d = fondre(d, ellipsoide(p, (0,.505,-.37), (.142,.135,.13)), .05)
    d = fondre(d, ellipsoide(p, (0,.450,.245), (.112,.135,.105)), .08)      # poitrail
    d = fondre(d, ellipsoide(p, (0,.370,.285), (.040,.075,.075)), .08)     # fanon discret (Gwendal, 23/12)
    for s in (-1, 1):                                                       # croupe grasse, deux lobes
        d = fondre(d, ellipsoide(p, (s*.052,.445,-.487), (.070,.098,.072)), .022)
    d = fondre(d, cone(p, (0,.405,-.548), (0,.325,-.535), .021, .009), .014)
    return d

def cou(p):
    d = cone(p, (0,.525,.265), (0,.690,.425), .104, .073)
    return fondre(d, cone(p, (0,.44,.300), (0,.62,.430), .046, .044), .06)

CENTRE, PORT, GROS = np.array([0,.76,.49]), np.array([0,.708,.462]), 1.10
def tete(p):
    p = (p - PORT)/GROS + CENTRE
    d = ellipsoide(p, (0,.795,.495), (.056,.062,.080))
    d = fondre(d, cone(p, (0,.782,.535), (0,.712,.655), .048, .031), .035)  # chanfrein busqué
    d = fondre(d, cone(p, (0,.735,.515), (0,.692,.640), .034, .020), .025)  # mâchoire
    d = fondre(d, ellipsoide(p, (0,.838,.480), (.040,.026,.042)), .025)     # bourrelet de la nuque
    for s in (-1, 1):
        d = fondre(d, ellipsoide(p, (s*.046,.808,.535), (.017,.013,.020)), .018)  # arcade
        d = np.maximum(d, -ellipsoide(p, (s*.017,.716,.686), (.006,.009,.012)))
        rot = tourner(.45, s*.25, -s*.50)
        o = ellipsoide(p, (s*.112,.772,.462), (.070,.0135,.034), rot)
        o = np.maximum(o, -ellipsoide(p, (s*.112,.764,.474), (.054,.008,.021), rot))
        d = fondre(d, o, .014)
    # fente de la bouche
    return np.maximum(d, -ellipsoide(p, (0,.698,.650), (.040,.0035,.030), tourner(.53,0,0))) * GROS

def pattes(p):
    d = np.full(p.shape[:-1], 9.)
    for s in (-1, 1):
        x = s*.082
        a = cone(p, (s*.088,.445,.225), (s*.086,.305,.222), .068, .036)
        a = fondre(a, cone(p, (s*.086,.305,.222), (x,.205,.236), .034, .023), .02)
        a = fondre(a, ellipsoide(p, (x,.200,.240), (.024,.030,.024)), .012)
        a = fondre(a, cone(p, (x,.19,.236), (x,.072,.232), .018, .0165), .012)
        a = fondre(a, ellipsoide(p, (x,.066,.231), (.021,.021,.023)), .012)
        b = cone(p, (s*.080,.455,-.345), (s*.092,.345,-.285), .100, .060)
        b = fondre(b, cone(p, (s*.092,.345,-.285), (x,.222,-.392), .052, .023), .025)
        b = fondre(b, ellipsoide(p, (x,.222,-.400), (.022,.032,.025)), .014)
        b = fondre(b, cone(p, (x,.215,-.396), (x,.072,-.372), .019, .0165), .012)
        b = fondre(b, ellipsoide(p, (x,.066,-.370), (.021,.021,.023)), .012)
        for q, z in ((a, .245), (b, -.356)):
            o = np.minimum(cone(p, (x-.0115,.058,z-.012), (x-.0125,.016,z+.010), .014, .0165),
                           cone(p, (x+.0115,.058,z-.012), (x+.0125,.016,z+.010), .014, .0165))
            o = np.maximum(o, -p[..., 1])
            d = np.minimum(d, fondre(q, o, .008))
    return d

def corps(p): return fondre(fondre(tronc(p), cou(p), .05), pattes(p), .035)
def tout(p): return fondre(corps(p), tete(p), .03)

if __name__ == '__main__': mailler(tout, sys.argv[1])
