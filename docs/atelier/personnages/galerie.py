"""Les personnages nommés. usage : python3 galerie.py atelier.glb corps.npz dossier [nom…]"""
import sys
import numpy as np
from atelier import Personne, Squelette, lisse
import tenues as T

GLB, CORPS, DEST = sys.argv[1:4]
BLEU = (.20, .27, .50)
HABIT = ('spine', 'clavicle', 'upperarm', 'pelvis', 'thigh')


def MOUSTACHE(p, teinte, n=460, long=.0046, large=.0022, creuse=.35, bout=.031, epais=.0010, **k):
    """Moustache en brosse, qui suit la lèvre ; `creuse` : ce qu'il en reste sous le nez."""
    T.barbe(p, lambda x, y, z: np.exp(-((y - 1.5035 + .0075 * (np.abs(x) / .028) ** 1.6) / large) ** 2) * lisse(bout, bout - .005, np.abs(x)) * (creuse + (1 - creuse) * lisse(.0010, .005, np.abs(x))) * (z > .08), n=n, long=long, teinte=teinte, epais=epais, graine=5, **k)


# Traits en volume : (x, y, étendue x, étendue y, avancée, écart, montée), en mètres sur la tête commune.
ABDI = dict(poil=(.150, .105, .082), fard=.75, ton=(.90, 1.0, 1.07), sourcils=1.9, fronce=.0026, bas=.0014, paupiere=.0022, oreilles=1.10,
            relief=[(.028, 1.573, .022, .009, .0030, 0, -.0005), (.054, 1.524, .013, .011, .0020, .0018, 0), (.044, 1.496, .014, .015, -.0035, 0, 0), (.054, 1.472, .012, .012, 0, .0030, 0), (.040, 1.458, .012, .010, -.0015, -.0020, .0010),
                    (0, 1.451, .015, .010, .0035, 0, -.001), (.0165, 1.514, .008, .008, .0014, .0034, 0), (.0275, 1.4880, .012, .007, -.0008, -.0005, -.0068), (0, 1.548, .007, .016, -.0015, 0, 0), (.009, 1.4925, .013, .0045, .0028, 0, .0012), (0, 1.4770, .018, .0060, .0040, 0, -.0014), (.027, 1.501, .0045, .009, -.0018, 0, 0)],
            ombres=[(0, 1.449, .020, .011, .38), (.020, 1.5015, .014, .0050, .35), (.031, 1.482, .006, .018, .30), (.028, 1.503, .0045, .010, .16), (.0065, 1.571, .0035, .009, .16)])

HOUMED = dict(poil=(.150, .115, .098), fard=.75, ton=(.93, 1.08, 1.12), oeil=.70, sourcils=2.8, fronce=.0010, bas=.0010, paupiere=.0032, oreilles=1.06,
              relief=[(.028, 1.573, .022, .009, .0034, 0, -.0006), (.053, 1.527, .012, .010, .0034, .0024, 0), (.045, 1.497, .013, .016, -.0060, -.0010, 0), (.052, 1.470, .014, .013, 0, .0012, 0), (0, 1.450, .013, .010, .0030, 0, -.001),
                      (.0165, 1.514, .007, .007, .0004, .0012, 0), (0, 1.540, .006, .018, .0014, 0, 0), (.0275, 1.4890, .012, .007, -.0008, .0006, -.0010), (.027, 1.502, .0045, .010, -.0026, 0, 0), (.058, 1.560, .012, .014, -.0025, 0, 0)],
              ombres=[(.027, 1.505, .0045, .012, .34), (.047, 1.498, .013, .016, .16), (0, 1.593, .040, .0022, .14), (0, 1.604, .034, .0022, .12), (.030, 1.5415, .013, .0035, .26), (.0545, 1.553, .005, .007, .16), (.020, 1.5015, .014, .0050, .30)])


