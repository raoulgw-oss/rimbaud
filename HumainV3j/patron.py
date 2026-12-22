from math import atan2
"""Atelier V3. Coordonnées Blender, mètres, face vers -Y. Deux extrêmes d'un patron."""
import bpy, math, os, numpy as np
if bpy.app.version != (5,3,1): raise RuntimeError("Blender 5.3.1 requis")
bpy.ops.wm.open_mainfile(filepath=os.path.abspath("../Humain53/Adulte.blend"),load_ui=False)
print("Blender",bpy.app.version_string)
from math import sin,cos,pi,exp,sqrt
from mathutils import Vector
o=bpy.data.objects['Corps'];rig=o.parent; K=o.data.shape_keys.key_blocks
base=np.array([p.co[:] for p in K[0].data])
def delta(k):return np.array([p.co[:] for p in K[k].data])-base
large=delta('corpulent');fin=delta('mince')
def sat(x):return min(1.,max(0.,x))
def mix(a,b,u):return a+(b-a)*u
def col(hex):
 return np.array([int(hex[i:i+2],16)/255 for i in [0,2,4]])**2.2
def couleur(c):return col(c) if isinstance(c,str) else c
def point(p,c,w):
 V.append(tuple(p));C.append((*couleur(c),1.));W.append({w:1} if isinstance(w,str) else w)
def anneaux(n,m,fn):
 k=len(V)
 for i in range(n):
  for j in range(m):
   fn(i/(n-1),2*pi*j/m,i,j)
   if i:
    a=k+(i-1)*m+j;b=k+(i-1)*m+(j+1)%m
    F.append((a,b,b+m,a+m))
def boule(p,r,c,w,tilt=0,m=16):
 def f(u,t,i,j):
  v=(u-.5)*3.139;x=r[0]*sin(t)*cos(v);z=r[2]*sin(v)
  point((p[0]+x*cos(tilt)-z*sin(tilt),p[1]-r[1]*cos(t)*cos(v),p[2]+z*cos(tilt)+x*sin(tilt)),c,w)
 anneaux(11,m,f)
def profil(z,table):
 for a,b in zip(table,table[1:]):
  if z<=b[0]:return [mix(x,y,sat((z-a[0])/(b[0]-a[0]))) for x,y in zip(a[1:],b[1:])]
 return table[-1][1:]
def dos(z):
 a,b,c=profil(z,[(.81,1,0,0),(.96,.5,.5,0),(1.06,0,1,0),(1.16,0,0,1)])
 return {'pelvis':a,'spine_02':b,'spine_03':c}
