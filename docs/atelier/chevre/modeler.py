"""Chèvres du jeu, une base et deux races. Repère Godot, mètres.
RACE=mawri|montagne python3 docs/atelier/chevre/modeler.py /tmp/chevre_brut.npz
mawri : plaine de la Tihama, ports et villes. Garrot 0,64 m, fine, poil ras, oreilles et cornes courtes.
montagne : chèvre jabali du Yémen. Garrot 0,59 m, poil long, cornes en arrière et en dehors.
UV et COLOR comme le mouton ; COLOR.b marque aussi les cornes."""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'mouton'))
from modeler_volumes import ellipsoide, cone, fondre, tourner, mailler

RACE = os.environ.get('RACE', 'mawri')   # RACE=montagne pour l'autre
JABALI = RACE == 'montagne'

def tronc(p):
    d = cone(p, (0,.500,-.27), (0,.492,.18), .112, .104)
    d = fondre(d, ellipsoide(p, (0,.445,-.03), (.128,.135,.25)), .05)
    d = fondre(d, ellipsoide(p, (0,.535,-.30), (.088,.085,.12)), .05)       # hanches saillantes
    d = fondre(d, ellipsoide(p, (0,.450,.225), (.082,.130,.090)), .05)
    d = fondre(d, cone(p, (0,.585,-.25), (0,.590,.16), .022, .026), .05)    # échine marquée
    d = fondre(d, cone(p, (0,.545,-.395), (0,.625,-.455), .024, .013), .02) # queue courte et relevée
    if JABALI:   # poil long : jupe irrégulière sous les flancs
        frange = .010*np.sin(p[...,2]*61.)+.007*np.sin(p[...,2]*137.+2.*np.sign(p[...,0]))
        j = ellipsoide(p, (0,.395,-.02), (.142,.145,.31)); j = np.maximum(j, .285+frange-p[...,1])
        d = fondre(d, j, .03)
    return d

def cou(p):
    d = cone(p, (0,.545,.205), (0,.725,.355), .078, .046)
    return fondre(d, cone(p, (0,.45,.265), (0,.67,.370), .030, .026), .05)

CENTRE, PORT, GROS = np.array([0,.76,.49]), np.array([0,.765,.392]), .86
def tete(p):
    p = (p - PORT)/GROS + CENTRE
    d = ellipsoide(p, (0,.792,.485), (.052,.058,.074))
    d = fondre(d, cone(p, (0,.778,.530), (0,.700,.665), .044, .025), .03)
    d = fondre(d, cone(p, (0,.735,.505), (0,.682,.650), .030, .018), .022)
    if JABALI: d = fondre(d, cone(p, (0,.668,.628), (0,.575,.605), .017, .004), .014)  # barbiche
    for s in (-1, 1):
        d = fondre(d, ellipsoide(p, (s*.043,.806,.530), (.017,.013,.020)), .016)
        d = np.maximum(d, -ellipsoide(p, (s*.014,.703,.690), (.0055,.008,.012)))
        rot = tourner(.35, s*.55, s*.10)
        o = ellipsoide(p, (s*.098,.808,.452), (.062,.0135,.026), rot)
        o = np.maximum(o, -ellipsoide(p, (s*.100,.803,.463), (.048,.008,.016), rot))
        d = fondre(d, o, .012)
    return np.maximum(d, -ellipsoide(p, (0,.690,.655), (.034,.0032,.030), tourner(.55,0,0))) * GROS

def cornes(p):
    p = (p - PORT)/GROS + CENTRE
    d = np.full(p.shape[:-1], 9.); L = .30 if JABALI else .135
    for s in (-1, 1):
        a = np.array([s*.022,.840,.505]); ang = 1.15
        n = 7
        for i in range(n):
            t = i/n; e = L/n
            b = a + e*np.array([s*(.16+.55*t*JABALI+.12*t), np.sin(ang), -np.cos(ang)])
            r = lambda u: .0165*(1-.72*u)+.0011*np.sin(u*40.)
            d = fondre(d, cone(p, a, b, r(t), r(t+1/n)), .004)
            a = b; ang -= (.30 if JABALI else .17)
    return d * GROS

def pattes(p):
    d = np.full(p.shape[:-1], 9.)
    for s in (-1, 1):
        x = s*.066
        a = cone(p, (s*.068,.455,.185), (s*.068,.315,.180), .054, .028)
        a = fondre(a, cone(p, (s*.068,.315,.180), (x,.205,.192), .027, .019), .02)
        a = fondre(a, ellipsoide(p, (x,.200,.196), (.021,.028,.021)), .010)
        a = fondre(a, cone(p, (x,.19,.192), (x,.072,.188), .0145, .0135), .010)
        a = fondre(a, ellipsoide(p, (x,.064,.187), (.018,.018,.020)), .010)
        b = cone(p, (s*.058,.475,-.300), (s*.070,.355,-.245), .076, .044)
        b = fondre(b, cone(p, (s*.070,.355,-.245), (x,.228,-.340), .038, .018), .025)
        b = fondre(b, ellipsoide(p, (x,.226,-.348), (.018,.030,.022)), .012)
        b = fondre(b, cone(p, (x,.215,-.344), (x,.072,-.322), .0155, .0135), .010)
        b = fondre(b, ellipsoide(p, (x,.064,-.320), (.018,.018,.020)), .010)
        for q, z in ((a, .200), (b, -.308)):
            o = np.minimum(cone(p, (x-.010,.054,z-.010), (x-.011,.014,z+.009), .012, .0145),
                           cone(p, (x+.010,.054,z-.010), (x+.011,.014,z+.009), .012, .0145))
            d = np.minimum(d, fondre(q, np.maximum(o, -p[...,1]), .008))
    return d

def corps(p): return fondre(fondre(tronc(p), cou(p), .045), pattes(p), .03)
def tout(p): return fondre(fondre(corps(p), tete(p), .025), cornes(p), .006)

if __name__ == '__main__': mailler(tout, sys.argv[1], pas=.0050)