def TRAITS(arcade=.0030, pommette=.0022, joue=-.0035, machoire=.0025, menton=.0030, aile=.0025, arete=0., coin=-.0050, levre=.0028, sillon=-.0018, plus=()):
    """Les mêmes muscles pour tous, à des forces différentes."""
    return [(.028, 1.573, .022, .009, arcade, 0, -.0005), (.054, 1.525, .0125, .0105, pommette, pommette * .8, 0), (.045, 1.496, .0135, .0155, joue, 0, 0), (.054, 1.471, .013, .0125, 0, machoire, 0), (0, 1.450, .014, .010, menton, 0, -.001),
            (.0165, 1.514, .0075, .0075, aile * .45, aile, 0), (0, 1.544, .0065, .017, arete, 0, 0), (.0275, 1.4880, .012, .007, -.0008, 0, coin), (.009, 1.4925, .013, .0045, levre, 0, levre * .4), (0, 1.4770, .018, .0060, levre * 1.4, 0, -levre * .5), (.027, 1.502, .0045, .0095, sillon, 0, 0), *plus]


def RIDES(age=0., barbe=.30):
    """Peinture des creux : sillons, cernes et front marquent l'âge ; l'ombre de barbe sous le nez."""
    return [(.020, 1.5015, .014, .0050, barbe), (.027, 1.504, .0045, .011, .12 + .22 * age), (.030, 1.5415, .013, .0035, .08 + .20 * age), (.0065, 1.571, .0035, .009, .10 + .08 * age), (.047, 1.498, .013, .016, .05 + .12 * age), (0, 1.593, .040, .0022, .15 * age), (0, 1.604, .034, .0022, .13 * age), (.0545, 1.553, .005, .007, .18 * age)]


TON = (.98, 1.08, 1.14)   # les portraits sont peints au couchant : on retire l'orangé
ABBAN = dict(poil=(.135, .098, .080), fard=.75, ton=TON, oeil=.88, sourcils=2.0, fronce=.0016, bas=.0010, paupiere=.0024, relief=TRAITS(arete=.0014, aile=.0014, joue=-.0045, coin=-.0062), ombres=RIDES(.45))
COMMIS = dict(poil=(.120, .092, .080), fard=.8, ton=(1.02, 1.05, 1.08), b=.5, sourcils=1.9, bas=.0006, paupiere=.0018, moustache=(1.05, 1.15), relief=TRAITS(arcade=.0016, arete=.0012, aile=.0012, joue=-.0040, machoire=0, menton=.0012, coin=-.0030), ombres=RIDES(.10, .10))
TOLOSA = dict(poil=(.150, .105, .082), fard=.75, ton=TON, sourcils=1.6, fronce=-.0018, bas=.0004, paupiere=.0014, oreilles=1.12, relief=TRAITS(arcade=.0014, pommette=.0032, joue=-.0062, machoire=0, menton=.0014, aile=.0030, coin=-.0070, levre=.0034), ombres=RIDES(.25, .20))
INTERPRETE = dict(poil=(.150, .115, .098), fard=.75, ton=TON, oeil=.86, sourcils=2.4, fronce=.0008, bas=.0012, paupiere=.0028, oreilles=1.05, relief=TRAITS(pommette=.0030, joue=-.0030, machoire=.0035, aile=.0032, coin=-.0040, sillon=-.0026), ombres=RIDES(.80))
AINE = dict(poil=(.145, .108, .090), fard=.75, ton=TON, oeil=.92, sourcils=2.2, fronce=.0018, bas=.0010, paupiere=.0022, relief=TRAITS(machoire=.0040, aile=.0020, arete=.0010, coin=-.0055), ombres=RIDES(.35))
CADET = dict(poil=(.150, .105, .082), fard=.8, ton=TON, sourcils=1.5, fronce=.0002, paupiere=.0010, oreilles=1.12, relief=TRAITS(arcade=.0012, pommette=.0012, joue=-.0008, machoire=.0006, menton=.0014, aile=.0032, coin=-.0035, levre=.0036, sillon=-.0006), ombres=RIDES(0, .14))
PACHA = dict(poil=(.560, .535, .500), fard=.75, ton=TON, oeil=.78, sourcils=2.5, fronce=.0012, bas=.0014, paupiere=.0034, oreilles=1.08, relief=TRAITS(arcade=.0036, pommette=.0034, joue=-.0060, arete=.0016, aile=.0018, coin=-.0055, levre=.0008, sillon=-.0028), ombres=RIDES(1., .10))
GARDE = dict(poil=(.130, .096, .080), fard=.75, ton=TON, b=.35, sourcils=2.5, fronce=.0020, bas=.0014, paupiere=.0020, relief=TRAITS(arcade=.0036, machoire=.0050, menton=.0042, arete=.0012, coin=-.0065), ombres=RIDES(.30))
CHAMELIER = dict(poil=(.140, .100, .080), fard=.75, ton=TON, b=.25, oeil=.86, sourcils=1.8, fronce=.0004, bas=.0010, paupiere=.0022, relief=TRAITS(pommette=.0036, joue=-.0048, aile=.0030, levre=.0032, coin=-.0042), ombres=RIDES(.40))