def tunique(q):
 # Circonférence et profondeur distinctes. Le devant prend l'aisance du ventre.
 sections=[(.71,.226,.183,-.016),(.83,.22,.168,-.021),(.94,.18,.13,-.028),(.97,.172,.12,-.031),(1.04,.179,.127,-.038),(1.16,.183,.129,-.042),(1.23,.188,.132,-.04),(1.31,.203,.114,-.024),(1.359,.193,.094,-.02),(1.389,.127,.073,-.025),(1.41,.066,.061,-.032)]
 def drape(z,t):
  # Les diagonales convergent vers la ceinture. Elles s'aplatissent sur le ventre.
  az=math.acos(cos(t))
  flanc=sin(t)**2
  h=sat((z-1.0)/.042)*sat((1.34-z)/.08)
  r=0
  for k,depart in enumerate([1.028,1.077,1.155,1.233]):
   u=(z-depart-(.073+.024*sin(k*2))*flanc-.035*sin(t+k)*cos(t)-.02*sin(3*t+k))/.021
   r+=(.008+.003*sin(t*4+k*3))*(exp(-u*u)-.8*exp(-((u+.94)/.59)**2))*h
  r*=.42+.64*flanc-.27*q*cos(t)**2
  r+=.009*sin(t*14+2.7*sin(t*4)+3*z)*exp(-((z-1.024)/.064)**2)
  r+=.005*sin(15*t+9*z+sin(7*t))*exp(-((z-.8)/.115)**2)
  return r*(.24+.55*sat(az/.64))
 def vet(z,t,d=0):
  a,b,y=profil(z,sections)
  h=exp(-((z-1.026)/.222)**2);w=exp(-((z-.97)/.06)**2)
  a+=q*(.053*h+.012)*sat((1.41-z)/.1);b+=q*.082*h;y-=q*.029*h
  r=.004*sin(11*t+3*z+sin(7*z))+.0025*sin(19*t-5*z+2*sin(12*z+t))
  r+=.007*sin(63*z+4*cos(3*t)+.43*sin(14*t)) * w+.0035*sin(46*z+5*sin(t))*exp(-((z-1.1)/.11)**2)
  r+=.003*sin(7*t+58*z)*sat(1-abs(z-1.11)*6)
  r*=sat((1.39-z)/.12)*(1-.32*q)
  r+=drape(z,t)
  return ((a+r+d)*sin(t),y-(b+d+r)*cos(t),z+.006*sin(4*t+1)*sat((.86-z)/.12)-.01*cos(t)*sat((z-1.36)/.05))
 def panneau(u,t,i,j):
  z=.717+.693*u
  c=col('31757b')*(.85+.09*sin(t*9+z*2)+.052*sin(t*20-z*7)+.035*cos(107*t+34*z))
  c*=max(.41,1+22*drape(z,t))*(1-.38*sin(t)**8*exp(-((z-1.22)/.154)**2))
  c*=1-.15*exp(-((z-1.01)/.016)**2)-.18*exp(-((z-.915)/.014)**2)
  if i in (1,3):c=col('c99a58')
  if i==0:c=col('193d4a')
  # Sous la ceinture, une part du mouvement de chaque cuisse entraîne le pan.
  influence=.72*sat((.864-z)/.15)
  weights={k:a*(1-influence) for k,a in dos(z).items()}
  gauche=sat(.5+sin(t)*2.1)
  weights.update({'thigh_l':influence*gauche,'thigh_r':influence*(1-gauche)})
  if i in (5,6) and j%4 in (0,1):c=col('ad8e58')
  if 10<i<108 and j in [32,96]:c*=.62
  c*=1-.18*exp(-((z-.928)/.021)**2)-.14*exp(-((z-1.383)/.05)**2)
  point(vet(z,t),c,weights)
 anneaux(113,128,panneau)
 # Ceinture tissée, galons et col droit.
 def bande(u,t,i,j):
  z=.922+.082*u+.009*sin(t-.4)
  c='b75531' if i not in (0,1,4,14,17,18) else ('f1bb73' if i in (4,14) else '652e25')
  point(vet(z,t,.014+.002*cos(u*18)),col(c)*(.87+.09*cos(u*28+t)+.12*sin(2*t-24*u)),dos(z))
 anneaux(19,96,bande)
 def collet(u,t,i,j):
  r=.062+.008*q+.009*(1-u)**2+.004*max(0.,-cos(t))+.001*sin(4*t)+.0015*(i in [1,10])
  point((r*sin(t),-.034-(r+.002)*cos(t),1.375+.05*u-.010*cos(t)),('d6a957' if i in (10,) else '183d46'),'spine_03')
 anneaux(12,72,collet)
 def patte(u,t,i,j):
  z=1.177+u*.219
  p=vet(z,0,.005)
  point((.018*sin(t),p[1]-.004*cos(t),z),'193e49' if abs(sin(t))<.87 else 'dfaa62','spine_03')
 anneaux(48,24,patte)
 for i in range(5):
  z=1.206+i*.04;boule(vet(z,0,.011),(.005,.003,.005),'edba69','spine_03')
 # Extrémité de la ceinture nouée sur le côté.
 def pan(u,t,i,j):
  z=.836+.141*u
  theta=-.72+.17*sin(t)+.09*(1-u)
  point(vet(z,theta,.026+.005*cos(t)+.014*(1-u)),('dca456' if i in (1,3,6) else '963f29'),dos(z))
 anneaux(28,32,pan)
 for s,side in [(1,'l'),(-1,'r')]:
  A=Vector((s*(.158+.008*q),-.019,1.316));B=Vector((s*.331,-.02,1.14));D=Vector((s*.453,-.183,1.016))
  def bras(u,t,i,j):
   v=u*1.64-.22
   p=A.lerp(B,v) if v<1 else B.lerp(D,v-1)
   g=sat((v-.73)/.5)
   axis=(B-A).lerp(D-B,g).normalized()
   e=axis.cross(Vector((0,-1,0))).normalized();f=axis.cross(e)
   r=(.072+.008*q-.012*v+.002*sin(8*t+3*v)+.0035*sin(26*v+3*cos(t)+sin(5*t))*sat(v))*sqrt(sat((v+.225)/.255))
   pli=sin(39*v+4*sin(t+v)+1.2*sin(3*t-v))
   compression=exp(-((v-1.06)/.28)**2)
   r+=(.0043*compression*pli+.0018*sin(11*t+4*v)*sat(v))*sat((1.17-v)/.18)
   if i>=49:r=.065+.008*q+.002*cos(2*t)-.035*sat((i-55)/2)
   c='31757b' if i<49 else ('d2a35f' if i in (50,56) else '1c444f')
   point(p+r*(e*cos(t)+f*sin(t)),col(c)*(.94+.05*sin(7*t+u)+.16*compression*pli*sat((1.17-v)/.18)-.18*exp(-((v-1.14)/.04)**2)),{'upperarm_'+side:1-g,'lowerarm_'+side:g})
  anneaux(58,48,bras)
  # Finition de la patte d'épaule.
  # Cap arrondi pris dans le panneau, couture sur le biais.
  def couture(u,t,i,j):
   z=1.332+u*.054
   a=side=='l'
   point(vet(z,s*(1.55+.25*(u-.5)+.011*cos(t)),.0016+.001*sin(t)),'22555c','spine_03')
  anneaux(14,6,couture)
