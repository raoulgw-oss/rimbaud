"""Cheveux et sourcils sculptés : mèches tracées sur la photo puis posées sur le crâne, et un sens du poil pour tout le reste."""
from chemins import *
from contour import *; from mathutils.bvhtree import BVHTree; from mathutils import Vector
rng=np.random.default_rng(1871)
MECHES=[]; BRINS=[]   # lignes relevées au passage, pour la version du jeu : (genre, ligne, normales, largeur, épaisseur, touffe)
class Crane:
    def __init__(s,X,P):
        q=quads_visibles(P); s.X=X; s.q=q; s.n=normales(X,P['q']); s.b=BVHTree.FromPolygons([tuple(v) for v in X],[tuple(map(int,a)) for a in q]); s.oreille=KD(X[ear_(P)>.6]); u=np.unique(q); s.kd=KD(X[u]); s.u=u
        w,R,t=charger(); s.R,s.t=R,t; s.C=-(R.T@t)*1000; s.c=np.array([0,1585.,35.])
    def pres(s,p):
        a,n,_,d=s.b.find_nearest(Vector(p)); a=np.array(a); k=s.u[s.kd.query(a,k=6)[1]]; n=s.n[k].mean(0); n/=np.linalg.norm(n); return a,n,float((p-a)@n)
    def rayon(s,u,v,h):
        """Point du rayon de la photo situé à la hauteur h au-dessus de la peau (ou au plus près si le rayon passe à côté)."""
        d=s.R.T@np.array([(u-332)/4840,(v-437)/4840,1.]); d/=np.linalg.norm(d); D0=(s.c-s.C)@d; best=None
        for a in np.arange(D0-125,D0+20,1.5):
            p=s.C+d*a; _,_,e=s.pres(p)
            if best is None or abs(e-h)<best[0]: best=(abs(e-h),p)
            if e<=h: break
        return best[1]
    def boule(s,az,el,h):
        a,e=np.radians(az),np.radians(el); d=np.array([np.sin(a)*np.cos(e),np.sin(e),np.cos(a)*np.cos(e)]); r=s.b.ray_cast(Vector(s.c+d*300),Vector(-d)); p=np.array(r[0]); _,n,_=s.pres(p); return p+n*h
def souple(P_,m=14):
    P_=np.asarray(P_,float); t=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P_,axis=0),axis=1))]; return np.stack([Pc(t,P_[:,k])(np.linspace(0,t[-1],m)) for k in range(3)],1)
def lisser_ligne(L,n=6):
    """Enlève les coudes sans déplacer les bouts."""
    L=np.array(L)
    for _ in range(n): L[1:-1]+=.5*((L[:-2]+L[2:])/2-L[1:-1])
    return L
def meche(L,N_,larg,ep,cols=12,brins=3,pointe=.12,rac=.55,tors=0.):
    """Mèche pleine : L ligne, N_ normales, largeur, épaisseur ; brins = sillons sur le dessus."""
    m=len(L); T=np.gradient(L,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); S=np.cross(T,N_); S/=np.linalg.norm(S,axis=1,keepdims=True); U=np.cross(S,T); u=np.linspace(0,1,m)
    if tors: a=tors*u; S,U=S*np.cos(a)[:,None]+U*np.sin(a)[:,None],U*np.cos(a)[:,None]-S*np.sin(a)[:,None]
    w=larg*np.where(u<.3,rac+(1-rac)*lisse(0,.3,u),1-(1-pointe)*lisse(.45,1.,u)**1.3); f=2*np.pi*np.arange(cols)/cols; V=[]; ph=rng.uniform(0,6.28)
    x=np.cos(f); y=np.sin(f); rid=1+.22*np.cos(brins*np.pi*x+ph)*(y>0)
    for i in range(m): V.append(L[i]+S[i]*(x*w[i]/2)[:,None]+U[i]*(y*rid*ep*(w[i]/larg)**.8/2)[:,None])
    V=np.concatenate(V); F=[[i*cols+k,i*cols+(k+1)%cols,(i+1)*cols+(k+1)%cols,(i+1)*cols+k] for i in range(m-1) for k in range(cols)]; a=len(V); V=np.r_[V,[L[0],L[-1]]]
    F+=[[(k+1)%cols,k,a,a] for k in range(cols)]+[[(m-1)*cols+k,(m-1)*cols+(k+1)%cols,a+1,a+1] for k in range(cols)]; return V,F
