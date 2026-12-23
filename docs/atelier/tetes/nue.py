from chemins import *; import sys
from eclairage import *
from courbes import charger
from PIL import ImageDraw,ImageFont,ImageOps,ImageFilter
def photo_angle(P,X,sortie,k=2,ech=64,boite=(110,70,580,660)):
    w,R,t=charger(); c=np.array([0,1.53,.06]); lumiere(c); 
    for n in ('cle','deb','con'): bpy.data.objects.remove(bpy.data.objects[n])
    B.lampe('cle',c+np.array([.95,1.0,1.75]),c,42,1.5,(1,.96,.9)); B.lampe('deb',c+np.array([-.7,.0,1.6]),c,3.0,1.6,(.9,.95,1)); B.lampe('con',c+np.array([-.9,.7,-1.0]),c,4,.6)
    x0,y0,x1,y1=boite; bpy.context.scene.cycles.samples=ech; B.camera(R,t,4840.*k,(332.-x0)*k,(437.-y0)*k,int((x1-x0)*k),int((y1-y0)*k)); B.image(sortie); return Image.open(sortie).convert('RGB')
if __name__=='__main__':
    AGE=float(os.environ.get('AGE','.8')); P,X=tout(AGE); np.savez(ranger('tete_finale.npz'),X=X); KP=float(os.environ.get('KP','2')); E_=int(os.environ.get('ECH','64'))
    def pose(v): scene(X,P,ech=E_,clarte=.22,gl=globes_argile(P,vise=v)); argile_mat(); bpy.context.scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.30,.29,.27,1)
    pose((-.05,.19,1)); bo=(105,75,575,655); A=photo_angle(P,X,ranger('_a.png'),KP,E_,bo)
    if os.environ.get('PRES'):
        m_=bpy.data.materials['arg'].node_tree.nodes['Principled BSDF']; m_.inputs['Base Color'].default_value=(.6,.6,.6,1); a=ImageOps.autocontrast(photo_angle(P,X,ranger('_g.png'),2.4,E_,(190,220,470,590)).convert('L'),cutoff=.5); b=ImageOps.autocontrast(Image.open(MODELE+'/carjat.png').convert('L').crop((190,220,470,590)).resize(a.size,3),cutoff=.5); S=Image.new('L',(a.width*3,a.height)); S.paste(b,(0,0)); S.paste(a,(a.width,0)); S.paste(Image.blend(a,b,.5),(2*a.width,0)); S.save(ranger('pres.jpg'),quality=92); sys.exit()
    pose((0,.17,1)); V_=[vue(ranger('_p%d.png')%i,g,0,(int(400*KP),int(470*KP)),(0,1.533,.045),3600*KP,ech=E_,lum=l) for i,(g,l) in enumerate(((0,0),(-40,-25),(-90,-62)))]
    ph=Image.open(MODELE+'/carjat.png').convert('L').crop(bo).resize(A.size,3); g=A.convert('L'); mu=lambda i:(np.asarray(i,float)[200:-260,250:-250]); a_,b_=mu(g),mu(ph); g2=Image.fromarray(np.clip((np.asarray(g,float)-a_.mean())*(b_.std()/a_.std())+b_.mean(),0,255).astype('u1')); mi=Image.blend(ph,g2,.5).convert('RGB'); ph=ph.convert('RGB')
    F1=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/liberation/LiberationSerif-Regular.ttf',s)
    m=40; l=int((3*V_[0].width-0)/3); hh=int(A.height*l/A.width); T_=[i.resize((l,hh),Image.LANCZOS) for i in (ph,mi,A)]; W_=3*l+2*m+40; S=Image.new('RGB',(W_,m+hh+70+V_[0].height+80),(38,37,35)); d=ImageDraw.Draw(S)
    for i,(im,t) in enumerate(zip(T_,('La photo de Carjat, vers 1871','Les deux superposées','La tête en argile, même angle'))): S.paste(im,(m+i*(l+20),m)); d.text((m+i*(l+20),m+hh+14),t,font=F1(int(34*KP/2)),fill=(214,206,192))
    y2=m+hh+70
    for i,(v,t) in enumerate(zip(V_,('De face','De trois quarts','De profil'))): S.paste(v,(m+i*(l+20),y2)); d.text((m+i*(l+20),y2+v.height+14),t,font=F1(int(34*KP/2)),fill=(214,206,192))
    S.save(ranger('planche1.jpg'),quality=93); print(S.size)