def abdi():
    """Marchand de café de Zeila : grande chevelure bouclée, moustache fine, drap blanc à raie bleue sur l'épaule gauche."""
    sq = Squelette(GLB); sq.bras('r', (-.215, .995, .235), (-1, -.4, -.8)); sq.main('r', (.35, -.10, 1), (1, .15, -.3)); sq.bras('l', (.215, .995, .235), (1, -.4, -.8)); sq.main('l', (-.35, -.10, 1), (-1, .15, -.3)); sq.fermer('r', (8, 10, 6), 0); sq.fermer('l', (8, 10, 6), 0); sq.incliner('head', (1, 0, 0), 3)
    p = Personne(sq, CORPS, 'abdi', mince=.35, muscle=.15, modele=ABDI)
    P, _ = T.jupe(p, bandes=[(.040, .012, BLEU), (.060, .004, BLEU)]); T.ceinture(p, P)
    T.drap(p, raies=[(.040, .018, BLEU), (.058, .004, BLEU)], bas=.978); T.sandales(p); p.peau(cache=p.cacher(jupe=(.30, .97)), teinte=.80)
    T.cheveux(p, epais=(.040, .032), teinte=(.175, .125, .098), reflet=(.42, .31, .24))
    MOUSTACHE(p, ABDI['poil'])
    T.barbe(p, lambda x, y, z: np.maximum(lisse(1.468, 1.462, y) * lisse(.020, .010, np.abs(x)), lisse(.026, .029, np.abs(x)) * lisse(.036, .032, np.abs(x)) * lisse(1.500, 1.494, y) * .5) * lisse(1.440, 1.450, y) * (z > .08), n=460, long=.0030, teinte=(.21, .135, .10), epais=.00065); return p


def abban():
    """Guide et garant des caravanes : drap écru, épaule droite nue, lance, petit bouclier de cuir."""
    sq = Squelette(GLB); sq.bras('r', (-.335, 1.17, .205), (-.7, -1, -.2)); sq.main('r', (.35, .10, 1), (0, 1, -.05)); sq.fermer('r', (62, 72, 45), 42)
    sq.bras('l', (.275, 1.035, .165), (1, -.8, -.7)); sq.main('l', (-.30, -.15, 1), (-.2, 1, .1)); sq.fermer('l', (55, 65, 40), 25); sq.incliner('neck_01', (0, 1, 0), 7); sq.incliner('head', (0, 1, 0), 9)
    p = Personne(sq, CORPS, 'abban', modele=ABBAN, mince=.45, muscle=.30, age=.25); ecru = np.array([.79, .73, .62])
    P, _ = T.jupe(p, bas=.22, teinte=ecru, pan=-.35, graine=6, evase=.035); T.ceinture(p, P, teinte=ecru * .9, graine=9)
    T.drap(p, teinte=ecru, haut=(.045, 1.412), pente=1.0, tombe=.24, bas=.978, graine=23, plis=1.25); T.sandales(p); p.peau(cache=p.cacher(jupe=(.25, .97)), teinte=.74)
    T.lance(p); T.bouclier(p, (.300, 1.030, .285), (.30, .06, 1)); T.cheveux(p, epais=(.030, .022), boucle=.0085, graine=8)
    T.barbe(p, lambda x, y, z: lisse(1.470, 1.462, y) * lisse(1.425, 1.440, y) * np.maximum(lisse(.034, .022, np.abs(x)), .75 * lisse(.080, .070, np.abs(x)) * lisse(.028, .036, np.abs(x))) * (z > .04), n=900, long=.0075, epais=.0010)
    MOUSTACHE(p, ABBAN['poil'], n=520, long=.0065, large=.0030, creuse=.7, bout=.034); return p


