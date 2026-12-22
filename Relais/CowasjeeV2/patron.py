import numpy as np
exec(open('../Vision15/prepare.py').read().split('g,b=read')[0])
g,b=read('../Vision15/jeu/atelier.glb')
def arr(i):
 a=g['accessors'][i];v=g['bufferViews'][a['bufferView']]
 return np.frombuffer(b,dtype='<f4',offset=v.get('byteOffset',0)+a.get('byteOffset',0),count=a['count']*(16 if a['type']=='MAT4' else 3)).reshape(a['count'],-1)
skin=g['skins'][0]
bones={g['nodes'][j]['name']:np.linalg.inv(mat.reshape(4,4).T)[:3,3] for j,mat in zip(skin['joints'],arr(skin['inverseBindMatrices']))}
from scipy.spatial.transform import Rotation as R
from scipy.interpolate import PchipInterpolator as spline
from numpy import sin,cos,pi,exp,sqrt
import random
random.seed(8)
rng=random.uniform
V=np.array
def unit(v):return v/np.linalg.norm(v)
def frame(x,y):
 x=unit(x);z=unit(np.cross(x,y));return np.column_stack((x,np.cross(z,x),z))
def col(h):return (V(list(bytes.fromhex(h)))/255.)**2.2
def sat(a):return np.clip(a,0,1)
names=list(bones)
offsets={}
def pose(k,m,o):
 offsets[k]=(m,o-m@bones[k])
def arm(s):
 side='_l' if s>0 else '_r'
 a,e,w=['%s'%j+side for j in ('upperarm','lowerarm','hand')]
 A,B,C=[bones[k] for k in (a,e,w)]
 D=V([s*.088 if s==1 else -.071,.978 if s==1 else .930,.302 if s==1 else .235])
 if s==1:D+=V([-.00544865,-.00402777,.01370948])
 u=unit(D-A);l=np.linalg.norm(D-A);l1=np.linalg.norm(B-A);l2=np.linalg.norm(C-B)
 d=(l*l+l1*l1-l2*l2)/(2*l)
 out=V([s*1.,-.35,-.21]);E=A+u*d+unit(out-u*(u@out))*sqrt(l1*l1-d*d)
 for k,x,y,p in [(a,B-A,E-A,A),(e,C-B,D-E,E)]:
  pose(k,R.align_vectors([unit(y)],[unit(x)])[0].as_matrix(),p)
 F=frame(bones['middle_01'+side]-C,bones['index_01'+side]-bones['pinky_01'+side])
 H=frame(V([-s,-.26 if s==1 else -.025,.60 if s==1 else 1.65]),V([-s*.5,0,-1]))@F.T
 if s==1:H=R.from_rotvec([-.04162452,.06273986,-.06294072]).as_matrix()@R.from_rotvec([-.02,-.08,-.13]).as_matrix()@H
 pose(w,H,D)
 for digit in ['index','middle','ring','pinky','thumb']:
  prev=w;m=H
  for i in [1,2,3]:
   k=digit+'_0'+str(i)+side
   origin=m@bones[k]+offsets[prev][1]
   ang=((({'index':[11,25,14],'middle':[17,29,18],'ring':[22,33,16],'pinky':[25,35,18]}.get(digit)) if s==1 else [13,38,30]) if digit!='thumb' else [-14,-10,-6])[i-1]
   m=R.from_rotvec((R.from_rotvec([-.04162452,.06273986,-.06294072]).as_matrix()@R.from_rotvec([-.02,-.08,-.13]).as_matrix() if s==1 else np.eye(3))@unit(V([.5,0,s]))*np.radians(ang)).as_matrix()@m
   pose(k,m,origin);prev=k
 print(side,E,D,origin)
 return A,E,D
arms={s:arm(s) for s in [-1,1]}
def raw(i,dim,dtype):
 a=g['accessors'][i];v=g['bufferViews'][a['bufferView']]
 return np.frombuffer(b,dtype=dtype,offset=v.get('byteOffset',0),count=a['count']*dim).reshape(-1,dim).copy()
def part(i):
 p=g['meshes'][i]['primitives'][0];a=p['attributes']
 v,c,n=[arr(a[k]).copy() for k in ['POSITION','COLOR_0','NORMAL']]
 j=raw(a['JOINTS_0'],4,'u1');w=raw(a['WEIGHTS_0'],4,'f4')
 f=raw(p['indices'],1,'u2').reshape(-1,3)
 return v,c,n,j,w,f
