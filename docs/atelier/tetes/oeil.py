"""Paupières dessinées anneau par anneau (mm), d'après les courbes relevées sur la photo."""
from chemins import *
from sculpt import *
from scipy.interpolate import LinearNDInterpolator
R_G=13.4; C_G=np.array([33.6,1551.0,120.9])
# courbes communes aux deux yeux : x depuis l'axe du visage, y-1500
HAUT=np.array([(16.8,49.9),(20,52.0),(25,54.6),(30,56.1),(34.5,56.2),(39,55.1),(43,52.9),(46.6,49.9)])
BAS=np.array([(16.8,49.9),(20.5,48.8),(26,48.3),(32,48.0),(38,48.1),(43,48.6),(46.6,49.9)])
PLI=np.array([(15.0,51.6),(20,56.6),(25,59.2),(31,60.5),(36,60.2),(42,57.9),(47.5,54.0),(51.5,50.6)])
def courbe(P): return CubicSpline(P[:,0],P[:,1]+1500.,bc_type='natural')
def porte(x,y,ep):
    """Surface qui porte la paupière : le globe épaissi, adouci vers les deux coins."""
    dx=x-C_G[0]; r2=dx**2+(y-C_G[1])**2; Re=R_G+ep; ch=Re-np.sqrt(np.maximum(Re**2-r2,0)+.25); lim=np.where(dx<0,5.3+.10*np.maximum(0,-dx-13),13.); ch=-np.log(np.exp(-ch*1.1)+np.exp(-lim*1.1))/1.1
    return C_G[2]+Re-ch
def poser_yeux(P,HAUT=HAUT,BAS=BAS,PLI=PLI,levre=1.5,garde=8.):
    X=P['X'].copy(); rho=P['rho']; g=(rho<=12)&P['use']; Rr,Cc=P['anneaux'],P['colonnes']; col=P['col'][g]; r=rho[g]; s=P['cote'][g]
    up=col<=14; t=np.where(up,col/14,(28-col)/14); f=.55*(.5-.5*np.cos(np.pi*t))+.45*t
    # anneaux du modèle réglé (côté gauche), périodiques
    def anneau(k):
        L=sorted(Rr[k],key=lambda i:Cc[i]); A=P['X'][L]; return CubicSpline(np.arange(29),np.r_[A,A[:1]],bc_type='periodic')(col%28)
    cH,cB,cP=courbe(HAUT),courbe(BAS),courbe(PLI); a,b=HAUT[0,0],HAUT[-1,0]; ap,bp=PLI[0,0],PLI[-1,0]
    # surface du visage sans l'œil : pour poser le repli et la joue
    av=(P['X'][:,0]>4)&(P['X'][:,0]<70)&(P['X'][:,1]>1525)&(P['X'][:,1]<1590)&(P['X'][:,2]>90)&P['use']&(P['cup']==0)&((rho>=8.)|(rho>50)); zb=LinearNDInterpolator(P['X'][av][:,:2],P['X'][av][:,2])
    x2=a+(b-a)*f; x5=ap+(bp-ap)*f; H=cH(x2)-cB(x2); K=np.zeros((len(col),9,3))
    yU,yL=cH(x2),cB(x2); y2=np.where(up,yU,yL); 
    def met(k,x,y,z): K[:,k]=np.stack([x,y,z],1)
    met(0,x2,np.where(up,yU+3.2,yL-3.2),porte(x2,np.where(up,yU+3.2,yL-3.2),.15))
    y1=np.where(up,yU+.25,yL+.55*np.sin(np.pi*np.clip(f,0,1))**.5); met(1,x2,y1,porte(x2,y1,.06))
    ep2=np.where(up,1.25,.95); met(2,x2,y2,porte(x2,y2,ep2))
    yP=cP(x5); q=lambda u:(1-u)*x2+u*x5
    # haut : plaque, pli, repli
    xs=[None]*9; 
    for k,u,ep in ((3,.22,1.75),(4,.66,1.70)): x=q(u); y=np.where(up,(1-u)*yU+u*yP,yL-(1.2,3.0)[k-3]*np.sin(np.pi*f)**.6-.25*(k-2)); met(k,x,y,porte(x,y,np.where(up,ep,(1.15,1.2)[k-3])))
    m=np.sin(np.pi*np.clip(f,0,1))
    y=np.where(up,yP,yL-5.2*m**.6-.9); zp=porte(x5,y,np.where(up,1.05,1.05)); met(5,x5,y,zp)
    y6=np.where(up,yP+.35,yL-7.6*m**.6-1.4); zv=zb(np.c_[x5,y6]); lev=levre*(.8+.2*lisse(18,28,x5))*(1-.35*lisse(46,52,x5)); met(6,np.where(up,x5,ap+(bp-ap)*f-.0),y6,np.where(up,zp+lev,.55*zp+.45*zv))
    e7=np.where(up,2.6,0); y7=np.where(up,yP+2.4,yL-10.2*m**.6-2.2); x7=np.where(f<.5,x5-1.2*(1-2*f)**2,x5+1.6*(2*f-1)**2); z7=zb(np.c_[x7,y7]); c7=zp+lev+1.0; met(7,x7,y7,np.where(up,.55*c7+.45*z7,.2*zp+.8*z7))
    x8=np.where(f<.5,x5-2.8*(1-2*f)**2,x5+3.6*(2*f-1)**2); y8=np.where(up,yP+5.4,yL-13.0*m**.6-3.2); z8_=zb(np.c_[x8,y8]); met(8,x8,y8,np.where(up,.18*(zp+lev+2.6)+.82*z8_,z8_))
    X8=anneau(8); D=K[:,8]-X8
    Y=np.zeros((len(col),3)); n=np.arange(9.)
    ins=r<=8
    from scipy.interpolate import pchip_interpolate
    # pchip vectorisé par point : pentes calculées ici
    d=np.diff(K,axis=1); sl=np.zeros_like(K); ok=d[:,:-1]*d[:,1:]>0; sl[:,1:-1]=np.where(ok,2*d[:,:-1]*d[:,1:]/np.where(ok,d[:,:-1]+d[:,1:],1),0); sl[:,0]=d[:,0]; sl[:,-1]=d[:,-1]*.6
    i=np.clip(np.floor(r).astype(int),0,7); u=(r-i)[:,None]; I=np.arange(len(r)); h=lambda a_,b_,c_,d_:a_*(2*u**3-3*u**2+1)+c_*(u**3-2*u**2+u)+b_*(-2*u**3+3*u**2)+d_*(u**3-u**2)
    Y=h(K[I,i],K[I,i+1],sl[I,i],sl[I,i+1])
    Xm=P['X'][g]*np.stack([s,np.ones_like(s),np.ones_like(s)],1); w=(1-lisse(8,12.,r))[:,None]; Z_=Xm+D*w; Y=np.where(ins[:,None],Y,Z_)
    if np.isnan(Y).any(): print('nan',np.isnan(Y).any(1).sum()); Y=np.where(np.isnan(Y),Xm,Y)
    X[g]=Y*np.stack([s,np.ones_like(s),np.ones_like(s)],1); return X