def commis():
    """Commis banian de la maison Bardey : turban blanc, moustache cirée, tunique longue, châle, registre rouge."""
    sq = Squelette(GLB); sq.bras('l', (.075, 1.095, .235), (1, -.7, -.5)); sq.main('l', (-1, .10, .12), (.05, 1, .15)); sq.fermer('l', (22, 28, 18), 12)
    sq.bras('r', (-.175, .985, .195), (-1, -.7, -.7)); sq.main('r', (.75, .15, .55), (.1, .75, .6)); sq.fermer('r', (30, 34, 22), 10)
    p = Personne(sq, CORPS, 'commis', modele=COMMIS, mince=.55, age=.10); blanc = np.array([.86, .82, .73])
    T.jupe(p, haut=.93, bas=.19, teinte=blanc * .96, pan=.10, graine=14, evase=.05, plis=1.35); T.tunique(p, blanc, galon=blanc * .86); T.sandales(p, np.array([.30, .17, .11])); p.peau(cache=p.cacher(os=HABIT, jupe=(.22, .9)), teinte=.86)
    T.registre(p, (-.045, 1.115, .205), (1, .12, .02), (-.10, 1, .22)); T.turban(p); return p


def tolosa():
    """Tolosa libéré : chemise indigo usée, châle écru, il tend la main et pose l'autre sur le cœur."""
    sq = Squelette(GLB); sq.bras('r', (-.085, 1.085, .400), (-.6, -1, -.4)); sq.main('r', (.12, .05, 1), (.10, 1, 0)); sq.fermer('r', (10, 14, 8), 0)
    sq.bras('l', (.105, 1.185, .185), (1, -.9, -.3)); sq.main('l', (-1, .28, .10), (.25, 1, .10)); sq.fermer('l', (10, 14, 10), 5); sq.incliner('head', (1, 0, 0), 5)
    p = Personne(sq, CORPS, 'tolosa', modele=TOLOSA, mince=.75, muscle=.05); indigo = np.array([.215, .235, .330])
    T.jupe(p, haut=.93, bas=.26, teinte=np.array([.66, .59, .47]), pan=-.4, graine=31, evase=.035, bandes=[(.035, .014, (.30, .20, .16))]); T.tunique(p, indigo, galon=indigo * .72, boutons=(.45, .40, .33)); T.sandales(p); p.peau(cache=p.cacher(os=HABIT, jupe=(.29, .9)), teinte=.72)
    T.cheveux(p, epais=(.019, .014), boucle=.0072, relief=.0045, graine=17, meches=460); return p


