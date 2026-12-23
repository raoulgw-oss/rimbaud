"""Patron commun. XZ en mètres, Y vertical. Exécuter hors du jeu."""
import numpy as np,struct
from math import sin,cos,pi,tau
V=[];C=[];T=[];F=[]
def anneaux(rows,n,fn):
 start=len(V)
 for j,row in enumerate(rows):
  for i in range(n+1):
   p,c,uv=fn(row,tau*i/n,j)
   V.append(p);C.append(c);T.append(uv)
   if i and j:
    a=len(V)-1;b=a-n-1
    F.extend([(b-1,b,a),(b-1,a,a-1)])
def sac(k,x,z,h,r,teinte,angle):
 phase=k*2.399
 def point(y,d,t):
  a=t+angle
  pli=.064*sin(5*t+phase+2*y)+.022*cos(8*t-3*y)+.017*sin(11*t+phase)
  pince=max(0,min(1,(y-.55)*3))
  plisse=.19*cos(9*t+phase+.6*y)*pince
  pli+=plisse+.044*sin(3*t+9*y+phase)*(1-y)
  rayon=r*d*(1+pli)
  niveau=h*y+(.018*sin(3*t+phase)+.011*cos(t*5))*min(y*4,1)*(.3 if .78<y<.92 else 1.)
  return np.array([x+rayon*cos(a)+.054*y*y*cos(phase),niveau,z+rayon*sin(a)*.95+.063*y*y*sin(phase)]),pli
 def toile(row,t,j):
  y,d,oc=row
  p,pli=point(y,d,t)
  col=np.array(teinte)*oc*(1+pli*1.35+.034*cos(4*t+phase)-.25*abs(cos(t))**45)
  if k in (0,3,6,9) and j in (4,5):col*=np.array([.68,.45,.38])
  return p,col,[t*r*1.12,y*h*1.12]
 profil=[(0,.70,.26),(.042,.89,.50),(.14,1,.83),(.26,1.01,1),(.30,1.005,1),(.32,1.,1),(.36,.994,1),(.55,.975,1),(.65,.90,.98),(.73,.745,.99),(.786,.48,.87),(.83,.235,.72),(.867,.205,.60),(.901,.244,.89),(.965,.353,1),(1,.38,1.12),(.994,.331,.70),(.945,.238,.45),(.90,.01,.22)]
 anneaux(profil,20,toile)
 for l in range(2):
  def corde(row,t,j):
   p,_=point(.844+l*.023,.30,t)
   p[1]+=.003*sin(2*t+l)+.012*sin(row)
   p+=.012*cos(row)*np.array([cos(t+angle),0,sin(t+angle)])
   return p,np.array([.52,.344,.182])*(1+.23*cos(10*t+row)),[t*.15,row*.02]
  anneaux(np.linspace(0,tau,5),14,corde)
 # Deux brins courts rabattus sur la toile.
 for sign in [-1,1]:
  def bout(row,t,j):
   y,d=row
   a=.083*sign*j
   p,_=point(y,d,a)
   rad=.020 if j<3 else .011
   p+=rad*np.array([cos(t+angle),sin(t)*.42,sin(t+angle)])
   return p,[.49,.31,.16],[t*.03,j*.05]
  anneaux([(.865,.26),(.88,.34),(.85,.4),(.825,.39),(.808,.48),(.78,.605),(.74,.805),(.722+.01*sign,.84)],5,bout)
for k in range(10):
 side=1 if k<5 else -1
 h=[.93,.977,.78,.952,.88,.992,.86,.99,.82,.971][k]
 r=[.416,.38,.43,.39,.36,.398,.42,.376,.408,.38][k]
 sac(k,-5-3.97*side+.042*sin(k*3.7),-1.05-1.14*(k%5),h,r,[(.84,.653,.43),(.73,.56,.396),(.904,.768,.56),(.785,.596,.366)][k%4],(.0 if side==1 else pi)+.55*sin(2*k))
v=np.array(V);f=np.array(F)
norm=np.zeros_like(v)
a,b,c=v[f].transpose(1,0,2)
for i in range(2):np.add.at(norm,f[:,i],np.cross(c-a,b-a))
norm/=np.maximum(np.linalg.norm(norm,axis=1)[:,None],1e-9)
with open('sacs.bin','wb') as out:
 out.write(struct.pack('<II',len(v),len(f)))
 for data in (v,norm,C,T):out.write(np.array(data,'<f4').tobytes())
 out.write(f.astype('<i4').tobytes())
# Entrecroisement des fils et variations de teinte, texture raccordable.
rng=np.random.default_rng(23)
y,x=np.indices((256,256))
fibre=rng.normal(0,8,256)[x]+rng.normal(0,7,256)[y]
trame=13*np.cos(x*pi/2)+12*np.cos(y*pi/2)+14*np.cos((x+y)*pi/4)
np.clip(217+fibre+trame+rng.normal(0,10,x.shape),125,255).astype('u1').tofile('fil.bin')
