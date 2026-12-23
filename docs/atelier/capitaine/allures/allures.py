"""Allures du capitaine, tirées de vraies personnes filmées par l'université Carnegie Mellon.

    python3 allures.py cmu.h5 humanoid_CMU_V2020.xml squelette.json allures.json

Pour chaque allure : on moyenne les foulées de l'enregistrement, on les reporte sur le squelette
commun (mêmes directions de membres, proportions du capitaine), puis on tient le pied porteur
immobile au sol pour la vitesse du jeu. Voir README.md pour les sources.
"""
import json, sys
import xml.etree.ElementTree as ET
import h5py
import numpy as np

H5, XML, REST, SORTIE = sys.argv[1:5]
CLES = 32
CORPS = 'root lhipjoint lfemur ltibia lfoot ltoes rhipjoint rfemur rtibia rfoot rtoes lowerback upperback thorax lowerneck upperneck head lclavicle lhumerus lradius lwrist lhand lfingers lthumb rclavicle rhumerus rradius rwrist rhand rfingers rthumb'.split()
C = {n: i for i, n in enumerate(CORPS)}
# nom : enregistrement, début, fin (images), foulée voulue en mètres (deux pas), vitesse visée en m/s
ALLURES = {
    'marche': dict(clip='CMU_007_12', foulee=1.56, vitesse=2.10, remonter=.05, tendre=.014, rebond=1.5, poing=.4),
    'trot': dict(clip='CMU_016_36', foulee=1.92, vitesse=2.66, remonter=.015, rebond=.75, poing=1.1),
    'course': dict(clip='CMU_035_18', foulee=2.26, vitesse=3.41, remonter=.015, rebond=.75, poing=1.2),
}
SEMELLE_Y = .0015          # dessous de la semelle du capitaine, squelette au repos
TALON, PLANTE = -.045, .1213   # appuis en z, squelette au repos

PLI = dict(index=38, middle=44, ring=50, pinky=54)   # degrés, doigt fermé

def norme(v):
    return v / np.linalg.norm(v, axis=-1, keepdims=True)

def mat(q):                # quaternion w, x, y, z
    w, x, y, z = np.moveaxis(np.asarray(q, float) / np.linalg.norm(q, axis=-1, keepdims=True), -1, 0)
    return np.stack([np.stack([1-2*(y*y+z*z), 2*(x*y-w*z), 2*(x*z+w*y)], -1),
                     np.stack([2*(x*y+w*z), 1-2*(x*x+z*z), 2*(y*z-w*x)], -1),
                     np.stack([2*(x*z-w*y), 2*(y*z+w*x), 1-2*(x*x+y*y)], -1)], -2)

def quat(m):               # x, y, z, w
    w = np.sqrt(max(0., 1+m[0, 0]+m[1, 1]+m[2, 2]))/2
    if w > .05:
        return np.array([m[2, 1]-m[1, 2], m[0, 2]-m[2, 0], m[1, 0]-m[0, 1], 4*w*w])/(4*w)
    i = int(np.argmax(np.diag(m))); j, k = (i+1) % 3, (i+2) % 3
    s = np.sqrt(max(1e-12, 1+m[i, i]-m[j, j]-m[k, k]))*2
    q = np.zeros(4); q[i] = s/4; q[j] = (m[j, i]+m[i, j])/s; q[k] = (m[k, i]+m[i, k])/s; q[3] = (m[k, j]-m[j, k])/s
    return q

def axe(a, t):
    a = np.asarray(a, float); a = a/np.linalg.norm(a); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K

def mini(a, b):            # plus petite rotation qui amène a sur b
    a, b = norme(np.asarray(a, float)), norme(np.asarray(b, float)); c = np.cross(a, b); s = np.linalg.norm(c)
    return np.eye(3) if s < 1e-9 else axe(c, np.arctan2(s, a@b))

def projeter(m):
    u, _, v = np.linalg.svd(m); return u@np.diag([1, 1, np.linalg.det(u@v)])@v

