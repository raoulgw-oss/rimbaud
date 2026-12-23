from chemins import *
from bouche import *; from courbes import charger
from PIL import Image
def comme_photo(X,P,sortie=ranger('comp.jpg'),gl=None,vise=(-.03,.17,1),ech=32):
    w,R,t=charger(); scene(X,P,ech=ech,clarte=.16,gl=gl or globes_argile(P,vise=vise)); c=np.array([0,1.53,.06])
    m=bpy.data.materials['arg']; m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.60,.60,.60,1)
    T_=R.T@np.diag([1,-1,-1.]); T_=np.eye(3)
    for n in ('cle','deb','con'):
        o=bpy.data.objects.get(n)
        if o: bpy.data.objects.remove(o)
    B.lampe('cle',c+np.array([1.05,.95,1.25]),c,34,.9); B.lampe('deb',c+np.array([-1.3,.1,.9]),c,1.6,1.4)
    B.camera(R,t,4840.,332.,437.,664,874); B.image(ranger('_c.png')); b=Image.open(ranger('_c.png')).convert('L'); a=Image.open(MODELE+'/carjat.png').convert('L')
    bx=(120,110,570,640); a,b=a.crop(bx),b.crop(bx); S=Image.new('L',(1350,530)); S.paste(a,(0,0)); S.paste(b,(450,0)); S.paste(Image.blend(a,b,.5),(900,0)); S=S.resize((2025,795),3); S.save(sortie,quality=92)
if __name__=='__main__':
    P=preparer(); X=poser_yeux(P); X=fondre_oeil(X,P); X=poser_bouche(X,P); X=fondre_bouche(X,P); comme_photo(X,P)