skinparts=[]
for i in [0,2,4]:
 v,c,n,j,w,f=part(i)
 x,y,z=v.T;X=abs(x)*1000;Y=y*1000
 if i==0:
  c[y>.179]*=[1.32,1.48,1.71]
  c[(y<.235)&(y>.145)]*=[3.5,3.7,3.8]
  c[y<.127]*=[.85,.78,.72]
  c[(y>.05)&(y<.074)]*=1.33
 else:
  def G(a,h,r,t):return exp(-((X-a)/r)**2-((Y-h)/t)**2)*sat((z-.045)/.05)
  if i==2:
   # Éliminer les faces masquées sous les manches longues
   f=f[~np.all((abs(x[f])>.18)&(y[f]>1.042),axis=1)]
   c*=[.81,.81,.82]
   c*=(1-.24*G(25,1585,27,1.4)-.21*G(34,1580,16,1.6)-.28*G(8,1572,2,6)-.26*G(48,1544,14,2)-.14*G(45,1536,12,2)+.18*G(38,1530,18,3))[:,None]
   c*=(1-.18*sat((1.04-y)/.08)*exp(-((y-.982)/.025)**2))[:,None]
   c*=(1+.18*G(47,1528,17,10)+.11*G(8,1576,19,6)-.28*G(38,1538,22,4)-.21*G(54,1543,9,3)-.35*G(19,1511,6,6)-.28*G(14,1505,7,3)-.3*G(6,1565,3,7))[:,None]
   x*=1+.047*G(48,1519,28,21)
   z+=.005*G(40,1526,21,14)+.004*G(7,1516,10,14)-.003*G(32,1536,23,5)
   y-=.003*G(4,1513,13,9)
   c*=(1-.20*G(32,1536,18,3)+.21*G(30,1532,18,5)-.20*G(51,1545,9,2)-.20*G(27,1582,20,1.8))[:,None]
   c*=(1-.31*G(31,1557,24,10)-.25*G(32,1538,19,4)-.27*G(15,1510,7,6)-.28*G(29,1498,3,14)-.32*G(10,1592,83,10))[:,None]
   x*=1+.17*G(47,1491,44,40)+.11*G(10,1516,9,13)+.39*exp(-((y-1.413)/.048)**2)
   z+=.011*G(4,1520,12,24)+.006*G(39,1510,25,22)+.007*G(32,1566,26,9)
   y-=.006*G(5,1515,10,9)
  x*=1+.083*sat((y-1.405)/.04)
 skinparts.append((v,c,n,j,w,f))
P=[];C=[];J=[];F=[]
def grid(n,m,fn,bone,loop=True):
 start=len(P)
 for i in range(n):
  for j in range(m):
   u=i/(n-1);t=j/(m if loop else m-1)
   p,c=fn(u,t*2*pi)
   k=bone(u) if callable(bone) else bone
   if k in offsets:
    rot,d=offsets[k];p=rot.T@(p-d)
   P.append(p);C.append(c);J.append(names.index(k))
   if i and (j or loop):
    b1=start+i*m+j;b0=start+i*m+(j-1)%m
    F.extend([(b0-m,b0,b1),(b0-m,b1,b1-m)])
def tube(path,r,color,k='head',steps=16,m=9):
 path=V(path);sp=spline(np.linspace(0,1,len(path)),path);df=sp.derivative()
 def fn(u,t):
  axis=unit(df(u));e=unit(np.cross(axis,[0,1,0] if abs(axis[1])<.94 else [0,0,1]));h=np.cross(axis,e)
  return sp(u)+(r(u) if callable(r) else r)*(e*cos(t)+h*sin(t)),color(u,t) if callable(color) else color
 grid(steps,m,fn,k)
def lathe(profiles,color,k='head',m=72):
 def fn(u,t):
  y,a,b,z=profiles[round(u*(len(profiles)-1))]
  return [a*sin(t),y,z+b*cos(t)],color(u,t) if callable(color) else color
 grid(len(profiles),m,fn,k)
