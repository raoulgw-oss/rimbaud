"""La tête de Rimbaud : tête commune réglée sur la photo de Carjat, puis sculptée. age : 0 = la photo (17 ans), 1 = nettement mûri."""
from chemins import *
from formes import *; import compare as CP
NEZ=[(1500,152.9),(1504,156.0),(1508,159.5),(1512,162.5),(1515.5,164.2),(1519.5,164.8),(1523.5,163.6),(1528,160.4),(1533.5,155.4),(1541,149.7),(1547,145.5),(1553,143.5),(1560,143.7),(1569,146.2)]
# profil du nez : 0 = premier buste, 1 = retouche de Gwendal (plus long, pointe relevée, base fine), 1.5 = plus marqué
NEZ1=[(1500.5,150.4),(1504,151.6),(1507,155.4),(1510,159.6),(1513.5,163.4),(1517,166.2),(1521,167.7),(1525,166.9),(1529,163.6),(1534,157.9),(1541,151.0),(1547,146.2),(1553,143.8),(1560,143.7),(1569,146.2)]
CRAN=float(os.environ.get('NEZ','1'))
def ligne_nez(k):
    a,b=np.array(NEZ),np.array(NEZ1); y=b[:,0]; za=np.interp(y,a[:,0],a[:,1]); za=np.where(y<=1569,Pc(a[:,0],a[:,1])(np.clip(y,1500,1569)),za); return [(u,v) for u,v in zip(y,za+k*(b[:,1]-za))]
def base_du_nez(X,P,q,k):
    """Dessous du nez et peau de la lèvre du haut : moins d'épaisseur en avant, ailes détachées, courbe légère jusqu'au bord rouge."""
    r,_=P['bouche']; x,y,z=X.T; dev=lisse(112,126,z)
    # la lèvre n'est plus une colonne sous le nez : un seul arrondi large, qui tourne autour des dents et rejoint les joues
    X=X.copy(); f=(z>134)&(P['Lin']@np.isin(np.arange(N),dedans(P)).astype(float)<.01)&(P['cup']<.01)&(r>6.2)&(y>1478)&(y<1512)&(np.abs(x)<45)&P['use']; I=np.flatnonzero(f); a=np.abs(x[I]); yi=y[I]
    m=[(1480,155.2),(1484,155.1),(1487,154.3),(1490,153.0),(1494,151.9),(1499,151.2),(1504,151.3),(1510,152)]; zc=Pc(*np.array(m).T)(yi)-1.3*max(k-1,0)*np.exp(-((yi-1499)/7)**2)
    bord=np.array([[v,np.median(z[f&(np.abs(np.abs(x)-29)<2.2)&(np.abs(y-v)<2.2)])] for v in np.arange(1480,1511,3.)]); z9=np.interp(yi,bord[:,0],bord[:,1])
    zt=zc-(zc-z9)*(a/29)**2.05; w=lisse(1481,1488,yi)*lisse(1506,1500,yi)*lisse(33,25,a)*lisse(6.2,8.5,np.where(r[I]<50,r[I],50)); X[I,2]+=min(k,1)*w*(zt-z[I])
    # la lèvre rouge suit d'un rien, pour que le bord reste continu
    g=np.interp(X[:,1],[1463,1470,1478,1485,1490],[0,.2,.55,.9,.9])*np.where(r<=8.5,1-lisse(6.2,8.5,r),0)*np.exp(-(X[:,0]/14)**4); X[:,2]-=min(k,1)*g
    X=lisser(X,P,dev*np.exp(-((X[:,1]-1493)/9)**4)*lisse(34,24,np.abs(X[:,0]))*lisse(6.2,7.5,np.where(r<50,r,50))*(X[:,1]>1480),14)
    # gouttière sous le nez, à peine creusée, et l'aile garde un bord rond
    X=ligne(X,q,[(0,1500.5),(0,1494),(0,1489)],2.8,-.22,sym=False,bouts=.35); X=ligne(X,q,[(3.4,1500.5),(4.2,1494),(5.6,1488.6)],2.2,.15,bouts=.35)
    X=ligne(X,q,[(17.8,1507.5),(16.6,1503.6),(13.0,1501.6),(8.6,1502.0)],1.7,-.8*k,bouts=.3); X=gonfler(X,q,(14.2,1506.5,147),(3.4,2.8,6),.8*k)
    return X
def devant(X,x,y):
    i=np.argsort((X[:,0]-x)**2+(X[:,1]-y)**2)[:14]; return X[i,2].max()