# mèches relevées sur la photo : points (pixels de la photo), hauteurs au-dessus de la peau (mm), largeur
PHOTO=[
 # bande claire du dessus, puis bande sombre, jusqu'à la pointe de gauche
 ([(396,103),(365,92),(330,88),(285,95),(235,114),(188,129),(136,139)],[3,17,25,29,31,34,40],9),
 ([(408,114),(380,107),(342,104),(300,110),(252,123),(202,138),(154,147)],[3,15,23,27,28,31,35],10),
 ([(418,124),(392,124),(355,128),(310,131),(262,140),(215,149),(180,158)],[3,12,17,19,19,20,23],10),
 ([(424,136),(394,140),(355,143),(312,143),(268,149),(222,158),(185,172)],[2,5,6.5,7,7.5,9,12],10),
 ([(422,147),(388,156),(350,158),(312,155),(270,160),(228,170),(190,188)],[2,4.5,6,6.5,7,8.5,11],10),
 ([(416,156),(382,167),(348,171),(312,168),(275,172),(235,183),(198,204)],[2,5,7,8,9,10,13],9),
 ([(408,158),(378,168),(350,174),(318,175),(284,178),(246,189),(210,214)],[1.5,6,9,11,12,12.5,14],8),
 ([(396,162),(364,172),(336,179),(306,185),(270,193),(234,206),(208,236)],[1,5,7.5,9,9.5,10,10],7),
 ([(340,169),(312,179),(282,189),(250,199),(221,218),(203,250),(199,290)],[1,4,5,6,6.5,7,6],7),
 # tempe et côté à sa droite
 ([(262,170),(228,180),(197,196),(173,222),(162,256),(165,294),(177,332)],[6,12,17,21,23,19,12],10),
 ([(250,182),(220,196),(198,220),(186,252),(183,288),(188,322),(192,362)],[5,9,13,15,14,10,5],9),
 ([(238,196),(214,214),(200,240),(194,272),(192,306),(194,340),(197,378)],[3,7,10,11,9,6,2.5],8),
 ([(236,160),(196,170),(166,190),(151,222),(146,255),(154,292),(168,326)],[9,18,24,28,29,25,17],10),
 ([(205,178),(178,192),(160,206),(146,222)],[14,20,25,30],5),
 # épis du dessus
 ([(408,122),(400,100),(393,78),(382,52)],[2,9,17,28],8), ([(400,118),(385,98),(370,80),(352,66)],[2,8,15,22],8), ([(416,122),(415,102),(416,84),(420,67)],[2,8,15,24],7),
 ([(424,124),(434,104),(446,92),(466,84)],[2,9,16,25],8), ([(428,130),(446,116),(462,106),(478,104)],[2,8,13,20],7), ([(392,120),(368,104),(335,86),(296,72)],[3,11,18,24],8), ([(380,122),(345,106),(300,90),(252,84)],[4,12,19,26],8), ([(360,122),(318,108),(272,102),(236,102)],[6,14,19,25],8),
 ([(434,136),(454,130),(474,128),(494,128)],[2,7,11,17],6), ([(396,116),(380,92),(376,70),(368,58)],[3,11,19,25],6), ([(422,120),(428,98),(434,82),(442,74)],[3,11,19,26],6),
 ([(404,112),(388,88),(384,66),(396,48)],[3,13,23,33],7), ([(410,116),(404,92),(408,72),(402,56)],[3,13,22,30],6), ([(372,104),(350,84),(322,66),(300,56)],[4,14,23,31],7), ([(366,112),(330,92),(290,76),(262,64)],[5,15,23,31],7), ([(350,110),(300,94),(256,86),(224,92)],[6,16,24,29],7), ([(330,110),(280,104),(232,112),(196,122)],[8,17,23,30],8), ([(432,126),(452,108),(468,92),(480,78)],[2,10,18,27],6), ([(436,138),(462,140),(486,140),(506,132)],[2,8,14,22],6), ([(300,108),(262,96),(236,82),(214,80)],[10,19,27,34],6),
 # touffe de l'arrière, qui dépasse au-dessus du front
 ([(356,102),(334,82),(306,58),(282,40)],[8,19,31,42],10), ([(342,106),(310,82),(274,60),(244,50)],[10,22,34,42],10), ([(364,98),(350,74),(332,50),(316,31)],[8,20,32,43],10), ([(384,104),(384,80),(380,60),(374,46)],[5,15,25,34],9), ([(398,112),(412,90),(424,72),(440,62)],[4,14,23,31],9), ([(412,116),(432,98),(452,84),(470,78)],[3,12,20,28],9),
 # à sa gauche : raie, mèches claires puis touffe qui se relève
 ([(412,108),(440,120),(470,137),(497,154),(520,158)],[2,9,14,19,24],8), ([(478,176),(494,170),(510,157),(526,139)],[5,12,20,29],8), ([(484,184),(502,180),(518,168),(531,152)],[5,12,19,26],8), ([(419,120),(446,138),(474,158),(502,176),(526,186),(539,196)],[2,7,12,17,21,22],8), ([(425,131),(450,152),(476,176),(504,198),(528,206),(538,200)],[2,6,10,14,18,21],8),
 ([(434,150),(470,178),(502,210),(522,240),(535,272),(540,310)],[2,6,12,17,20,20],10), ([(438,157),(474,192),(500,230),(512,262),(518,292),(520,318)],[2,4.5,8,11,12,11],9), ([(472,190),(491,214),(503,244),(510,276),(513,304),(513,322)],[1.5,4,6,8,8,6],8),
 ([(481,204),(492,230),(498,260),(501,292),(500,320),(497,350)],[1,3.5,5,5.5,4.5,2],7), ([(485,214),(489,240),(492,268),(493,296),(493,324),(492,352)],[.6,2.2,3,3.2,3,1.2],6), ([(430,142),(466,166),(506,194),(534,226),(547,262),(548,304)],[2,8,15,21,25,24],10),
]
def interieur(poly,p):
    x,y=p; r=False; n=len(poly)
    for i in range(n):
        (a,b),(c,d)=poly[i],poly[i-1]
        if (b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a: r=not r
    return r
FRONT=[(197,392),(203,330),(205,290),(207,255),(226,228),(246,212),(272,204),(302,197),(326,187),(350,181),(385,173),(410,162),(432,158),(448,176),(473,198),(490,216),(492,250),(488,300),(486,352),(500,352),(600,352),(600,0),(0,0),(0,392)]
def cuir(C,p,n):
    """Vrai si ce point du crâne porte des cheveux."""
    if p[1]<1452 or (p[2]>92 and p[1]<1590 and abs(p[0])<60): return False
    do,_=C.oreille.query(p)
    if do<7: return False
    v=(C.C-p); v/=np.linalg.norm(v)
    if v@n>.12 and p[2]>60:
        Y=C.R@(p/1000)+C.t; return interieur(FRONT,(4840*Y[0]/Y[2]+332,4840*Y[1]/Y[2]+437))
    # derrière : contour autour de l'oreille, nuque
    if p[2]>58: return p[1]>1535 if p[1]<1560 else True
    yb=np.interp(p[2],[-80,-30,0,20,40,58],[1478,1476,1482,1502,1535,1540]); return p[1]>yb
def coiffer(C,X,P,nb=1000,graine=5):
    global rng; rng=np.random.default_rng(graine); V=[];F=[];o=0; G=[]
    genre=-1; touffe=-1
    def pose(L,N_,larg,ep,**k):
        nonlocal o
        MECHES.append((genre,np.array(L),np.array(N_)[:len(L)],larg,ep,touffe)); a,b=meche(L,N_,larg,ep,**k); V.append(a); F.extend([[i+o for i in f] for f in b]); o+=len(a)
    heros=[]
    for pts,h,l in PHOTO:
        L=souple([C.rayon(u,v,hh) for (u,v),hh in zip(pts,h)],18); heros.append((L,l)); G.append((L,np.interp(np.linspace(0,1,18),np.linspace(0,1,len(h)),h)))
    # arrière : épi de la couronne, tout descend vers la nuque en tournant un peu
    for az in list(range(62,300,14)):
        els=np.array([72,52,30,8,-14,-30]); tour=np.array([0,9,14,16,15,13])*(1 if az<200 else .4); 
        fin=-34 if 110<az<250 else 4; els=np.interp(np.linspace(0,1,6),[0,1],[72,fin]); hh=[5,14,18,16,11,5] if 110<az<250 else [4,13,17,18,17,13]
        L=souple([C.boule(az+t,e,h) for t,e,h in zip(tour,els,hh)],18); G.append((L,np.interp(np.linspace(0,1,18),np.linspace(0,1,6),hh)))
    gp=np.concatenate([g[0] for g in G]); gt=np.concatenate([np.gradient(g[0],axis=0) for g in G]); gt/=np.linalg.norm(gt,axis=1,keepdims=True); gh=np.concatenate([g[1] for g in G]); kd=KD(gp)
    def champ(p,larg=7.):
        d,i=kd.query(p,k=48); w=np.exp(-(d/(d[0]*.8+larg))**2); w/=w.sum(); return w@gt[i],w@gh[i],d[0]
    C.champ=champ
    # racines réparties sur le cuir chevelu
    u=C.u; pts=X[u]; nn=C.n[u]; g=(pts[:,1]>1452)&(np.abs(pts[:,0])<98); I=rng.permutation(np.flatnonzero(g)); prises=[]; kr=[]
    for i in I:
        p=pts[i]
        if kr and np.min(((np.array(kr)-p)**2).sum(1))<5.2**2: continue
        if not cuir(C,p,nn[i]): continue
        if p[2]>55 and p[1]>1560 and not all(cuir(C,C.pres(p+np.array(e_))[0],nn[i]) for e_ in ((0,-6,0),(5,0,3),(-5,0,3))): continue
        kr.append(p); prises.append(i)
        if len(kr)>=nb: break
    print('racines',len(kr))
    raie=np.concatenate([souple([C.rayon(u,v,0) for u,v in ((438,160),(426,132),(410,104))],10),souple([C.rayon(410,104,0),C.boule(18,78,0),C.boule(150,80,0)],10)]); kraie=KD(raie)
    def chemin(p0,lg,kh,biais,onde,amp,leve,m=14):
        L=[];Ns=[];p=p0; pas=lg/(m-1)
        for k in range(m):
            a,n,_=C.pres(p); dr=kraie.query(a)[0]; t,h,_d=champ(a+n*6,7+12*lisse(14,45,dr)); t=t-n*(t@n)*.75; t/=np.linalg.norm(t); s=np.cross(n,t); u_=k/(m-1); t=t+s*(biais*np.sin(k/m*3.0)+amp*np.sin(onde+k*.5))
            h=h*(1-.34*lisse(1640,1665,a[1])*lisse(-45,-15,a[2])); hc=-1.0+(h*kh*(1+.10*np.sin(onde+u_*3))+1.)*lisse(0,.40,u_)+leve*lisse(.45,1,u_)**1.5; L.append(a+n*hc); Ns.append(n); p=a+t*pas
        return np.array(L),np.array(Ns)
    K=np.array(kr)
    for couche,(kh,lg,nt,garde) in enumerate(((.50,40,150,1.),(.86,56,64,.66),(1.10,64,38,.44))):
        genre=couche; ch=K[rng.permutation(len(K))[:nt]]; tk=KD(ch); T_=[]
        for c0 in ch:
            haut=lisse(1628,1662,c0[1])*lisse(-60,0,c0[2]); nuq=lisse(10,-30,c0[2])*(1-haut); T_.append((rng.normal(0,(.24,.30,.36)[couche])*(.45+1.75*haut)*(1-.45*nuq),rng.uniform(0,6.28),rng.uniform(.08,.34)*(1+.8*haut),(rng.gamma(1.5,1.6) if couche else 0)*(1+1.5*haut),lg*rng.uniform(.85,1.25)*(1+.22*nuq)))
        ax_=[chemin(c0,t[4],kh,*t[:4]) for c0,t in zip(ch,T_)]
        for i in prises:
            if rng.random()>garde: continue
            p0=pts[i]+rng.normal(size=3)*1.2; d,k=tk.query(p0); t=T_[k]; touffe=couche*1000+k; m=14; L,Ns=chemin(p0,t[4]*rng.uniform(.8,1.1),kh,t[0]+rng.normal(0,.05),t[1]+rng.normal(0,.25),t[2],t[3]*rng.uniform(.7,1.2))
            b=(lisse(.15,1.,np.linspace(0,1,m))*np.interp(d,[0,14,26],((.72,.66,.35),(.84,.78,.5),(.90,.84,.6))[couche]))[:,None]; L=L*(1-b)+(ax_[k][0]+rng.normal(size=3)*1.6)*b
            ok=[cuir(C,*C.pres(q)[:2]) for q in L[::3]]
            if not ok[0]: continue
            bad=[k_ for k_,v in enumerate(ok) if not v]
            if bad: f=max(.35,(bad[0]*3-1)/(m-1))*rng.uniform(.8,1.12); L=souple(L[:max(4,min(m,int(f*(m-1))+1))],m)
            L=lisser_ligne(L); pose(L,Ns,rng.uniform(4.6,9.)*(1.15,.95,.8)[couche],rng.uniform(2.6,4.),brins=int(rng.integers(4,8)),pointe=.06,cols=18,tors=rng.normal(0,.2))
    genre=3
    for num,(L,l) in enumerate(heros):
        touffe=3000+num
        epi=L[len(L)//2,1]>1640 and L[-1,1]>L[0,1]   # touffe dressée : deux fois plus de mèches
        for dec in ((0,0,0),(1,-1.5,.6),(-1,-1.5,-.6),(.5,1.2,2.2),(-.5,1.0,-2.2),(.5,1.6,-3.0))+(((.8,.4,1.4),(-.8,.3,-1.4),(.3,-1.2,2.6),(-.3,-1.0,-2.6),(.9,-.6,-1.8),(-.9,.8,1.8)) if epi else ()):
            N_=np.array([C.pres(q)[1] for q in L]); T=np.gradient(L,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); S=np.cross(T,N_); f=np.linspace(0,1,len(L))[:,None]; bat=float(lisse(1615,1650,L[len(L)//2,1])); L2=L+S*dec[0]*l*.5*(1-.35*f)+(S*rng.normal(0,5.5)+N_*rng.gamma(1.6,2.2))*bat*lisse(.25,1,f)**1.3+N_*dec[1]*(1-f*.4)+S*dec[2]*3.0*f**2+S*(rng.uniform(1.2,5.2)*np.sin(rng.uniform(0,6.28)+f*rng.uniform(3,6.5)))*f**.6+N_*(rng.uniform(-1.4,4.6)*np.sin(f*np.pi*rng.uniform(.6,1.4))+rng.gamma(1.2,.7)*lisse(.55,1,f)**1.5*(1 if L[0,1]>1610 else .3))
            if bat>.5 and L[-1,1]>L[0,1]: L2[:,1]=L[0,1]+(L2[:,1]-L[0,1])*rng.uniform(.70,1.10); ph=rng.uniform(0,6.28); L2=L2+np.array([rng.normal(0,14.),-1.5,rng.uniform(-54,-12)])*(1-.35*f)+(S*(rng.normal(0,4.5)+3.2*np.sin(ph+f*3.6))+np.array([0,-1.,0])*rng.gamma(2.,2.2)*f)*f**1.6
            elif L[0,1]>1590: L2=L2+S*(rng.normal(0,4.2)*f**1.3+rng.normal(0,3.6))+N_*rng.gamma(1.5,1.5)*np.sin(f*np.pi*.9)+np.array([0,0,-1.])*min(46,rng.gamma(1.7,10.))*(1-f)**1.2   # mèches croisées, raie moins droite
            pied=C.pres(L2[0])[0]; L2=L2+(pied-L2[0])*(1-f)**2   # la racine revient sur la peau
            if dec[0]: L2=souple(L2[int(len(L)*rng.uniform(0,.12)):int(len(L)*rng.uniform(.62,1.))],18)
            N2=np.array([C.pres(q)[1] for q in L2]); pose(L2,N2,l*(.95 if not dec[0] else .8 if abs(dec[0])==1 else .42),l*(.42 if abs(dec[0])!=.5 else .26),brins=6,cols=18,pointe=.08,rac=.6,tors=rng.normal(0,.2))
    return np.concatenate(V),np.array(F)
def sourcils(C,graine=3):
    """Brins courts couchés, serrés à la tête, clairsemés vers la tempe."""
    global rng; rng=np.random.default_rng(graine); V=[];F=[];o=0
    ax={1:[(15.5,1568.2),(18.5,1569.0),(24,1569.9),(31,1570.0),(39,1568.8),(47,1566.0),(53.5,1562.2)],-1:[(15.2,1566.4),(18,1567.8),(22.5,1569.0),(29.5,1569.8),(38,1570.0),(46,1569.4),(52,1567.8),(57,1565.2)]}
    for s in (1,-1):
        A=np.array(ax[s]); t=np.r_[0,np.cumsum(np.linalg.norm(np.diff(A,axis=0),axis=1))]; fx,fy=Pc(t,A[:,0]),Pc(t,A[:,1]); T=t[-1]
        for k in range(190 if s<0 else 220):
            u=(rng.beta(1.05,1.25) if s<0 else rng.beta(1.0,1.75)); e=np.interp(u,[0,.15,.6,1],[2.6,3.3,2.6,1.1]); y0=np.clip(rng.normal(0,.66),-1.7,1.7)*e; x,y=fx(u*T),fy(u*T)+y0; dx,dy=fx(u*T,1),fy(u*T,1)
            a0=np.arctan2(dy,dx); ang=a0+np.interp(u,[0,.12,.4,1],[1.0,.62,.24,.05])*(1 if y0<0 else .35)+rng.normal(0,.10)-(.25 if y0>0 and u>.3 else 0); lg=np.interp(u,[0,.3,1],[6.5,9,7])*rng.uniform(.8,1.15); L=[]; N_=[]
            for j in range(6):
                r=j/5*lg; an=ang+(a0-ang)*.7*j/5; X_=x+np.cos(an)*r; Y_=y+np.sin(an)*r; q=C.b.ray_cast(Vector((s*X_,Y_,300)),Vector((0,0,-1))); p=np.array(q[0]); _,n,_=C.pres(p); L.append(p+n*(-.22+.62*np.sin(np.pi*min(1,(j+.4)/5.8))**.8)); N_.append(n)
            BRINS.append((s,souple(L,7),np.r_[N_,[N_[-1]]],u)); a,b=meche(souple(L,7),np.r_[N_,[N_[-1]]],rng.uniform(.5,.85),.55,cols=6,brins=1,pointe=.1,rac=.5); V.append(a); F.extend([[i+o for i in f] for f in b]); o+=len(a)
    return np.concatenate(V),np.array(F)
if __name__=='__main__':
    from nue import *
    P,X=(preparer(),np.load(ranger('tete_finale.npz'))['X']) if os.environ.get('VITE') else tout(.8); np.savez(ranger('tete_finale.npz'),X=X); C=Crane(X,P); Vc,Fc=coiffer(C,X,P); Vs,Fs=sourcils(C); np.savez(ranger('cheveux.npz'),Vc=Vc,Fc=Fc,Vs=Vs,Fs=Fs); print('cheveux',len(Vc),len(Fc),'sourcils',len(Vs))