def melange(a, b, t):      # interpolation courte entre deux rotations
    r = a.T@b; q = quat(r)
    if q[3] < 0: q = -q
    s = np.linalg.norm(q[:3])
    return a if s < 1e-9 else a@axe(q[:3], t*2*np.arctan2(s, q[3]))

# Position de référence du mannequin CMU, bras ouverts.
def reference():
    pos, rot = {}, {}
    def suivre(b, p, r):
        p = p+r@np.array([float(x) for x in b.get('pos', '0 0 0').split()])
        r = r@mat(np.array([float(x) for x in b.get('quat', '1 0 0 0').split()]))
        pos[b.get('name')], rot[b.get('name')] = p, r
        for e in b.findall('body'): suivre(e, p, r)
    racine = [b for b in ET.parse(XML).getroot().iter('body') if b.get('name') == 'root'][0]
    racine.attrib.pop('quat', None); racine.attrib.pop('pos', None)
    suivre(racine, np.zeros(3), np.eye(3))
    return pos, rot

REF_P, REF_R = reference()
OS = json.load(open(REST))
NOMS = [o['nom'] for o in OS]; ID = {n: i for i, n in enumerate(NOMS)}
PARENT = [o['parent'] for o in OS]
L_P = np.array([o['position'] for o in OS]); L_R = mat(np.array([[o['rotation'][3], *o['rotation'][:3]] for o in OS]))
G_P, G_R = np.zeros((len(OS), 3)), np.zeros((len(OS), 3, 3))
for i, p in enumerate(PARENT):
    G_R[i] = L_R[i] if p < 0 else G_R[p]@L_R[i]
    G_P[i] = L_P[i] if p < 0 else G_P[p]+G_R[p]@L_P[i]
DOIGTS = {n: mat(np.array([q[3], *q[:3]])) for n, q in json.load(open(REST.replace('.json', '-doigts.json'))).items()}

SEGMENTS = {}              # os du jeu : (corps CMU, corps suivant, os suivant)
for c, s in (('l', '_l'), ('r', '_r')):
    SEGMENTS['thigh'+s] = (c+'femur', c+'tibia', 'calf'+s)
    SEGMENTS['calf'+s] = (c+'tibia', c+'foot', 'foot'+s)
    SEGMENTS['upperarm'+s] = (c+'humerus', c+'radius', 'lowerarm'+s)
    SEGMENTS['lowerarm'+s] = (c+'radius', c+'hand', 'hand'+s)
MIROIR = {n: n[:-2]+('_r' if n.endswith('_l') else '_l') if n[-2:] in ('_l', '_r') else n for n in NOMS}
X = np.diag([-1., 1, 1])