def interprete():
    """Interprète somali du port : barbe grise, calotte brodée, tunique grège, futa à carreaux, étoffe sur l'épaule."""
    sq = Squelette(GLB); sq.bras('r', (-.050, .985, .225), (-1, -.8, -.5)); sq.main('r', (1, -.12, .25), (.1, 1, .2)); sq.bras('l', (.060, 1.000, .205), (1, -.8, -.5)); sq.main('l', (-1, -.12, .20), (-.1, 1, .2)); sq.fermer('r', (22, 26, 15), 5); sq.fermer('l', (22, 26, 15), 5); sq.incliner('head', (0, 1, 0), -8)
    p = Personne(sq, CORPS, 'interprete', modele=INTERPRETE, mince=.30, age=.35); grege = np.array([.60, .52, .40])
    T.jupe(p, haut=.93, bas=.18, teinte=np.array([.74, .70, .62]), carreaux=(.24, .26, .38), pan=.3, graine=41, evase=.03); T.tunique(p, grege, galon=(.36, .20, .15), sangle=(.40, .16, .13)); T.sandales(p); p.peau(cache=p.cacher(os=HABIT, jupe=(.21, .9)), teinte=.74)
    T.cheveux(p, epais=(.008, .013), boucle=.006, relief=.003, graine=27, meches=200, gris=.7); T.bonnet(p)
    T.barbe(p, lambda x, y, z: lisse(1.473, 1.466, y) * lisse(1.425, 1.440, y) * lisse(.066, .050, np.abs(x)) * (z > .03), n=900, long=.0120, gris=.75, epais=.0011)
    MOUSTACHE(p, INTERPRETE['poil'], n=560, long=.0080, large=.0034, creuse=.8, bout=.034, gris=.30); return p


def berger():
    """Berger de l'Ogaden, à la foire de Berbera : longues boucles roussies par le soleil, barbe grise, drap ocre rayé, bâton fourchu."""
    sq = Squelette(GLB); sq.bras('r', (-.275, 1.20, .235), (-.7, -1, -.2)); sq.main('r', (.45, .12, 1), (0, 1, -.05)); sq.fermer('r', (62, 72, 45), 42)
    sq.bras('l', (.10, 1.00, .20), (1, -.8, -.5)); sq.main('l', (-1, -.05, .25), (-.1, 1, .2)); sq.fermer('l', (20, 24, 15), 5); sq.incliner('neck_01', (0, 1, 0), -5); sq.incliner('head', (0, 1, 0), -7)
    p = Personne(sq, CORPS, 'berger', mince=.60, muscle=.20, age=.40); ocre = np.array([.66, .50, .32]); brun = (.36, .15, .10)
    P, _ = T.jupe(p, bas=.30, teinte=ocre, pan=-.35, graine=56, evase=.035, bandes=[(.05, .02, brun), (.08, .006, brun)]); T.ceinture(p, P, teinte=ocre * .8, graine=59)
    T.drap(p, teinte=ocre, raies=[(.030, .014, brun), (.050, .005, brun), (.066, .005, brun)], haut=(.045, 1.412), pente=1.05, tombe=.26, bas=.978, graine=53, plis=1.3); T.sandales(p); p.peau(cache=p.cacher(jupe=(.33, .97)), teinte=.80)
    T.lance(p, haut=2.05, fer=False); T.cheveux(p, epais=(.046, .044), boucle=.0135, relief=.0085, graine=61, meches=760, reflet=(.55, .33, .20), gris=.35)
    T.barbe(p, lambda x, y, z: lisse(1.473, 1.466, y) * lisse(1.425, 1.440, y) * lisse(.052, .034, np.abs(x)) * (z > .05), n=420, long=.013, gris=.45); return p


def aine():
    """Fils aîné du pacha : longue jupe blanche, tunique ocre et ceinture brique, courte barbe, mains croisées devant lui."""
    sq = Squelette(GLB); sq.bras('r', (-.040, .985, .215), (-1, -.8, -.5)); sq.main('r', (1, -.15, .22), (.1, 1, .2)); sq.bras('l', (.055, 1.005, .195), (1, -.8, -.5)); sq.main('l', (-1, -.12, .20), (-.1, 1, .2)); sq.fermer('r', (24, 28, 16), 6); sq.fermer('l', (24, 28, 16), 6); sq.incliner('head', (0, 1, 0), 5)
    p = Personne(sq, CORPS, 'aine', modele=AINE, mince=.35, muscle=.20, age=.05); blanc = np.array([.86, .83, .75])
    T.jupe(p, haut=.93, bas=.15, teinte=blanc * .97, pan=.25, graine=71, evase=.05, plis=1.2); T.tunique(p, blanc, galon=(.60, .47, .29), sangle=(.50, .22, .14)); T.sandales(p, np.array([.30, .17, .11])); p.peau(cache=p.cacher(os=HABIT, jupe=(.18, .9)), teinte=.78)
    T.cheveux(p, epais=(.020, .016), boucle=.0075, relief=.0045, graine=73, meches=460)
    T.barbe(p, lambda x, y, z: np.maximum(lisse(1.476, 1.468, y), lisse(.026, .031, np.abs(x)) * lisse(1.498, 1.490, y)) * lisse(1.428, 1.442, y) * lisse(.058, .044, np.abs(x)) * (z > .05), n=820, long=.0085, gris=.35, epais=.0010)
    MOUSTACHE(p, AINE['poil'], n=520, long=.0068, large=.0030, creuse=.7, gris=.05); return p