def crane_et_cou(P,X,age):
    ear=P['Lin']@D['zone_ears'][:N].astype(float); x,y,z=X.T; d,_=KD(X[ear>.5]).query(X)
    # plis des tempes effacés, sans rétrécir
    m=lisse(44,60,np.abs(x))*lisse(1488,1515,y)*lisse(-60,-20,z)*(1-lisse(108,124,z))*lisse(3,14,d)*(1-lisse(1625,1650,y)); X=lisser(X,P,m,60,-.615)
    e=(((np.abs(X[:,0])-64)/24)**2+((X[:,1]-1579)/46)**2+((X[:,2]-62)/37)**2); X=fondre(X,P,(e<1)&(d>5)&(np.abs(X[:,0])>25),np.zeros(len(X),bool))
    # crâne : une vraie voûte, pariétaux pleins, passage rond du front au sommet
    b_=np.abs(X[:,1]-1592)<3; b_&=(ear<.01)&P['use']&(np.abs(X[:,0])<95)&(np.abs(X[:,2])<170); xm=np.abs(X[b_,0]).max(); z0,z1=X[b_,2].min(),X[b_,2].max(); print('crâne à 1592 :',xm.round(1),z0.round(1),z1.round(1)); c=np.array([0,1592,(z0+z1)/2]); ra=np.array([xm+2.0,82.5,(z1-z0)/2+1.2]); v=X-c; k=(np.abs(v/ra)**2.12).sum(1)**(1/2.12); T=c+v/np.maximum(k,1e-6)[:,None]; w=lisse(1584,1652,X[:,1])[:,None]; X=X*(1-w)+T*w; X=pousser(X,(66,1612,-2),(34,38,58),(7.5,0,0)); X=pousser(X,(0,1588,-80),(56,62,40),(0,0,-4.0))
    # oreilles : à la taille de la photo (56 mm), lobe compris
    A=P.setdefault('A',laplacien(q_(P),len(X),P['use'])); w=ear.copy()
    for _ in range(140): w=w+.6*(A@w-w)
    w=np.clip(np.maximum(w*1.35,0),0,1); w=np.where(ear>.99,np.maximum(w,lisse(.35,.8,w)),w)
    for s in (1,-1):
        i=(X[:,0]*s>0)&(w>.004); yt=X[i&(ear>.5)][:,1].max(); zc=X[i&(ear>.5)][:,2].mean(); X[i,1]-=(w[i]*(yt-X[i,1]))*.08; b_=lisse(yt-34,yt-52,X[i,1]); X[i,2]+=w[i]*(X[i,2]-(zc-3))*(-.05+.36*b_); X[i,0]-=s*w[i]*4.2*lisse(yt-18,yt-50,X[i,1]); X[i,1]+=w[i]*2.5
    d_,_=KD(X[ear>.6]).query(X); av=np.exp(-(d_/13)**2)*(1-lisse(.25,.8,ear))*lisse(-2,4,X[:,2]-X[ear>.6][:,2].mean()); X=lisser(X,P,av,220)
    # menton : jusqu'au contour de la photo ; mâchoire un peu plus étroite à sa gauche
    x,y,z=X.T; b=lisse(1475,1440,y)*lisse(35,85,z)*(1-.45*lisse(20,62,np.abs(x))); X[:,1]-=4.2*b*lisse(1395,1428,y)
    k=lisse(1500,1470,y)*(1-lisse(1430,1405,y))*lisse(28,52,np.abs(x)); X[:,0]-=np.sign(x)*(1.4+.5*age+1.4*np.tanh(x/12))*k; X[:,0]-=2.3*lisse(20,45,x)*np.exp(-((y-1462)/17)**2)*lisse(1412,1430,y)
    # dessous du menton relevé
    x,y,z=X.T; X[:,1]+=8.5*np.exp(-(x/40)**4)*lisse(1434,1423,y)*lisse(1388,1412,y)*lisse(128,92,z)*lisse(38,58,z)
    # cou plus mince, épaules plus basses
    x,y,z=X.T; k=lisse(1450,1415,y)*(1-lisse(1410,1360,y)*.5); X[:,0]*=1-.07*k; k2=lisse(1440,1385,y); k3=lisse(1450,1402,y); X[:,1]-=24*k3*lisse(46,96,np.abs(x))+6*k2; X[:,0]*=1-.07*lisse(1445,1415,y)*(1-lisse(1400,1375,y)); x,y,z=X.T; X[:,0]*=1-.15*np.exp(-((y-1396)/15)**2)*lisse(-8,30,z)*lisse(20,40,np.abs(x)); return X