def bas(q):
 for s,side in [(1,'l'),(-1,'r')]:
  def jambe(u,t,i,j):
   z=.099+.735*u
   x,y,r=profil(z,[(.09,.18,-.023,.043),(.206,.168,-.02,.049),(.25,.166,-.023,.064),(.32,.159,-.016,.082),(.48,.143,-.04,.078),(.63,.122,-.04,.097),(.81,.106,-.019,.111),(.9,.099,-.016,.115)])
   r+=sat((z-.24)/.28)*q*.022+q*.005*exp(-((z-.335)/.102)**2)+.0025*sin(t*8+z*8)+.0022*sin(z*66+4*cos(t+z)+sin(3*t+7*z))*sat(1-abs(z-.34)*4)
   pli=sin(91*z+2.2*sin(3*t+z)+4*cos(t+7*z))
   tension=exp(-((z-.285)/.05)**2)+.55*exp(-((z-.493)/.065)**2)
   relief=0.
   for h,pente,amplitude in [(.272,.023,.009),(.313,-.018,.006),(.431,.032,.006),(.475,-.028,.009),(.521,.045,.006),(.613,-.053,.004)]:
    w=(z-h-pente*sin(t+.38*s)-.007*cos(2*t+13*h+s))/.014
    relief+=amplitude*(exp(-w*w)-.68*exp(-((w+1.23)/.78)**2))*(.32+.68*cos(t+7*h)**2)
   r+=relief+.0015*pli*tension+.002*sin(8*t+z*8)
   r*=1-.56*sat((z-.687)/.135)
   x+=q*.012*sat((z-.245)/.26)
   x-=.021*sat((z-.683)/.14)
   g=sat((z-.403)/.145)
   point((x*s+r*sin(t),y-r*1.12*cos(t),z),col('524339' if z<.235 else 'c8af89')*(.89+.10*sin(7*t+3*z)+.08*pli*tension+14*relief-.32*sat((z-.64)/.082)),{'calf_'+side:1-g,'thigh_'+side:g})
  anneaux(96,54,jambe)
  # Soulier en cuir, semelle débordante et empeigne qui rejoint la cheville.
  def chaussure(u,t,i,j):
   z,y,a,b,c=[
    (.003,-.083,.054,.128,'30251f'),(.014,-.083,.055,.129,'33261f'),
    (.019,-.083,.055,.129,'8b5835'),(.022,-.083,.053,.127,'483327'),
    (.037,-.083,.054,.125,'714531'),(.054,-.082,.054,.122,'855336'),
    (.066,-.078,.051,.114,'8f5a3a'),(.075,-.061,.049,.097,'75452c'),
    (.095,-.041,.048,.077,'653f2d'),(.114,-.027,.046,.061,'503524'),
    (.123,-.027,.048,.06,'855339'),(.13,-.027,.049,.061,'503524'),
    (.157,-.025,.046,.058,'583b29')][i]
   point((s*(.181+.008*cos(t))+a*sin(t),y-b*cos(t),z),c,'foot_'+side)
  anneaux(13,44,chaussure)
  for z in [.208,.221]:
   boule((s*.173,-.023,z),(.062,.07,.009),'855539','calf_'+side)