def foulees(clip):
    """Rotations (relatives à la référence) et positions, dans le repère gauche, haut, avant, sur un cycle moyen."""
    w = h5py.File(H5, 'r')[clip]['walkers/walker_0']
    # Le fichier range tous les corps sauf la racine, avec un repère de plus après la tête.
    P = w['body_positions'][:]; n = P.shape[1]
    ordre = [0]+[i for i in range(31) if i != 16]
    P = P.reshape(31, 3, n).transpose(2, 0, 1)[:, ordre]; P[:, 0] = w['position'][:].T
    Q = w['body_quaternions'][:].reshape(31, 4, n).transpose(2, 0, 1)[:, ordre]; Q[:, 0] = w['quaternion'][:].T
    R = mat(Q)
    # Meilleur cycle : la pose du début revient à la fin.
    rel = P-P[:, [0]]; v = P[-1, 0, :2]-P[0, 0, :2]; v /= np.linalg.norm(v)
    notes = [(np.sqrt(np.mean((rel[a+T]-rel[a])**2)), a, T) for T in range(20, 38) for a in range(n-T)]
    note, a, T = min(notes, key=lambda x: x[0])
    A = np.array([[-v[1], v[0], 0], [0, 0, 1], [v[0], v[1], 0]])   # gauche, haut, avant
    long = float((P[a+T, 0]-P[a, 0])@A[2])
    t = a+np.arange(CLES)*T/CLES; i = np.floor(t).astype(int); f = t-i
    p = (P[i]*(1-f)[:, None, None]+P[np.minimum(i+1, n-1)]*f[:, None, None])@A.T
    r = np.array([[projeter(A@(R[i[k], j]*(1-f[k])+R[min(i[k]+1, n-1), j]*f[k])@REF_R[CORPS[j]].T) for j in range(31)] for k in range(CLES)])
    # Raccord : répartir sur le cycle le petit écart entre la fin et le début.
    u = np.arange(CLES)/CLES-.5
    p[:, :, 2] -= (u*long)[:, None]
    ecart = (P[a+T]-P[a])@A.T-[0, 0, long]
    p -= u[:, None, None]*ecart
    for j in range(31):
        fin, debut = A@R[a+T, j]@REF_R[CORPS[j]].T, A@R[a, j]@REF_R[CORPS[j]].T
        for k in range(CLES): r[k, j] = r[k, j]@melange(np.eye(3), fin.T@debut, u[k]+.5)
    p[:, :, [0, 2]] -= p[:, 0][:, [0, 2]].mean(0)
    # Phase 0 : le pied gauche passe devant le droit.
    e = p[:, C['lfoot'], 2]-p[:, C['rfoot'], 2]
    z = int(np.argmin(np.abs(np.where((e >= 0) & (np.roll(e, 1) < 0), e, 9)))); p, r = np.roll(p, -z, 0), np.roll(r, -z, 0)
    print(clip, 'cycle %.2f s, %.2f m, écart de raccord %.1f cm' % (T*.03, long, note*100))
    return p, r, long, T*.03

def symetriser(p, r, part=.75):
    """Rapproche la gauche de la droite, sans effacer toute différence."""
    m = [C[{'l': 'r', 'r': 'l'}[n[0]]+n[1:]] if n[0] in 'lr' and n[1:] in ('hipjoint', 'femur', 'tibia', 'foot', 'toes', 'clavicle', 'humerus', 'radius', 'wrist', 'hand', 'fingers', 'thumb') else C[n] for n in CORPS]
    d = CLES//2
    p2 = np.roll(p[:, m], -d, 0)@X; r2 = X@np.roll(r[:, m], -d, 0)@X
    p = p*(1-part/2)+p2*part/2
    r = np.array([[projeter(r[k, j]*(1-part/2)+r2[k, j]*part/2) for j in range(31)] for k in range(CLES)])
    return p, r

def lisser(x, harmoniques):
    """Garde les premières harmoniques : le mouvement reste, le tremblement de la capture part."""
    f = np.fft.rfft(x, axis=0); f[harmoniques+1:] = 0
    return np.fft.irfft(f, CLES, axis=0)