def cadet():
    """Fils cadet du pacha : tunique crème, calotte brodée, une main dans l'autre."""
    sq = Squelette(GLB); sq.bras('r', (-.195, .905, .075), (-1, -.5, -.9)); sq.main('r', (.10, -1, .22), (.25, .2, 1)); sq.fermer('r', (18, 22, 14), 6)
    sq.bras('l', (.060, 1.075, .225), (1, -.8, -.5)); sq.main('l', (-1, .10, .15), (.05, 1, .15)); sq.fermer('l', (24, 28, 18), 8); sq.incliner('head', (0, 1, 0), -7)
    p = Personne(sq, CORPS, 'cadet', modele=CADET, mince=.80, muscle=.05); creme = np.array([.80, .74, .62])
    T.jupe(p, haut=.93, bas=.17, teinte=creme * .97, pan=-.2, graine=81, evase=.045, plis=1.1); T.tunique(p, creme, galon=creme * .88, sangle=(.24, .30, .46)); T.sandales(p, np.array([.30, .17, .11])); p.peau(cache=p.cacher(os=HABIT, jupe=(.20, .9)), teinte=.82)
    T.cheveux(p, epais=(.012, .015), boucle=.0065, relief=.0035, graine=83, meches=260); T.bonnet(p, teinte=(.84, .80, .70), brode=(.62, .47, .20))
    MOUSTACHE(p, (.21, .14, .11), n=300, long=.0032, large=.0018, creuse=.2, bout=.027, epais=.0007); return p


def pacha():
    """Abou Bekr, pacha de Zeila, assis sur son divan : robe bleu nuit galonnée d'or, chemise blanche, grand turban, barbe blanche."""
    sq = Squelette(GLB); G = lambda k: sq.G[sq.id[k]][:3, 3].copy(); pied = {c: G('ball_' + c) - G('foot_' + c) for c in 'lr'}; dy = .395
    i = sq.id['pelvis']; q = sq.parent[i]; R = sq.G[q][:3, :3] if q >= 0 else np.eye(3); sq.L[i][:3, 3] += np.linalg.inv(R) @ np.array([0, -dy, -.03]); sq.calculer()
    for c, k in (('r', -1), ('l', 1)):
        sq.pointer('thigh_' + c, 'calf_' + c, (k * .155, .510, .42)); sq.pointer('calf_' + c, 'foot_' + c, (k * .130, .085, .43 if k < 0 else .39)); sq.pointer('foot_' + c, 'ball_' + c, G('foot_' + c) + pied[c] + [k * .02, 0, 0])
    sq.bras('r', (-.160, .640, .315), (-1, -.6, -.4)); sq.main('r', (.12, -.22, 1), (1, .1, .1)); sq.bras('l', (.155, .645, .270), (1, -.6, -.4)); sq.main('l', (-.20, -.16, 1), (-1, .1, -.1)); sq.fermer('r', (14, 18, 12), 4); sq.fermer('l', (12, 16, 10), 4); sq.incliner('head', (1, 0, 0), 2)
    p = Personne(sq, CORPS, 'pacha', modele=PACHA, mince=.25, age=.45); nuit = np.array([.125, .130, .235]); or_ = (.74, .56, .25); blanc = np.array([.86, .82, .73])
    T.robe_assise(p, nuit, large=.17, plis=1.5); T.tunique(p, nuit, galon=nuit); T.sandales(p, np.array([.30, .17, .11])); p.peau(cache=p.cacher(os=HABIT, jupe=(.13, .80)), teinte=.92); T.encolure(p, dy, blanc, or_)
    T.turban(p, teinte=blanc, rayons=(.112, .098, .124), centre=(0, 1.640, .038)); T.pan_de_turban(p, [(.098, 1.20, .02), (.118, 1.125, .035), (.120, 1.055, .085), (.105, .97, .125), (.098, .87, .128), (.100, .79, .125)], teinte=blanc)
    T.barbe(p, lambda x, y, z: np.maximum(lisse(1.474, 1.466, y), lisse(.046, .054, np.abs(x)) * lisse(1.53, 1.51, y)) * lisse(1.420, 1.436, y) * lisse(.078, .068, np.abs(x)) * (z > .015), n=1300, long=.017, gris=.88, teinte=(.17, .15, .14))
    MOUSTACHE(p, (.17, .15, .14), n=480, long=.0110, large=.0036, creuse=.85, bout=.036, gris=.85); return p