from mathutils.bvhtree import BVHTree
# Ombres locales calculées à la construction, aucune passe supplémentaire en jeu.
surface=BVHTree.FromPolygons(base.tolist(),[tuple(f.vertices) for f in o.data.polygons if max(f.vertices)<len(base)-1218])
ongles=o.vertex_groups['fingernails'].index
def occlusion(i):
 v=o.data.vertices[i];n=v.normal.normalized();e=n.orthogonal().normalized();f=n.cross(e)
 r=0.
 for j in range(16):
  t=j*2.39996;u=(j+.5)/16
  axe=n*sqrt(1-u)+(e*cos(t)+f*sin(t))*sqrt(u)
  d=surface.ray_cast(v.co+n*.00045,axe,.028)[3]
  if d!=None:r+=1-d/.028
 return max(.27,1-r*.066)
def humain(q):
 v=base+mix(.48*fin,large,q)
 x,y,z=base.T
 # Corps entier au maître. N'exporter que la peau découverte pour cette tenue.
 keep=((z>1.376)&(abs(x)<.058)) | (z>1.42) | ((abs(x)>.30)&(z<1.175))
 ids={}
 for i in np.where(keep)[0]:
  p=v[i].copy()
  if z[i]<1.36:p=base[i]+(p-base[i])*.55
  if z[i]>1.39:p=base[i]+(p-base[i])*.28
  if 1.37<z[i]<1.44:
   retrait=.29*sat((1.429-z[i])/.028)
   p[0]*=1-retrait
   p[1]=mix(p[1],-.036,retrait)
  if z[i]<1.36:
   p+=q*.00165*np.array(o.data.vertices[i].normal)
  if z[i]>1.39:
   nuque=exp(-((p[2]-1.425)/.045)**2)
   p[0]*=1+q*.17*nuque
   p[1]+=q*.13*(p[1]+.038)*nuque
  # Conserver une marge intérieure sur la couture du col.
  if 1.375<p[2]<1.46 and abs(p[0])<.093:
   a=p[0];b=p[1]+.034
   d=math.hypot(a,b)
   limite=.053+.007*q+.002*sat(b/.045)
   facteur=mix(1.,min(1.,limite/max(1e-6,d)),sat((1.46-p[2])/.025))
   p[0]=a*facteur;p[1]=b*facteur-.034
  c=col('ac8278')
  if z[i]>1.44:
   if i>=len(v)-1218:
    p[1]+=.0025
    c=col('d7c6a9')
   else:
    c=c*(1-.44*sat((1.506-p[2])/.043))

  if z[i]>1.44 and i<len(v)-1218:
   X,Y,Z=abs(p[0])*1000,p[1]*1000,p[2]*1000
   def gauss(a,b,r,h):return exp(-((X-a)/r)**2-((Z-b)/h)**2)*sat((-Y-68)/38)
   c*=1-.30*gauss(31,1557,22,10)-.17*gauss(6,1506,14,6)-.25*gauss(0,1471,16,5)
   c*=np.array([1.,.974,.948])**(gauss(41,1524,28,17)+gauss(0,1508,14,13))
   c*=1+.21*gauss(35,1530,18,8)+.22*gauss(6,1525,6,16)
   p[0]*=1+.055*gauss(43,1476,36,23)+q*(.158*gauss(44,1495,36,32)+.104*gauss(31,1465,40,22))
   p[2]-=q*.004*gauss(35,1473,24,18)
   p[1]+=.003*gauss(42,1502,18,14)-.004*q*gauss(37,1497,21,21)
   p[2]+=(.004+.0009*np.sign(p[0]))*gauss(21,1479,12,10)
   c*=1-.18*gauss(22,1481,5,4)-.22*gauss(30,1542,15,5)-.38*gauss(11,1510,4.8,2.7)
   c*=1+.2*gauss(0,1456,12,7)+.21*gauss(8,1567,21,9)
   c*=np.array([1.025,.99,.97])**gauss(37,1524,18,12)
   p[1]-=.004*gauss(0,1454,25,15)+.003*gauss(37,1528,22,12)
   # Relief du sourire et lumière renvoyée par la joue sous la paupière
   p[2]+=.0028*gauss(37,1531,20,16)
   p[1]-=.0021*gauss(31,1526,17,14)
   c*=1+.24*gauss(30,1545,14,2.4)-.21*gauss(32,1539,15,2.8)-.25*gauss(17,1550,6,6)
   c*=1-.28*gauss(28,1561,20,6)+.14*gauss(43,1567,21,5)
   c*=1-.23*gauss(23,1485,4,3)+.29*gauss(3,1475,11,2.4)
   # Joues relevées et sourire plus marqué d’un côté
   c*=1-.15*gauss(47,1548,6,2.4)-.16*gauss(29,1491,5,7)+.21*gauss(30,1496,7,10)
   c*=1+.18*gauss(4,1516,7,6)-.21*gauss(10,1509,5,3)
   c*=1-.24*gauss(26,1559,15,3)+.19*gauss(30,1546,14,2)
   p[1]+=.0027*gauss(23,1487,7,7)
   p[2]+=.002*gauss(34,1515,16,20)
   c=mix(c,col('91473a'),.78*gauss(4,1488,16,5.3))
  if z[i]<1.36:
   # Effet du revers roulé et des saillies de la main sur le pigment.
   c*=1-.24*exp(-((p[2]-1.092)/.036)**2)
   for joint in ['index_01','middle_01','ring_01','pinky_01','thumb_02','index_02','middle_02','ring_02','pinky_02']:
    dist=np.linalg.norm(p-rig.data.bones[joint+('_l' if x[i]>0 else '_r')].head_local[:])
    if dist<.024:c*=np.array([1.025,.99,.97])**exp(-(dist/.015)**2)
   # Plis discrets aux articulations des phalanges
   for doigt in ['thumb','index','middle','ring','pinky']:
    for ph in ['_02','_03']:
     osdoigt=rig.data.bones[doigt+ph+('_l' if x[i]>0 else '_r')]
     offset=p-np.array(osdoigt.head_local)
     if offset.dot(offset)<.00025:
      t=offset.dot(np.array(osdoigt.vector.normalized()))
      c*=1-.38*exp(-((t-.001)/.0025)**2)+.26*exp(-((t+.005)/.004)**2)
   c*=1-.27*sat((p[2]-1.015)/.063)
   c*=np.array([1.,.86,.79])**sat((-p[1]-.18)/.12)
  if i<len(v)-1218:
   if z[i]<1.36:c*=.23+.77*occlusion(i)
   if any(g.group==ongles for g in o.data.vertices[i].groups):
    c=mix(c,col('e9b69b'),.59)
   if z[i]>.88 and z[i]<1.07 and abs(x[i])>.39:
    for nom in ['thumb_01','index_01','middle_01','ring_01','pinky_01']:
     b=rig.data.bones[nom+('_l' if x[i]>0 else '_r')]
     a=np.array(b.head_local)
     d=np.linalg.norm(p-a)
     c*=1+.34*exp(-(d/.008)**2)-.20*exp(-((d-.014)/.004)**2)
     if nom!="thumb_01":
      poignet=np.array(rig.data.bones['hand'+('_l' if x[i]>0 else '_r')].head_local)
      axe=a-poignet
      u=np.dot(p-poignet,axe)/np.dot(axe,axe)
      if 0.<u<1.:
       rayon=np.linalg.norm(p-poignet-u*axe)
       c*=1+sin(pi*u)*(.16*exp(-((rayon-.012)/.004)**2)-.06*exp(-((rayon-.02)/.004)**2))
    c*=1-.14*exp(-((p[1]+.189)/.004)**2)
  if i<len(v)-1218:
   c*=1+.023*sin(i*31.43)+.019*sin(p[0]*463+p[2]*304)*cos(p[1]*418)
  ids[i]=len(V)
  point(p,c,{o.vertex_groups[a.group].name:a.weight for a in o.data.vertices[i].groups})
  if i>=len(v)-1218: C[-1]=(*C[-1][:3],0.)
 for p in o.data.polygons:
  if all(i in ids for i in p.vertices):F.append(tuple(ids[i] for i in p.vertices))