# Pagri en soie noire, couronne inclinée
def pagri(u,t):
 a,b,z,y=cap(u)
 f=.84+.16*cos(2*t+.2)+.055*sin(69*t+70*u)+.07*cos(81*t-70*u)+rng(-.07,.07)
 band=1-.39*exp(-((u-.206)/.013)**2)+.16*exp(-((u-.23)/.014)**2)
 return [a*sin(t),y+b*.216*cos(t)-.004*sin(t),z+b*cos(t)],col('302e2e' if u<.212 else '3b3736')*f*band
cap=spline([0,.025,.07,.19,.207,.23,.5,.75,.84,.9,.965,1],V([[.095,.108,.028,1.586],[.097,.110,.028,1.588],[.098,.110,.027,1.595],[.096,.11,.025,1.613],[.094,.109,.024,1.615],[.096,.11,.023,1.619],[.091,.108,.003,1.663],[.087,.105,-.017,1.705],[.085,.102,-.02,1.716],[.08,.098,-.021,1.722],[.062,.081,-.022,1.728],[0,0,-.022,1.731]]))
grid(60,144,pagri,'head')
# Barbe et mèches
def cheveux(u,t):
 a=.84+.10*sin(pi*u)+(.12 if u<.6 else .12*exp(-((u-.6)/.28)**2))
 t=1.03+t*.672
 ext=sin((t-1.03)/4.22*pi)
 r=.0017*cos(28*t+3*sin(6*u))+.0015*sin(51*t+5*u)
 l=1.551-.060*ext+.004*sin(12*t)+.035*exp(-((ext-.32)/.21)**2)
 y=l+(1.606-l)*u
 return V([(.087+r)*a*sin(t),y,.038+(.099+r)*a*cos(t)+.03*(1-u)**3]),col('52443e')*(.85+.22*sin(t*53+7*u)+.21*cos(87*t+6*u))
grid(40,190,cheveux,'head',False)
for s in [-1,1]:
 for i in range(32):
  q=i/31
  path=[[s*.058,1.610-.024*q,.105],[s*.078,1.586-.024*q,.090],[s*.082,1.580-.020*q,.062],[s*.083,1.574-.008*q,.043]]
  tube(path,lambda u:.0019*(1-u**3)+.0001,col(random.choice(['6b574c','4b3b35','9f8875','433531'])),steps=9,m=6)
def beard(u,t):
 t=(t-pi)*(.47+.06*u)
 a=abs(t)/1.48
 top=1.477+.062*a**2+.002*sin(18*t)+.009*exp(-((a-.34)/.19)**2)
 y=top-(top-1.429-.043*a**3)*u
 r=1-.25*u**4-.10*u*a+.035*sin(3.14*u)+.005*cos(27*t+4*u)+.004*cos(47*t-2*u)
 z=.056+(.105-.014*u**3)*cos(t)*r--.006*a*u
 x=(.084+.003*u)*r*sin(t)
 return V([x,y,z]),col('887870')*(1.10+3.95*u**2+.95*exp(-((a-.19)/.19)**2)*u+.14*sin(83*t+4*u)+.09*sin(54*t-2*u))
grid(32,185,beard,'head',False)
# Sous le menton
grid(8,110,lambda u,t:(beard(1,t)[0]*(1-u)+u*V([0,1.442,.05]),col("594e44")),"head",False)
for i in range(440):
 t=rng(.01,2*pi-.01);q=rng(-.035,.93)
 a=abs(t-pi)/pi
 curl=rng(.028,.093)
 path=[]
 for j,u in enumerate(np.linspace(q,min(1.02,q+rng(.16,.28)),6)):
  T=t+curl*sin(8*u+i)+.09*(pi-t)*u
  v=beard(u,T)[0]+V([sin((T-pi)*.47),0,cos((T-pi)*.47)])*(.0001+.0024*sin(pi*j/5))
  path.append(v)
 tone=rng(.54,1.33)*(.60+.9*q+.34*exp(-((a-.16)/.19)**2))
 tube(path,lambda u:.00081*sin(pi*u)**.65+.00003,col(random.choice(['908073','a79784','c4b099','998a7d','72645d']))*tone,steps=6,m=4)