def houmed():
    """Houmed, marchand : bandeau rouge noué, cheveux et barbe grisonnants, drap écru à raie indigo, la main ouverte vers l'acheteur."""
    sq = Squelette(GLB); sq.bras('r', (-.230, 1.055, .300), (-.8, -1, -.5)); sq.main('r', (.30, .10, 1), (-1, .25, .1)); sq.fermer('r', (16, 22, 14), 4)
    sq.bras('l', (.150, 1.000, .225), (1, -.6, -.8)); sq.main('l', (-1, -.10, .35), (-.1, 1, .25)); sq.fermer('l', (22, 28, 18), 6); sq.incliner('head', (0, 1, 0), 4); sq.incliner('head', (0, 0, 1), 3)
    p = Personne(sq, CORPS, 'houmed', mince=.50, muscle=.20, age=.35, modele=HOUMED); ecru = np.array([.77, .69, .56])
    P, _ = T.jupe(p, bas=.24, teinte=np.array([.52, .27, .19]), pan=.30, graine=101, evase=.04, bandes=[(.040, .014, (.80, .70, .52)), (.064, .005, (.80, .70, .52))]); T.ceinture(p, P, teinte=ecru * .9, graine=102)
    T.drap(p, teinte=ecru, raies=[(.048, .020, BLEU), (.068, .004, BLEU)], bas=.978, graine=103, plis=1.25); T.sandales(p); p.peau(cache=p.cacher(jupe=(.27, .97)), teinte=.86)
    T.cheveux(p, epais=(.024, .020), boucle=.0080, relief=.0048, graine=104, meches=520, gris=.85, teinte=(.150, .115, .098), reflet=(.42, .33, .28)); T.bandeau(p)
    T.barbe(p, lambda x, y, z: np.maximum(lisse(1.470, 1.462, y), lisse(.048, .056, np.abs(x)) * lisse(1.505, 1.485, y)) * lisse(1.420, 1.436, y) * lisse(.074, .064, np.abs(x)) * (z > .03), n=900, long=.0085, gris=.65, teinte=(.17, .14, .12), epais=.0011)
    MOUSTACHE(p, HOUMED['poil'], n=560, long=.0070, large=.0030, gris=.08); return p