def dessin(q,partie):
 # Mèches et traits sculptés le long de courbes de Bézier, en millimètres.
 def trait(ctrl,large,epais,teinte,normal=(0,-1,0),n=14,m=8,relief=.32):
  a,b,c,d=[Vector(p)*.001 for p in ctrl]
  def section(u,t,i,j):
   v=1-u
   p=a*v**3+b*3*u*v*v+c*3*u*u*v+d*u**3
   if partie=='moustache':
    p.y=-.00085 if m==16 else -.00325
   axe=((b-a)*v*v+(c-b)*2*u*v+(d-c)*u*u).normalized()
   lat=axe.cross(Vector(normal)).normalized()
   r=.001*(.012+sin(pi*u)**.75)*(1.24-.48*u)
   point(p+r*(lat*large*sin(t)+lat.cross(axe)*epais*cos(t)),col(teinte)*(1+relief*(cos(t+.55)+.62*cos(t*4+.4)+.47*sin(6*u))),'head')
  anneaux(n,m,section)
 for s in [-1,1]:
  def ligne(pts,*args,**kwargs):trait([(s*x,y,z) for x,y,z in pts],*args,**kwargs)
  if partie=='moustache':
   ligne([(0,-149,1491),(12,-151,1492),(18,-145,1486),(29,-134,1486+s)],3.15,2.85,'392620',m=16)
   for j in range(7):
    ligne([(1+j*2,-150+j*.39,1491.7-j*.42),(6+j*2,-152+j*.5,1489),(12+j*2,-150+j,1483),(16+j*1.74,-142+1.23*j,1486-.12*j+s)],.9,1.0,'583529' if j%3==0 else '32211c',n=9,m=6)
   continue
  if partie=='cheveux':
   for j in range(5):
    ligne([(61,-89-j*2,1591),(74,-82-j*3,1570),(70,-91-j,1550),(63,-94-j*.6,1546+2*j)],2.3-j*.4,2.4,'412b22' if j%2 else '2b201b',(s,0,0),n=11)
   continue
  # Surface du regard bornée par les deux paupières.
  def oeil(u,t,i,j):
   a=2*u-1;v=(1-cos(t))*.5
   x=29.7+14.6*a;h=max(.001,1-a*a)**.82
   z=1552.3+.6*a+h*((8.85+.35*s-.24*a)*v-3.1)+.52*h*(1-v)*(1+a)
   y=-134.9+2.6*a+2.2*a*a-h*2.7*sin(v*pi)
   r=sqrt((x-29.1+s*.45)**2+(z-1553.48)**2)
   c='ecddc9'
   if r<5.94:c='302021'
   if r<5.15:c='aa6632' if z<1552.4 else '633920'
   if r<3.23:c='191b21'
   if v>.895 or v<.05:c='492a24' if v>.895 else '995e4a'
   iris=col(c)
   if 3.23<r<5.15:
    iris*=.96+.16*sin(26*atan2(z-1553.48,x-29.1+s*.45))+.17*cos(4*r)
   point((x*s*.001,y*.001,z*.001),iris*(.67+.4*sin(v*pi)-.31*v**4)*(1-.24*abs(a)**4),'head')
  anneaux(49,44,oeil)
  boule((s*.029-.00238,-.1384,1.555),(.00115,.0007,.00115),'fff4d5','head',m=10)
  # Le sourcil gauche se soulève légèrement vers la tempe.
  ligne([(15,-135,1551),(23,-139,1560+s*.48),(36,-138,1560+s*.54),(45,-130,1553)],1.04,.91,'372222')
  ligne([(16,-135,1556),(24,-138,1564+s),(35,-137,1563+s),(44,-129,1557)],.46,.49,'905742')
  for k in range(8):
   ligne([(10+k*.52,-142,1564+k*.55+s*.8),(20,-148,1566+k*.62+s),(37,-145,1569+k*.66+s*2.1),(47+k*.72,-128,1561+.38*k+s)],.84,.77,['48271e','30201a','39231a'][k%3],n=12,m=5)
 if partie!='cheveux':return
 # Coupe courte. Progression du sommet vers la ligne d’implantation.
 cran=base+.28*mix(.48*fin,large,q)
 coque=BVHTree.FromPolygons(cran.tolist(),[tuple(f.vertices) for f in o.data.polygons if max(f.vertices)<len(base)-1218 and min(base[k,2] for k in f.vertices)>1.45])
 centre_crane=Vector((0,-.053,1.548))
 def cuir(u,t):
  avant=max(0.,cos(t))
  a=(1-u)*(1.02+.95*(1-cos(t))/2+.03*sin(5*t+.7)+.035*sin(t*2)+.022*cos(13*t))
  a-=.11*exp(-((cos(t)-.02)/.22)**2)*(1-u)
  r=(1+.009*sin(9*t+5*u)+.006*cos(23*t+5*u))*(1-.12*sat((a-1.42)/.55)**2)
  p=Vector((.082*r*sin(a)*sin(t),-.053-.101*r*sin(a)*cos(t),1.548+.111*cos(a)+.002*avant*sin(a)))
  direction=(p-centre_crane).normalized()
  d=coque.ray_cast(centre_crane+direction*.22,-direction,.21)[3]
  if d is not None:
   rayon=.22-d+.0045+.002*sat(u*3)
   p=centre_crane+direction*max(rayon,(p-centre_crane).length)
   p.z+=.0065*sat(u)**2+.005*sin(pi*sat(u))*avant*(1-.6*sin(t))
  return p
 def fond(u,t,i,j):
  p=cuir(u,t)
  inward=(p-Vector((0,-.053,1.548))).normalized()
  p-=inward*.006*exp(-(u/.05)**2)
  point(p,col('38251f')*(.85+.14*sin(t*11+5*u)+.09*sin(23*t+7*u)),'head')
 anneaux(27,104,fond)
 for j in range(78):
  t=2*pi*j/78+.019*sin(2.4*j)
  av=max(cos(t),0.)**3
  depart=.88+.085*sin(2.3*j)
  pointe=-.023-.048*sin(1.7*j)+.06*av+.027*cos(j*2.7)
  def vague(u,v,i,k):
   w=depart*(1-u)+pointe*u
   angle=t+(.54*av-.39*sin(t)+.15*cos(1.7*t))*sin(w*2.7)+.070*sin(6*u+2*t)+.023*sin(9*u+3*j)
   centre=cuir(w,angle)
   normale=(centre-Vector((0,-.053,1.548))).normalized()
   travers=Vector((cos(angle),sin(angle),0))
   forme=.0043*(.014+sin(pi*u)**1.08)*(.96+.19*sin(4*j))
   epaisseur=(.69+.8*av+.18*cos(t*5))*(.21+cos(v))
   pos=centre+forme*(normale*epaisseur+travers*sin(v)*(1.65+.28*sin(3*j)))
   pos-=normale*.002*u**12
   ton=col(['443027','36241f','482e22','3b271f','523629'][j%5])
   point(pos,ton*(.92+.19*cos(4*v+u)+.14*sin(9*u+t)+.11*sin(8*v+2*u)),'head')
  anneaux(17,7,vague)
 # Ondulations brisées au front, asymétrie discrète
 for j,(a,b,c,d,l) in enumerate([
 ((30,-96,1638),(4,-139,1673),(-46,-132,1621),(-66,-88,1581),10),
 ((24,-116,1630),(5,-154,1652),(-53,-143,1621),(-63,-102,1578),9),
 ((26,-116,1628),(4,-163,1620),(-32,-144,1629),(-56,-120,1584),7),
 ((18,-128,1630),(-5,-162,1607),(-37,-139,1618),(-44,-136,1582),4),
 ((30,-107,1637),(53,-127,1634),(65,-103,1599),(64,-91,1564),8),
 ((24,-127,1624),(41,-142,1611),(62,-118,1604),(64,-94,1575),6),
 ((28,-105,1633),(12,-158,1620),(2,-144,1613),(-21,-145,1594),5)]):
  norm=(.35 if d[0]>0 else -.35,-1,.42)
  trait([a,b,c,d],l*.85,l*.60,['473025','3f2a22','503225'][j%3],norm,n=19,m=11,relief=.24)
  for k in [-1,1]:
   path=[a,(b[0]+k*3,b[1]-l*.66,b[2]+l*.45),(c[0]+k*l*.5,c[1]-l*.83,c[2]+k*2),(d[0]+k*3,d[1],d[2]+6*sin(j+k))]
   trait(path,.74,.57,'654333' if k>0 else '35201b',norm,n=16,m=5)

 # Fines mèches de transition sur le front et les deux tempes
 for j in range(10):
  a=(22-2*j,-116+3*j,1622+j*4)
  b=(-10-3*j,-156+j*2,1663+11*sin(j*2)+j)
  c=(-60-2*j,-148+j*4,1624+3*j)
  d=(-59-j,-94+j*3,1574+4*j+4*sin(j))
  trait([a,b,c,d],3.4+sin(j*3),2.65,['4a3023','3d261c','543825'][j%3],(-.6,-1,.4),n=18,m=7,relief=.24)
 for j in range(7):
  trait([(18,-127,1625+j*3),(-7,-164,1616+j*4),(-39-j,-137,1617+2*j),(-41-3*j,-126+j,1584+7*sin(j*2))],.95+.6*cos(j*3),.82,'503227' if j%2 else '33201a',n=16,m=5)
 for s in [-1,1]:
  for j in range(4):
   trait([(s*48,-110,1618+j*4),(s*77,-110+j*2,1614),(s*76,-82,1578+3*j),(s*69,-74,1556+4*j)],2.3+.64*j,2.4,['3a251f','503125'][j%2],(s,-.4,.2),n=13,m=6)
