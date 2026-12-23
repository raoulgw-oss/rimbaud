from chemins import *
from nue import *
def cheveux_scene(coul=(.30,.215,.155)):
    z=np.load(ranger('cheveux.npz')); m=B.matiere('poil',.6,couleur=coul,spec=.3)
    B.maille('cheveux',z['Vc']/1000,z['Fc'],None,m); B.maille('sourcils',z['Vs']/1000,z['Fs'],None,B.matiere('sourcil',.65,couleur=(.36,.26,.19),spec=.2))
def sous_poil(X,P,coul=(.17,.12,.085)):
    """Peau du crâne sous les cheveux, plus sombre : aucun trou clair entre les mèches."""
    from cheveux import Crane,cuir
    C=Crane(X,P); q=C.q; c=X[q].mean(1); n=C.n[q].mean(1); n/=np.linalg.norm(n,axis=1,keepdims=True); I=np.flatnonzero((c[:,1]>1480)&((c[:,2]<92)|(c[:,1]>1590))); ok=np.array([cuir(C,c[i],n[i]) for i in I]); f=q[I[ok]]; m=B.matiere('dessous',.8,couleur=coul,spec=.1); B.maille('dessous',(X+C.n*.35)/1000,f,None,m)
if __name__=='__main__':
    P=preparer(); X=np.load(ranger('tete_finale.npz'))['X']; E_=int(os.environ.get('ECH','14')); KP=float(os.environ.get('KP','1'))
    def pose(v): scene(X,P,ech=E_,clarte=.22,gl=globes_argile(P,vise=v)); argile_mat(); cheveux_scene(); sous_poil(X,P); bpy.context.scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.30,.29,.27,1)
    pose((-.05,.19,1)); bo=(100,30,590,655); A=photo_angle(P,X,ranger('_a.png'),1.6*KP,E_,bo)
    pose((0,.17,1)); V_=[vue(ranger('_b%d.png')%i,g,0,(int(400*KP),int(470*KP)),(0,1.543,.03),3300*KP,ech=E_,lum=l) for i,(g,l) in enumerate(((0,0),(-40,-25),(-90,-62)))]
    ph=Image.open(MODELE+'/carjat.png').convert('L').crop(bo).resize(A.size,3); mi=Image.blend(ph,ImageOps.autocontrast(A.convert('L'),cutoff=1),.5).convert('RGB'); ph=ph.convert('RGB')
    F1=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/liberation/LiberationSerif-Regular.ttf',s)
    m=int(20*KP); l=V_[0].width; hh=int(A.height*l/A.width); g=int(10*KP); W_=3*l+2*m+2*g; S=Image.new('RGB',(W_,m+hh+int(35*KP)+V_[0].height+int(40*KP)),(38,37,35)); d=ImageDraw.Draw(S); f=F1(int(17*KP))
    for i,(im,t) in enumerate(zip((ph,mi,A),('La photo de Carjat, vers 1871','Les deux superposées','Le buste en argile, même angle'))): S.paste(im.resize((l,hh),Image.LANCZOS),(m+i*(l+g),m)); d.text((m+i*(l+g),m+hh+int(7*KP)),t,font=f,fill=(214,206,192))
    y2=m+hh+int(35*KP)
    for i,(v,t) in enumerate(zip(V_,('De face','De trois quarts','De profil'))): S.paste(v,(m+i*(l+g),y2)); d.text((m+i*(l+g),y2+v.height+int(7*KP)),t,font=f,fill=(214,206,192))
    S.save(ranger('planche2.jpg'),quality=93); print(S.size)