def garde():
    """Garde du pacha : tenue blanche de drap à boutons de laiton, ceinturon de cuir, tarbouche, fusil crosse au sol."""
    sq = Squelette(GLB); sq.bras('r', (-.315, 1.080, .130), (-.8, -1, -.5)); sq.main('r', (.15, .10, 1), (.1, 1, -.05)); sq.fermer('r', (58, 70, 45), 34)
    sq.bras('l', (.235, .880, .045), (1, -.4, -.9)); sq.main('l', (-.05, -1, .14), (-.15, .1, 1)); sq.fermer('l', (14, 18, 12), 4); sq.incliner('head', (0, 1, 0), -4)
    p = Personne(sq, CORPS, 'garde', modele=GARDE, mince=.30, muscle=.25, age=.10); blanc = np.array([.83, .80, .72])
    T.pantalon(p, blanc * .97); T.tunique(p, blanc, galon=blanc * .90, boutons=(.66, .48, .20), sangle=(.34, .20, .11)); T.sandales(p, np.array([.22, .14, .10])); p.peau(cache=p.cacher(os=HABIT, jupe=(.19, .9)), teinte=.84)
    T.cheveux(p, epais=(.004, .006), boucle=.005, relief=.002, graine=113, meches=40); T.tarbouche(p); T.fusil(p)
    MOUSTACHE(p, GARDE['poil'], n=620, long=.0095, large=.0034, creuse=.8, bout=.037, epais=.0011); return p


def chamelier():
    """Chamelier du marché : futa brique à liseré clair, drap de coton brut jeté sur l'épaule, chevelure bouclée, bâton."""
    sq = Squelette(GLB); sq.bras('r', (-.300, 1.090, .190), (-.8, -1, -.3)); sq.main('r', (.35, .10, 1), (0, 1, -.05)); sq.fermer('r', (62, 72, 45), 42)
    sq.bras('l', (.200, .930, .130), (1, -.5, -.9)); sq.main('l', (-.45, -.80, .50), (-.2, .6, 1)); sq.fermer('l', (22, 26, 16), 6); sq.incliner('head', (0, 1, 0), 6)
    p = Personne(sq, CORPS, 'chamelier', modele=CHAMELIER, mince=.60, muscle=.30); brut = np.array([.80, .75, .64]); brique = np.array([.50, .22, .15])
    P, _ = T.jupe(p, bas=.31, teinte=brique, pan=-.30, graine=121, evase=.035, bandes=[(.035, .012, (.78, .66, .46)), (.056, .005, (.78, .66, .46))]); T.ceinture(p, P, teinte=brut * .85, graine=122)
    T.drap(p, teinte=brut, raies=[(.030, .010, (.52, .24, .17)), (.046, .004, (.52, .24, .17))], haut=(.050, 1.415), pente=1.10, tombe=.22, bas=.978, graine=123, plis=1.3); T.sandales(p); p.peau(cache=p.cacher(jupe=(.34, .97)), teinte=.74)
    T.lance(p, haut=1.62, fer=False); T.cheveux(p, epais=(.036, .032), boucle=.0105, relief=.0065, graine=124, meches=640)
    MOUSTACHE(p, CHAMELIER['poil'], n=420, long=.0050, large=.0024, creuse=.4)
    T.barbe(p, lambda x, y, z: lisse(1.466, 1.460, y) * lisse(1.436, 1.446, y) * lisse(.024, .010, np.abs(x)) * (z > .08), n=420, long=.0060, epais=.0009); return p


PERSONNES = dict(chamelier=chamelier, garde=garde, houmed=houmed, pacha=pacha, aine=aine, cadet=cadet, berger=berger, tolosa=tolosa, interprete=interprete, abdi=abdi, abban=abban, commis=commis)
CASES = dict(chamelier=(.75, .75, .25, .25), garde=(.5, .75, .25, .25), houmed=(.25, 0, .25, .25), pacha=(.25, .75, .25, .25), aine=(.5, .25, .25, .25), cadet=(.75, .25, .25, .25), berger=(0, 0, 1, 1), abdi=(0, .5, .25, .25), abban=(.25, .5, .25, .25), commis=(.5, .5, .25, .25), tolosa=(0, 0, .5, 1), interprete=(.5, 0, .5, 1))
if __name__ == '__main__':
    for nom in sys.argv[4:] or PERSONNES:
        print(nom); p = PERSONNES[nom](); p.brut('%s/%s.bin' % (DEST, nom), CASES[nom]); p.visage.save('%s/%s.png' % (DEST, nom))