for s in [-1,1]:
 for j in range(26):
  q=j/25
  tube([[s*.081,1.535,.074],[s*(.079+.003*q),1.515,.064+q*.025],[s*(.072+.008*q),1.489,.079+.021*q],[s*.067,1.47,.077+.017*q]],lambda u:.0035*sin(pi*u)+.0001,col(random.choice(['6b574c','4b3b35','9f8875','433531'])),steps=9,m=5)
 for j in range(20):
  q=j/19
  tube([[s*.081,1.56,.082+q*.008],[s*.085,1.535,.078+.014*q],[s*.079,1.509,.074+.024*q],[s*.075,1.49,.08+.022*q]],lambda u:.002*(1-u*u)+.0001,col(random.choice(['6b574c','4b3b35','9f8875','433531'])),steps=10,m=6)
 for i in range(30):
  q=i/29
  tube([[s*.00015,1.501-.010*q,.155],[s*.017,1.502-.015*q,.161],[s*.035,1.495-.011*q,.156],[s*.054,1.491-.004*q,.141],[s*(.058+.004*q),1.498+.004*q,.128]],lambda u:.0029*(1-u**2)+.0001,col(random.choice(['342827','55453d','796557','382924']))*rng(.88,1.2),steps=14,m=5)
 for i in range(15):
  q=i/14
  tube([[s*(.008+.009*q),1.561+.003*q,.143],[s*.033,1.569+.005*q,.149],[s*.051,1.568+.005*q,.136],[s*.066,1.557+rng(-.002,.002),.112]],lambda u:.0018*(1-u**3)*(.46+.54*sin(3.5*u))+.00009,col(random.choice(['43312a','2d211b','61473a'])),steps=10,m=5)
 # Ombres en arc sous la paupière et plis d’expression
 for j in range(1):
  tube([[s*.019,1.542-.003*j,.139],[s*.032,1.539-.003*j,.136],[s*.047,1.539-.004*j,.133],[s*.058,1.543-.005*j,.124]],lambda u:.00031*sin(pi*u)+.00002,col('b77c60'),steps=14,m=5)
 # Lunettes
 gold=lambda u,t:col('c89351')*(.86+.5*cos(t)+.47*sin(19*u))
 tube([[s*(.035+.026*cos(t)),1.545+.018*sin(t),.157-.007*cos(t)] for t in np.linspace(0,2*pi,65)],.00098,gold,steps=68)
 tube([[s*.061,1.545,.151],[s*.075,1.547,.143],[s*.087,1.552,.052],[s*.086,1.534,.036]],.00113,gold)
tube([[-.01,1.551,.163],[0,1.554,.166],[.01,1.551,.163]],.0014,col('c7985d'))
iv=col('f5e6ca');edge=col('c3a78a')
sec=V([[.40,.248,.197,.028],[.58,.241,.194,.026],[.9,.229,.207,.024],[1.04,.235,.21,.028],[1.16,.22,.172,.025],[1.29,.226,.138,.016],[1.334,.215,.122,.016],[1.370,.122,.091,.017],[1.402,.057,.055,.02]])
body=spline(sec[:,0],sec[:,1:])
def coat(y,t):
 a,b,z=body(y)
 r=.002*sin(12*t-3*y)+.002*sin(21*t+4*y)
 d=(.004*sin(18*t+2*y)+.003*cos(9*t-4*y))*sat((1.04-y)*3)
 f=sin(49*y+4*sin(2*t)+1.2*sin(6*t+y))*exp(-((y-1.02)/.16)**2)
 t0=(t+pi)%(2*pi)-pi
 fold=0
 for height,width,slope in [(.69,.023,.24),(.77,.016,.32),(.88,.019,.17),(1.116,.016,-.16),(1.225,.013,.21)]:
  q=(y-height-.095*(t0+.03)**2-slope*t0*.24)/width
  fold+=(.007*exp(-q*q)-.006*exp(-((q+1.48)/1.1)**2))*exp(-((t0-.23)/.74)**2)
 r+=d+.001*f+.65*fold-.008*exp(-((y-1.18)/.074)**2)*sin(t)**8
 return V([(a+r)*sin(t),y,z+(b+r)*cos(t)])