def globes_argile(P,Xs=None,vise=(0,.10,1),conv=.0):
    V=[];F_=[];o=0
    for s in (1,-1):
        v=(vise[0]-conv*s,vise[1],1.); a,b=globe(C_G*[s,1,1]/1000,R=R_G/1000,vise=v,n=72); V.append(a); F_.append(b+o); o+=len(a)
        # caroncule
        th,ph=np.meshgrid(np.linspace(0,np.pi,12),np.linspace(0,2*np.pi,20,endpoint=False),indexing='ij'); S=np.stack([np.sin(th)*np.cos(ph)*6.0,np.cos(th)*3.0,np.sin(th)*np.sin(ph)*2.4],-1).reshape(-1,3)+[20.9,1550.2,127.9]; V.append(S*[s,1,1]/1000)
        q=[[i*20+k,(i+1)*20+k,(i+1)*20+(k+1)%20,i*20+(k+1)%20] for i in range(11) for k in range(20)]; F_.append(np.array(q)+o); o+=len(S)
    return np.concatenate(V),np.concatenate(F_)
def quads_visibles(P): q=P['q']; return q[(P['cup'][q]<.01).all(1)]
def scene(X,P,ech=24,clarte=.35,gl=None):
    B.init(ech=ech,clarte=clarte); m=B.matiere('arg',.62,couleur=(.52,.44,.37),spec=.3); B.maille('tete',X/1000,quads_visibles(P),None,m,1); a,b=gl or globes_argile(P); B.maille('yeux',a,b,None,m); return m
if __name__=='__main__':
    P=preparer(); X=poser_yeux(P); scene(X,P)
    vues(None,ranger('y1.jpg'),taille=(620,420),c=(0,1.553,.10),f=9500,angles=(0,-38,-90)); vues(None,ranger('y2.jpg'),taille=(620,760))