def fabriquer(nom, a):
    p, r, long, duree = foulees(a['clip'])
    p, r = symetriser(p, r)
    p = lisser(p, 7); r = lisser(r, 7); r = np.array([[projeter(m) for m in x] for x in r])
    hanche_cmu = (p[:, C['lfemur']]+p[:, C['rfemur']])/2
    l_nous = np.linalg.norm(L_P[ID['calf_l']])+np.linalg.norm(L_P[ID['foot_l']])
    l_cmu = np.mean([np.linalg.norm(p[:, C[c+'tibia']]-p[:, C[c+'femur']], axis=1)+np.linalg.norm(p[:, C[c+'foot']]-p[:, C[c+'tibia']], axis=1) for c in 'lr'])
    # La cheville du mannequin CMU touche presque le sol : on compare les hauteurs de hanche au sol.
    bas_cmu = np.mean([np.percentile(p[:, C[c+'foot'], 1], 15) for c in 'lr'])
    ech = (l_nous+G_P[ID['foot_l']][1])/(l_cmu+bas_cmu)
    etire = a['foulee']/(long*ech)
    print(nom, 'échelle %.3f' % ech, 'foulée du modèle %.2f m, allongée de %.0f %%' % (long*ech, 100*(etire-1)), 'cadence %.2f s contre %.2f s filmé' % (a['foulee']/a['vitesse'], duree))
    G = np.repeat(G_R[None], CLES, 0)
    for k in range(CLES):
        bassin, tronc = r[k, C['root']], r[k, C['thorax']]
        droit = np.eye(3)
        # Le buste suit l'enregistrement, la tête reste tournée vers l'avant.
        G[k, ID['pelvis']] = bassin@G_R[ID['pelvis']]
        for os, t in (('spine_01', .25), ('spine_02', .55), ('spine_03', 1.)):
            G[k, ID[os]] = melange(bassin, tronc, t)@G_R[ID[os]]
        G[k, ID['neck_01']] = melange(tronc, droit, .5)@G_R[ID['neck_01']]
        G[k, ID['head']] = melange(tronc, droit, .88)@G_R[ID['head']]
        for c, s in (('l', '_l'), ('r', '_r')):
            G[k, ID['clavicle'+s]] = melange(tronc, r[k, C[c+'clavicle']], .6)@G_R[ID['clavicle'+s]]
        for os, (corps, suite, fin) in SEGMENTS.items():
            nous = norme(G_P[ID[fin]]-G_P[ID[os]]); eux = norme(REF_P[suite]-REF_P[corps])
            vise = norme(p[k, C[suite]]-p[k, C[corps]])
            b = r[k, C[corps]]@mini(nous, eux)@G_R[ID[os]]
            b = mini(b@G_R[ID[os]].T@nous, vise)@b
            G[k, ID[os]] = b
        for s in ('_l', '_r'):
            avant = G[k, ID['lowerarm'+s]]@G_R[ID['lowerarm'+s]].T
            G[k, ID['hand'+s]] = avant@G_R[ID['hand'+s]]
    # Bassin : milieu des hanches filmées. Le va-et-vient avant-arrière et latéral reste celui du modèle.
    bassin = np.zeros((CLES, 3))
    milieu = (L_P[ID['thigh_l']]+L_P[ID['thigh_r']])/2
    hanche = hanche_cmu*ech
    # Un marin d'aplomb : moins de roulis des hanches que l'étudiant filmé.
    hanche[:, 0] *= .6
    hanche[:, 1] = hanche[:, 1].mean()+a['rebond']*(hanche[:, 1]-hanche[:, 1].mean())
    # Pieds : appuis tirés de l'enregistrement, puis tenus immobiles à la vitesse du jeu.
    u = np.arange(CLES)/CLES
    pieds = {}
    for c, s in (('l', '_l'), ('r', '_r')):
        rot = r[:, C[c+'foot']]
        rep = G_P[ID['foot'+s]]
        # Le pied du mannequin CMU penche au repos : une semelle à plat pendant l'appui sert de zéro.
        tang = np.array([np.arctan2(-(m@[0, 0, 1])[1], (m@[0, 0, 1])[2]) for m in rot])
        cap = np.array([np.arctan2((m@[0, 0, 1])[0], (m@[0, 0, 1])[2]) for m in rot])
        cheville = p[:, C[c+'foot']]*ech
        pieds[s] = dict(tang=tang, cap=cap, cheville=cheville)
    sol = min(np.percentile(pieds[s]['cheville'][:, 1], 12) for s in pieds)
    for s, d in pieds.items():
        d['cheville'][:, 1] += G_P[ID['foot_l']][1]-SEMELLE_Y-sol
        z = d['cheville'][:, 2]
        # Appui : la cheville recule à peu près à la vitesse du sol et reste basse.
        v = (np.roll(z, -1)-np.roll(z, 1))/2*CLES
        bas = d['cheville'][:, 1] < d['cheville'][:, 1].min()+.075
        # Le pied porte aussi tant que les orteils tiennent le sol, talon levé.
        orteils = p[:, C[('l' if s == '_l' else 'r')+'toes']]*ech
        vo = (np.roll(orteils[:, 2], -1)-np.roll(orteils[:, 2], 1))/2*CLES
        appui = (bas & (v < -.55*long*ech)) | ((orteils[:, 1] < np.percentile(orteils[:, 1], 20)+.03) & (vo < -.55*long*ech))
        d['appui'] = appui
        m = np.angle(np.sum(np.exp(2j*np.pi*u)[appui]))/(2*np.pi) % 1
        plat = np.abs(((u-m+.5) % 1)-.5) < .12
        d['zero'] = np.median(d['tang'][plat])
    zero = np.mean([d['zero'] for d in pieds.values()])
    for s, d in pieds.items():
        signe = 1 if s == '_l' else -1
        t = np.clip(d['tang']-zero, np.radians(-22), np.radians(82))
        d['tang'] = t
        # Milieu d'appui, sur le cercle des phases.
        m = np.angle(np.sum(np.exp(2j*np.pi*u)[d['appui']]))/(2*np.pi) % 1
        demi = d['appui'].sum()/CLES/2
        d['milieu'], d['demi'] = m, demi
        print('  pied', s, 'appui %.0f %% du cycle, milieu %.2f' % (200*demi, m), 'pente du pied de %.0f à %.0f°' % (np.degrees(t.min()), np.degrees(t.max())), 'cap moyen %.0f°' % np.degrees(d['cap'].mean()))
        R = np.array([axe([0, 1, 0], np.clip(d['cap'].mean(), -.2, .2))@axe([1, 0, 0], t[k]) for k in range(CLES)])
        rep = G_P[ID['foot'+s]]
        decal = np.zeros((CLES, 3))
        for k in range(CLES):
            pt = np.array([0, SEMELLE_Y-rep[1], (TALON if t[k] < 0 else PLANTE)-rep[2]])
            decal[k] = pt-R[k]@pt
        dec = np.array([((x-m+.5) % 1)-.5 for x in u])
        dans = np.abs(dec) <= demi+.02
        plat = d['cheville']-decal
        cx = plat[dans, 0].mean(); cz = np.mean((plat[dans, 2]+a['foulee']*dec[dans]))
        tenu = np.stack([np.full(CLES, cx), np.full(CLES, rep[1]-SEMELLE_Y), cz-a['foulee']*dec], 1)
        reste = tenu-plat
        # Hors appui, revenir à la trajectoire filmée puis au prochain appui, sans à-coup.
        vol = 1-2*demi
        poids = np.zeros((CLES, 2))
        cible = plat.copy()
        for k in range(CLES):
            if dans[k]: cible[k] = tenu[k]; continue
            x = ((dec[k]-demi) % 1)/vol      # 0 au décollage, 1 à la pose
            e0 = tenu_a(cz, cx, rep, a, demi)-interp(plat, m+demi); e1 = tenu_a(cz, cx, rep, a, -demi)-interp(plat, m-demi)
            h = x*x*(3-2*x)
            cible[k] = plat[k]+e0*(1-h)+e1*h
        for k in range(CLES):
            pts = [R[k]@np.array([0, SEMELLE_Y-rep[1], q-rep[2]]) for q in (TALON, PLANTE, .20)]
            haut = cible[k]+decal[k]
            manque = -(min(q[1] for q in pts[:2])+haut[1])
            if not dans[k] and manque > -.012:   # le pied passe au-dessus du sol
                haut[1] += manque+.012
            cible[k] = haut
        d['cible'], d['R'] = lisser_vol(cible, dans), R
    # Hauteur : jamais de jambe étirée au-delà de sa longueur.
    l1, l2 = np.linalg.norm(L_P[ID['calf_l']]), np.linalg.norm(L_P[ID['foot_l']])
    for k in range(CLES): bassin[k] = hanche[k]-G[k, ID['pelvis']]@milieu
    exces = 9.
    for s, d in pieds.items():
        h = bassin+np.einsum('kij,j->ki', G[:, ID['pelvis']], L_P[ID['thigh'+s]])
        for k in range(CLES):
            if np.abs(((u[k]-d['milieu']+.5) % 1)-.5) > .6*d['demi']: continue
            v = h[k]-d['cible'][k]; plan = np.hypot(v[0], v[2])
            exces = min(exces, np.sqrt(max(0., (.995*(l1+l2))**2-plan**2))-v[1])
    print('  bassin remonté de %.1f cm, balancement %.1f cm de côté, %.1f cm de haut, hanches à %.3f m (repos %.3f)' % (min(a['remonter'], exces)*100, np.ptp(bassin[:, 0])*100, np.ptp(bassin[:, 1])*100, hanche[:, 1].mean(), G_P[ID['thigh_l']][1]))
    bassin[:, 1] += max(a.get('tendre', -1.), min(a['remonter'], exces))
    for s, d in pieds.items():
        for k in range(CLES):
            h = bassin[k]+G[k, ID['pelvis']]@L_P[ID['thigh'+s]]
            v = d['cible'][k]-h; dist = min(np.linalg.norm(v), .998*(l1+l2)); w = norme(v)
            if np.linalg.norm(v) > dist: d['cible'][k] = h+w*dist
            g = h+G[k, ID['thigh'+s]]@G_R[ID['thigh'+s]].T@(G_P[ID['calf'+s]]-G_P[ID['thigh'+s]])
            pli = norme((g-h)-((g-h)@w)*w+np.array([0, 0, .02])-.02*w[2]*w)
            av = (l1*l1-l2*l2+dist*dist)/(2*dist); genou = h+w*av+pli*np.sqrt(max(0, l1*l1-av*av))
            for os, vers in (('thigh'+s, genou-h), ('calf'+s, d['cible'][k]-genou)):
                b = G[k, ID[os]]; act = b@L_P[ID['calf'+s if os[0] == 't' else 'foot'+s]]
                G[k, ID[os]] = mini(act, vers)@b
            G[k, ID['foot'+s]] = d['R'][k]@G_R[ID['foot'+s]]
            # Les orteils restent à plat tant que la plante porte.
            pousse = max(0., d['tang'][k]) if np.abs(((u[k]-d['milieu']+.5) % 1)-.5) <= d['demi']+.06 else .3*max(0., d['tang'][k])
            G[k, ID['ball'+s]] = axe(d['R'][k][:, 0], -min(pousse, .75))@d['R'][k]@G_R[ID['ball'+s]]
    pistes = {n: [] for n in NOMS}
    for k in range(CLES):
        M = {}
        for i, n in enumerate(NOMS):
            q = PARENT[i]
            if n == 'Root': M[i] = G_R[i]
            elif n in SEGMENTS or n in ('pelvis', 'spine_01', 'spine_02', 'spine_03', 'neck_01', 'head') or n[:-2] in ('clavicle', 'hand', 'foot', 'ball'): M[i] = G[k, i]
            else:
                M[i] = M[q]@DOIGTS.get(n, L_R[i])
                if n[:-5] in PLI:   # mains à demi fermées
                    main = G[k, ID['hand'+n[-2:]]]@G_R[ID['hand'+n[-2:]]].T
                    pli = np.radians(PLI[n[:-5]]*(.62, 1., .7)[int(n[-3])-1]*a['poing'])
                    M[i] = axe(main@[0, 0, -1. if n.endswith('_l') else 1.], pli)@M[i]
            loc = M[i] if q < 0 else M[q].T@M[i]
            pistes[n].append(quat(projeter(loc)).tolist())
    local = [(G_R[0].T@(b-G_P[0])).tolist() for b in bassin]
    return dict(foulee=a['foulee'], rotations=pistes, bassin=local, appuis={s: [d['milieu'], d['demi']] for s, d in pieds.items()})

def interp(x, ph):
    t = (ph % 1)*CLES; i = int(t) % CLES
    return x[i]*(1-t % 1)+x[(i+1) % CLES]*(t % 1)

def tenu_a(cz, cx, rep, a, dec):
    return np.array([cx, rep[1]-SEMELLE_Y, cz-a['foulee']*dec])

def lisser_vol(x, dans):
    y = x.copy()
    for _ in range(2):
        z = (np.roll(y, 1, 0)+2*y+np.roll(y, -1, 0))/4
        y[~dans] = z[~dans]
    return y

json.dump({n: fabriquer(n, a) for n, a in ALLURES.items()}, open(SORTIE, 'w'))