def panel(u,t):
 y=.40+1.002*u
 p=coat(y,t)
 shade=.83+8*(p[2]-body(y)[2]-body(y)[1]*cos(t))+.06*sin(21*t+4*y)
 shade-=.23*sin(t)**8*exp(-((y-1.18)/.19)**2)+.18*exp(-((y-1.4)/.032)**2)+.12*exp(-((y-.959)/.083)**2)*exp(-((p[0])/.137)**2)
 fold=sin(52*y+14*cos(t+.43)+1.2*sin(4*t))*exp(-((y-.94)/.22)**2)
 return p,iv*(shade+.012*fold-.21*exp(-((t-5.73)/.043)**2))
def torso(u):return 'spine_03' if u>.69 else ('spine_01' if u>.56 else 'pelvis')
grid(105,124,panel,torso)
def neck(u,t):
 t=.014+.05*u*u+t*(.995-.016*u*u)
 y=1.372+.057*u-.003*cos(t)-.004*exp(-((min(t,2*pi-t))/.19)**2)
 a=.096-.017*u+.036*(1-u)**5
 return V([a*sin(t),y,.02+(a*.42+.047)*cos(t)]),iv*(.80+.08*sin(4*t)+.06*u)
grid(12,86,neck,'neck_01',False)
for u in [.035,.935]:
 path=[neck(u,t)[0]+[.0005*sin(t),0,.0006*cos(t)] for t in np.linspace(0,2*pi,104)]
 tube(path,.0013,edge,'neck_01',steps=114)
for y in [.408,.415]:
 tube([coat(y,t)*V([1.006,1,1.006]) for t in np.linspace(0,2*pi,120)],.00125,edge,'pelvis',steps=144)
for d in [0,.005]:
 path=[coat(y,-.55*sat((1.372-y)/.085))+[d,0,.002] for y in np.linspace(.40,1.372,130)]
 tube(path,.003,edge if not d else iv,'spine_01',steps=146)
for y in [1.324,1.245,1.166,1.087,1.008,.839]:
 p=coat(y,-.55)+[0,0,.006]
 for sign in [-1,1]:
  tube([p+V([sign*(.014+.013*cos(t)),.003*sin(t),sign*.0069*(1+cos(t))]) for t in np.linspace(0,2*pi,23)],.0024,iv,'spine_03',steps=24)
 tube([p+V([0,h,.005]) for h in [-.008,0,.008]],lambda u:.009*sin(pi*u),iv*.82,'spine_03',steps=10)
for s in [-1,1]:
 A,E,D=arms[s]
 side='_l' if s==1 else '_r'
 # Drap de manche avec plis de compression
 def sleeve(u,t):
  h=u*2.215-.195
  axis=unit((E-A)*(1-sat((h-.68)/.62))+(D-E)*sat((h-.68)/.62))
  e=unit(np.cross(axis,[0,0,1]));f=np.cross(axis,e)
  centre=A+(E-A)*h if h<1 else E+(D-E)*(h-1)
  centre=centre+V([s*.011,-.012,-.018])*exp(-((h-.56)/.55)**2)
  pleat=sin(28*h+2*cos(5*h+2*t)+2*sin(3*t+h)+2*sin(t))*exp(-((h-1)/.42)**2)
  r=(.080-.017*h+.004*sin(6*t+4*h)+.0041*pleat)*sqrt(1-min(1.,min(0.,h/.195)**2))
  if h>1.71:r=.046-.006*(h-1.71)+.0015*cos(30*(h-1.71))
  return centre+r*(e*cos(t)+f*sin(t)),iv*(.9+.08*pleat+.046*sin(6*t+4*h)-.38*exp(-((h-1.71)/.018)**2)-.24*exp(-((h-1.76)/.014)**2)-.14*exp(-((h-1.96)/.009)**2))
 grid(90,44,sleeve,lambda u:('upperarm' if u<.55 else 'lowerarm')+side)
 # doublure des poignets
 grid(3,44,lambda u,t:(E+(D-E)*1.02+(sleeve(1,t)[0]-(E+(D-E)*1.02))*(1-.47*u),edge*(1-.48*u)), 'lowerarm'+side)
 for h0 in [.885,.988]:
  path=[sleeve((h0+1.195)/2.215,t)[0] for t in np.linspace(0,2*pi,49)]
  tube(path,.0019,edge,'lowerarm'+side,steps=54,m=6)
 # Liseré de semelle et laçage sur le cou-de-pied
 foot='foot'+side
 tube([[s*(.181+.0072*cos(t))+.0499*sin(t),.018,.0776+.1175*cos(t)] for t in np.linspace(0,2*pi,67)],.00165,col('9a6037'),foot,steps=68,m=6)
 for i in range(4):
  y=.076+.009*i
  for d in [-1,1]:
   path=[]
   for a in np.linspace(-1,1,7):
    h=y+.004*a*d
    z=.147-(h-.070)*1.53-.004*a*a
    path.append([.188*s+.017*a,h,z+.002])
   tube(path,.0018,col('43291e'),foot,steps=8,m=6)