def sculpter(P,age=.55,nez=None):
    nez=CRAN if nez is None else nez; NEZ=ligne_nez(nez); q=P['q']; X=crane_et_cou(P,P['X'].copy(),age)
    # arcade : la barre horizontale de la tête commune est fondue avant de dessiner les deux sourcils
    x,y,z=X.T; m=np.exp(-((y-1571)/11)**2)*lisse(66,48,np.abs(x))*(z>95); X=lisser(X,P,m,150); X=pousser(X,(0,1571,150),(15,12,20),(0,0,.7))
    ha=np.array([(16.8,50.1),(20,52.2),(25,54.3),(30,55.2),(34.5,55.2),(39,54.1),(43,52.0),(47.4,49.3)]); bas=np.array([(16.8,50.1),(20.5,49.4),(26,49.0),(32,48.7),(38,48.3),(43,48.4),(47.4,49.3)])
    pli=np.array([(15.2,51.9),(20,56.2),(25,58.9),(31,60.2),(36,59.9),(42,57.3),(47.8,53.0),(52.4,48.9)])
    X=poser_yeux(dict(P,X=X),HAUT=ha,BAS=bas,PLI=pli,levre=2.5); X=fondre_oeil(X,P)
    f=22.9/26.4; e=lambda A:[(a*f,b) for a,b in A]
    ou=[(0,69.0),(6,69.2),(11.5,70.7),(16.5,73.6),(19.8,75.5),(22.9,76.9)]; arc=[(0,84.9),(2.8,85.8),(6.2,87.1),(10,86.0),(16,82.6),(22,79.3),(26.4,77.15)]
    X=poser_bouche(X,P,FENTE=e(FENTE),ARC=e(arc),OURLET=ou,zb=151.7,arche=10.8,hautz=(-3.5,-1.9,.9,2.6,3.9,4.7,5.0,4.0),basz=(-3.5,-1.9,1.5,3.2,3.4,2.7,.5,-1.6)); X=fondre_bouche(X,P)
    # nez : bout rond et large, ailes bombées, narines
    X=pousser(X,(0,1508,156),(17,9,16),(0,4.2,0)); X=pousser(X,(6.5,1518,160),(5.5,6,7),(2.4,.3,.9)); X=pousser(X,(0,1500,154),(8,5,7),(0,0,-1.2)); X=pousser(X,(0,1504,158),(6,5,8),(0,1.0,0))
    lar=(1000+np.array([495,503,512,530,555]),[8,9,12.5,11,9]); X=profil(X,P,NEZ,lar); w=np.exp(-(X[:,0]/10)**2-((X[:,1]-1517)/8)**2)*(X[:,2]>153); X=lisser(X,P,w,45); X=profil(X,P,NEZ,lar)
    X=gonfler(X,q,(13.6,1509,150),(4.6,5.2,7),2.7); X=ligne(X,q,[(12.4,1517),(15.8,1515.5),(18.0,1511.5),(18.2,1506.5),(16.4,1503)],2.1,-1.15,bouts=.3); X=ligne(X,q,[(9.6,1516.5),(9.9,1512),(9.0,1507.5)],2.0,-.35,bouts=.35)
    X=gonfler(X,q,(7.5,1508.4,155),(3.9,2.9,5.6),-4.8)
    # philtrum, coins de la bouche, sous-lèvre, menton
    X=ligne(X,q,[(0,1497),(0,1491),(0,1488)],2.8,-.26,sym=False,bouts=.3); X=ligne(X,q,[(3.6,1495),(4.2,1491),(5.6,1488.2)],2.1,.14,bouts=.35)
    X=gonfler(X,q,(29.5,1475,137),(6,8,9),.6); X=gonfler(X,q,(0,1460.5,146),(14,5.5,9),-.15); X=gonfler(X,q,(6.8,1472.6,150),(5.2,3.0,7),.6); X=pousser(X,(24.5,1477,138),(5,5,9),(0,-.8,0)); X=gonfler(X,q,(7,1446,146),(11,10,13),1.5); X=gonfler(X,q,(24,1441,132),(8,9,12),-.3)
    # joues : pleines sous l'œil, pommette, creux dessous, sillon à peine ouvert
    X=gonfler(X,q,(33,1522,130),(13,13,18),3.0-.3*age); X=gonfler(X,q,(27,1496,138),(8,15,14),1.7); X=gonfler(X,q,(46,1531,119),(13,10,17),2.5+.8*age); X=gonfler(X,q,(33,1470,128),(9,12,14),1.4); X=gonfler(X,q,(49,1498,104),(14,17,24),1.6-.3*age); X=gonfler(X,q,(40,1484,116),(13,15,20),2.0-.3*age)
    X=ligne(X,q,[(19.5,1508),(24,1500),(28.5,1490),(30.5,1482)],4.6,[-.40-.1*age,-.15-.1*age,0,0],bouts=.3); X=gonfler(X,q,(22.5,1520,136),(6.5,18,13),2.4); X=gonfler(X,q,(24.5,1500,136),(7,15,13),1.9); w=np.exp(-((np.abs(X[:,0])-23)/5.5)**2-((X[:,1]-1522)/15)**2)*(X[:,2]>105); X=lisser(X,P,w,60)
    X=ligne(X,q,[(18,1544.5),(23,1539.5),(30,1536.5)],4.2,-.15-.2*age,bouts=.35)
    # sourcils : deux arcs séparés, la tête interne descend vers le nez
    X=ligne(X,q,[(13.5,1564.5),(18,1567.2),(24,1569.2),(33,1569.8),(44,1568.4),(55,1563.2)],4.6,[.8,1.5,1.8,1.7,1.3,.5],bouts=.3)
    X=gonfler(X,q,(23,1561.5,138),(9,4.5,9),.8); X=gonfler(X,q,(40,1561.2,134),(11,4.5,9),1.3)
    X=gonfler(X,q,(24,1569,140),(18,7,18),1.0); X=gonfler(X,q,(47,1563.5,124),(9,5.5,14),1.0)
    X=pousser(X,(17.5,1559.5,136),(7,6.5,10),(0,0,.7))
    # front et tempes
    X=gonfler(X,q,(24,1604,140),(19,16,30),1.0); X=gonfler(X,q,(0,1588,146),(12,10,14),-.4); X=gonfler(X,q,(61,1574,96),(12,19,22),-1.6-.5*age)
    # bord et angle de la mâchoire
    X=ligne(X,q,[(62,1478,48),(60,1462,58),(52,1447,82),(39,1436,104),(24,1429,122)],6.5,[.6,1.5,1.4,1.1,.6],bouts=.3); X=gonfler(X,q,(59,1461,58),(11,13,15),2.2); X=gonfler(X,q,(54,1468,88),(10,12,17),-.15)
    # cou : sterno-mastoïdiens, larynx, creux du sternum
    X=ligne(X,q,[(60,1470,24),(52,1440,40),(36,1408,66),(13,1378,94)],6.5,[4.5,6.5,7.5,6.0],bouts=.2); X=gonfler(X,q,(0,1404,devant(X,0,1404)),(8,9,14),4.6); X=gonfler(X,q,(0,1391,devant(X,0,1391)),(9,7,14),-.6); X=gonfler(X,q,(0,1368,100),(10,9,16),-3.2); X=gonfler(X,q,(24,1420,84),(9,14,18),-1.2)
    w=lisse(1424,1414,X[:,1])*lisse(1372,1384,X[:,1])*lisse(46,34,np.abs(X[:,0]))*(X[:,2]>40); X=lisser(X,P,w,40)
    # asymétrie relevée sur la photo, plus celle qu'on sent : sourcil, paupière, coin de la bouche
    w,_,_=charger(); a=former({k:v for k,v in w.items() if k.startswith('asym') and not any(m in k for m in ('eye','top','temple','ear','back','trapezius'))})[:N]*1000-base[:N]*1000; X=X+.6*(P['M']@a)
    X=pousser(X,(-30,1572,138),(20,8,20),(0,1.0,0),sym=False); X=pousser(X,(22,1477,142),(8,7,12),(.2,.7,0),sym=False); X=pousser(X,(-7,1486,156),(6,4,8),(0,.4,0),sym=False)
    g=np.exp(-((X[:,1]-1507)/9)**2-(X[:,0]/18)**4)*lisse(134,146,X[:,2]); X[:,0]=X[:,0]*(1-.05*g)-1.6*g*lisse(1494,1500,X[:,1])
    x,y,z=X.T; w=np.exp(-((y-1425)/12)**2)*lisse(26,40,np.abs(x))*lisse(30,48,z)*lisse(112,96,z); X=lisser(X,P,w,45)
    # fondre : ourlet du bas, coins, dessous du nez, paupière du bas et coin externe
    r,_=P['bouche']; b=(X[:,1]<1476.)&(r<=7); w=b*lisse(4.6,5.8,r)*.8+((r>50)&(np.hypot(X[:,0]/22,(X[:,1]-1467)/6)<1)&(X[:,2]>120))*.8; X=lisser(X,P,w,26)
    w=((X[:,1]>1477)&(r<=7))*lisse(5.3,6.2,r)*.6; X=lisser(X,P,w,4)
    X=pousser(X,(0,1498,150),(10,5.5,8),(0,0,1.5*(1-min(nez,1)))); X=base_du_nez(X,P,q,nez) if nez else X; w=np.exp(-(X[:,0]/11)**2-((X[:,1]-(1496+7*min(nez,1)))/(7-4.*min(nez,1)))**2)*(X[:,2]>135)*(r>6.5); X=lisser(X,P,w,int(60-48*min(nez,1)))
    w=np.exp(-((np.abs(X[:,0])-24)/3.6)**2-((X[:,1]-1476.6)/3.2)**2)*(X[:,2]>125); X=lisser(X,P,w,26); w=np.exp(-((np.abs(X[:,0])-33)/8)**2-((X[:,1]-1470)/17)**2)*(X[:,2]>95)*(r>7); X=lisser(X,P,w,50)
    c_=P['col']; m=lisse(2.4,3.6,P['rho'])*(P['rho']<=12)*lisse(14.5,17,c_)*(1-lisse(26,27.8,c_)); X=lisser(X,P,m*.9,60)
    w=np.exp(-((np.abs(X[:,0])-51)/4.5)**2-((X[:,1]-1550)/5.5)**2)*(P['rho']>3.2)*(X[:,2]>95); X=lisser(X,P,w,26); X=gonfler(X,q,(32,1541.4,131),(13,4.6,10),.9)
    w=np.exp(-(X[:,0]/15)**2-((X[:,1]-1575)/12)**2)*(X[:,2]>120); X=lisser(X,P,w,110)
    w=lisse(44,54,np.abs(X[:,0]))*lisse(1556,1568,X[:,1])*(1-lisse(1625,1650,X[:,1]))*lisse(20,45,X[:,2])*(1-np.clip(ear_(P)*2,0,1)); X=lisser(X,P,w,120,-.6)
    w=lisse(30,42,np.abs(X[:,0]))*np.exp(-((X[:,1]-1392)/16)**2)*(X[:,2]>-20)*.6; X=lisser(X,P,w,30)
    # bas de la mâchoire : l'angle s'arrondit et rentre un peu (retouche du 23/12 au soir, le contour reste à 2 mm de la photo)
    x,y,z=X.T; X[:,0]=x-np.sign(x)*1.9*np.exp(-((y-1444)/13)**2)*lisse(26,46,np.abs(x))*lisse(20,60,z); w=np.exp(-((X[:,1]-1440)/13)**2)*lisse(24,36,np.abs(X[:,0]))*lisse(30,60,X[:,2]); X=lisser(X,P,w,50)
    # bas du visage raccourci de 3 mm (comparé au portrait à grande échelle), coins de la bouche moins tombants
    x,y,z=X.T; X[:,1]=y+3.4*lisse(1467,1426,y)*lisse(1330,1386,y)*lisse(-10,45,z); X=pousser(X,(25,1477,138),(6,5,9),(0,1.0,0))
    x,y,z=X.T; X[:,0]=x+np.where(x<0,-3.4*np.exp(-((y-1456)/27)**2),-.4*np.exp(-((y-1458)/21)**2))*lisse(22,50,np.abs(x))*lisse(-5,45,z)   # mâchoire : plus large du côté gauche de l'image, comme sur le portrait
    X=pousser(X,(13,1433,140),(10,9,15),(1.3,-.3,.5))   # menton plus carré : 26 ans
    w=np.exp(-((X[:,1]-1450)/20)**2)*lisse(30,42,np.abs(X[:,0]))*lisse(20,50,X[:,2]); X=lisser(X,P,w,70)
    # la main : la surface n'est jamais tendue comme une coque
    g=np.random.default_rng(7); n=normales(X,q); lib=(1-np.exp(-((np.abs(X[:,0])-32)/19)**4-((X[:,1]-1553)/12)**4))*(1-np.exp(-(X[:,0]/28)**4-((X[:,1]-1477)/13)**4))*(1-np.clip(ear_(P)*2,0,1)); h=np.zeros(len(X))
    for lam,amp in ((30,.22),(14,.11),(6,.05)):
        for _ in range(9): k=g.normal(size=3); k*=2*np.pi/lam/np.linalg.norm(k)*g.uniform(.8,1.25); h+=amp/3*np.sin(X@k+g.uniform(0,6.28))
    return X+n*(h*lib*(1-.65*lisse(1596,1630,X[:,1])))[:,None]
def q_(P): return P['q']
def ear_(P): return P['Lin']@D['zone_ears'][:N].astype(float)
def tout(age=.55): P=preparer(); return P,sculpter(P,age)
if __name__=='__main__':
    P,X=tout(); planche(X,P); CP.comme_photo(X,P)