def portrait(q):dessin(q,'portrait')
def cheveux(q):dessin(q,'cheveux')
def moustache(q):
 # Recaler les deux ailes entre le nez et la lèvre, sur la peau sculptée.
 peau=bpy.data.meshes['humain']
 appui=BVHTree.FromPolygons([v.co[:] for v in peau.shape_keys.key_blocks[q].data],[tuple(f.vertices) for f in peau.polygons])
 dessin(q,'moustache')
 for i,(x,y,z) in enumerate(V):
  z+=.0089-.002*(abs(x)/.029)**2
  hit=appui.ray_cast((x,-.21,z),(0,1,0),.14)[0]
  assert hit is not None
  V[i]=(x,hit.y+y,z)
mat=bpy.data.materials.new('Pigments');mat.use_nodes=True
nt=mat.node_tree;bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.88
vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name='Pigment';nt.links.new(vc.outputs[0],bs.inputs[0])
bpy.ops.object.select_all(action='DESELECT');rig.select_set(True)
for fn in [humain,portrait,cheveux,moustache,tunique,bas]:
 for q in (0,1):
  V=[];W=[];C=[];F=[];fn(q)
  if not q:
   m=bpy.data.meshes.new(fn.__name__);m.from_pydata(V,[],F);m.update()
   g=bpy.data.objects.new(fn.__name__.capitalize(),m);bpy.context.collection.objects.link(g)
   g.parent=rig;g.modifiers.new('Squelette','ARMATURE').object=rig
   for b in rig.data.bones:g.vertex_groups.new(name=b.name)
   for i,w in enumerate(W):
    for k,v in w.items():
     if v>0 and k in g.vertex_groups:g.vertex_groups[k].add([i],v,'REPLACE')
   m.materials.append(mat)
   m.color_attributes.new(name='Pigment',type='FLOAT_COLOR',domain='POINT').data.foreach_set('color',np.array(C,'f').ravel())
   for p in m.polygons:p.use_smooth=True
   g.shape_key_add(name='Basis');g.select_set(True)
  else:
   assert len(V)==len(m.vertices)
   g.shape_key_add(name='Fort').data.foreach_set('co',np.array(V,'f').ravel())
 # Deuxième sculpture de tête complète. Déformer conjointement les traits et leurs appuis.
 if fn in [humain,portrait,cheveux,moustache]:
  P=np.array([v.co[:] for v in m.vertices])*1000
  x,y,z=P.T.copy();a=np.abs(x)
  def zone(cx,cz,rx,rz):
   return np.exp(-((a-cx)/rx)**2-((z-cz)/rz)**2)*np.clip((-y-54)/63,0,1)
  P[:,0]+=x*(.092*zone(44,1468,37,29)-.105*zone(50,1528,24,23)+.31*zone(6,1513,12,16)+.12*zone(16,1486,15,10)-.10*zone(29,1550,20,18))
  P[:,1]+=-8*zone(0,1519,11,21)+4*zone(28,1553,17,9)-6*zone(0,1459,23,17)-4*zone(36,1533,21,10)-3*zone(24,1565,24,7)
  P[:,2]+=-8*zone(0,1455,48,25)-4*zone(4,1509,16,14)-1.6*zone(18,1566,18,8)+.8*zone(42,1555,14,9)-1.8*zone(22,1486,13,9)
  if fn==cheveux:
   # Front plus dégagé, tempes relevées et implantation distincte.
   k=np.clip((z-1530)/50,0,1)*np.clip((-y-52)/43,0,1)
   P[:,2]+=k*(9+10*np.exp(-((a-45)/17)**2))*np.clip((1650-z)/54,0,1)
   P[:,1]+=k*5*np.clip((z-1594)/35,0,1)
  P[:,0]+=x*(.085*zone(40,1538,25,11)-.07*zone(24,1484,13,9))
  P[:,2]-=2.2*zone(21,1548,20,6)
  g.shape_key_add(name='VisageB').data.foreach_set('co',np.array(P*.001,'f').ravel())
o.select_set(False)
o.hide_set(True)
o.hide_render=True
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath("source/Humain-V3.blend"),compress=True,copy=True)
bpy.ops.export_scene.gltf(filepath=os.path.abspath('atelier.glb'),export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='NLA_TRACKS',export_morph=True,export_morph_normal=True,export_skins=True,export_yup=True,export_apply=False)