wood=col('583528')
tube([[0,0,.299],[0,.888,.299]],lambda u:.009+.004*u,wood,'Root')
for y in [0,.807,.82]:
 tube([[0,y,.299],[0,y+(.032 if y==0 else .009),.299]],.0136,col('ce9249'),'Root')
tube([[x,.887-.021*(x/.074)**4,.299] for x in np.linspace(-.074,.074,15)],lambda u:.019*(.06+.94*sin(pi*u)**.23),wood,'Root',steps=35,m=20)
# Export V3 avec les groupes de sommets du squelette d'origine
P=V(P);F=V(F)[:,::-1];C=V(C)
C*=np.random.default_rng(16).uniform(.946,1.054,(len(C),1))
N=np.zeros_like(P)
nr=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]])
for i in range(3):np.add.at(N,F[:,i],nr)
N/=np.maximum(1.e-10,np.linalg.norm(N,axis=1)[:,None])
skinparts.append((P,C,N,np.column_stack([J]+[np.zeros(len(J))]*3),np.tile([1,0,0,0],(len(J),1)),F))
exec(open("bake.py").read())
ib=arr(skin['inverseBindMatrices']).copy()
g['nodes']=g['nodes'][:53]+[g['nodes'][59]]
g['nodes'][53]['children']=[52];g['scenes'][0]['nodes']=[53]
g.update(animations=[],accessors=[],bufferViews=[],meshes=[],materials=[{'doubleSided':True}]);b=bytearray()
def put(data,typ,dtype='f4',bounds=False):
 a=np.ascontiguousarray(data,dtype=dtype)
 desc=dict(bufferView=len(g['bufferViews']),count=len(a),type=typ,componentType={'f4':5126,'u1':5121,'u4':5125}[dtype])
 if bounds:desc.update(min=a.min(0).tolist(),max=a.max(0).tolist())
 g['bufferViews'].append(dict(buffer=0,byteOffset=len(b),byteLength=a.nbytes));b.extend(a.tobytes());b.extend(bytes(-len(b)%4))
 g['accessors'].append(desc);return len(g['accessors'])-1
skin['inverseBindMatrices']=put(ib,'MAT4')
for i,(v,c,n,j,w,f) in enumerate(skinparts):
 name=['Bas','Humain','Portrait','Dagli'][i]
 a=dict(POSITION=put(v,'VEC3',bounds=True),COLOR_0=put(c.clip(0,1),'VEC3'),NORMAL=put(n,'VEC3'),JOINTS_0=put(j,'VEC4','u1'),WEIGHTS_0=put(w,'VEC4'))
 g['meshes'].append(dict(name=name,primitives=[dict(attributes=a,indices=put(f.flatten(),'SCALAR','u4'),material=0)]))
 g['nodes'][53]['children'].append(len(g['nodes']));g['nodes'].append(dict(name=name,mesh=i,skin=0))
anim=dict(name='Attente',channels=[],samplers=[])
times=put(V([[0.],[1.]]),'SCALAR',bounds=True)
rest=np.linalg.inv(ib.reshape(-1,4,4).transpose(0,2,1))
for k,(rot,d) in offsets.items():
 idx=skin['joints'][names.index(k)]
 parent=next(n for n in g['nodes'] if idx in n.get('children',[]))['name']
 base=rest[names.index(parent),:3,:3]
 prev=offsets.get(parent,(np.eye(3),None))[0]@base
 quat=R.from_matrix(prev.T@rot@rest[names.index(k),:3,:3]).as_quat()
 anim['channels'].append(dict(sampler=len(anim['samplers']),target=dict(node=idx,path='rotation')))
 anim['samplers'].append(dict(input=times,output=put([quat,quat],'VEC4')))
g['animations']=[anim]
save('jeu/Cowasjee.glb',g,b)
