from chemins import *
from rimbaud import *
from PIL import Image
def argile_mat(coul=(.56,.43,.33)):
    m=bpy.data.materials['arg']; nt=m.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*coul,1); b.inputs['Roughness'].default_value=.58
    n1=nt.nodes.new('ShaderNodeTexNoise'); n1.inputs['Scale'].default_value=95; n1.inputs['Detail'].default_value=5; n1.inputs['Roughness'].default_value=.62; co=nt.nodes.new('ShaderNodeTexCoord'); nt.links.new(co.outputs['Object'],n1.inputs['Vector'])
    bu=nt.nodes.new('ShaderNodeBump'); bu.inputs['Strength'].default_value=.16; bu.inputs['Distance'].default_value=.0016; nt.links.new(n1.outputs[0],bu.inputs['Height']); nt.links.new(bu.outputs[0],b.inputs['Normal'])
def lumiere(c,Tm=np.eye(3),k=1.,cote=1):
    for n in ('cle','deb','con','con2'):
        o=bpy.data.objects.get(n)
        if o: bpy.data.objects.remove(o)
    B.lampe('cle',c+Tm@np.array([1.0*cote,.9,1.2]),c,23*k,.85,(1,.96,.9)); B.lampe('deb',c+Tm@np.array([-1.2*cote,.0,1.0]),c,1.7*k,1.5,(.86,.93,1)); B.lampe('con',c+Tm@np.array([-.8*cote,.7,-1.1]),c,9*k,.5,(1,.95,.88))
def vue(sortie,ang=0,pit=0,taille=(700,860),c=(0,1.527,.045),f=6400,d=2.6,ech=48,lum=0,cote=1):
    c=np.array(c); r,p=np.radians(ang),np.radians(pit); Ry=np.array([[np.cos(r),0,np.sin(r)],[0,1,0],[-np.sin(r),0,np.cos(r)]]); Rx=np.array([[1,0,0],[0,np.cos(p),-np.sin(p)],[0,np.sin(p),np.cos(p)]]); R=np.diag([1,-1,-1.])@Rx@Ry; t=np.array([0,0,d])-R@c
    l=np.radians(lum if lum is not None else ang); Tl=np.array([[np.cos(l),0,np.sin(l)],[0,1,0],[-np.sin(l),0,np.cos(l)]]).T; lumiere(c,Tl,cote=cote); bpy.context.scene.cycles.samples=ech; B.camera(R,t,f,taille[0]/2,taille[1]/2,*taille); B.image(sortie); return Image.open(sortie).convert('RGB')
if __name__=='__main__':
    P,X=tout(1.); np.savez(ranger('tete_age1.npz'),X=X); scene(X,P,ech=40,clarte=.22,gl=globes_argile(P,vise=(0,.14,1))); argile_mat()
    w=bpy.context.scene.world.node_tree.nodes['Background']; w.inputs[0].default_value=(.30,.29,.27,1)
    k=int(os.environ.get('ECH','24')); a=[vue(ranger('_p%d.png')%i,g,0,ech=k,lum=l) for i,(g,l) in enumerate(((0,0),(-40,-25),(-90,-70)))]
    b=[vue(ranger('_q%d.png')%i,g,0,(1050,560),(0,1.535,.11),11500,ech=k,lum=l) for i,(g,l) in enumerate(((0,0),(-40,-25)))]
    S=Image.new('RGB',(2100,1420)); [S.paste(x,(700*i,0)) for i,x in enumerate(a)]; [S.paste(x,(1050*i,860)) for i,x in enumerate(b)]; S.save(ranger('pl.jpg'),quality=92)
