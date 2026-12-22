import numpy as np
exec(open('prepare.py').read().split('g,b=read')[0])
g,b=read('../Vision14/jeu/atelier.glb')
def arr(i):
 a=g['accessors'][i];v=g['bufferViews'][a['bufferView']]
 return np.frombuffer(b,dtype='<f4',offset=v.get('byteOffset',0)+a.get('byteOffset',0),count=a['count']*(16 if a['type']=='MAT4' else 3)).reshape(a['count'],-1)
skin=g['skins'][0]
bones={g['nodes'][j]['name']:np.linalg.inv(mat.reshape(4,4).T)[:3,3] for j,mat in zip(skin['joints'],arr(skin['inverseBindMatrices']))}
for k in ('lowerarm_l','hand_l','foot_l'):print(k,bones[k])
from numpy import exp,sin,cos,abs
def data(i):
 a=g['meshes'][i]['primitives'][0]['attributes']
 v=arr(a['POSITION'])
 return v,arr(a['COLOR_0']),v[:,0],v[:,1],v[:,2]
v,c,x,y,z=data(2)
X,Y=abs(x)*1000,y*1000
def spot(a,b,w,h):
 return exp(-((X-a)/w)**2-((Y-b)/h)**2)*np.clip((z-.069)/.045,0,1)
# Plans du visage, arcade, pommette, creux des lèvres, philtrum.
f=1+.17*spot(35,1534,21,10)-.17*spot(33,1542,14,4)-.21*spot(20,1558,17,5)
f+=.31*spot(3,1525,6,16)-.23*spot(12,1524,5,13)-.52*spot(10,1509,4,2.7)
f-=.25*spot(3,1503,3,5)+.28*spot(1,1480,16,4)+.32*spot(23,1490,4,3)
f+=.15*spot(3,1468,18,7)-.16*spot(50,1498,19,18)-.2*spot(45,1599,39,13)
c*=f[:,None]
c*=1+spot(2,1492,21,6)[:,None]*[.04,-.26,-.22]
c*=1+spot(43,1524,23,10)[:,None]*[.04,-.045,-.02]
v[:,1]+=(.0017+.0009*np.sign(x))*spot(22,1490,10,7)
v[:,2]+=.0016*spot(34,1530,18,10)-.001*spot(49,1500,15,12)
v,c,x,y,z=data(1)
c*=(.88+.62*exp(-((y-1.621-.28*x)/.018)**2)*(.72+.28*sin(390*y-220*x+120*z))+.12*sin(x*210+y*165-z*55))[:,None]
v,c,x,y,z=data(5)
# Traction de la ceinture et plis divergents vers les aisselles.
a=abs(x)
def pli(h,w):
 t=(y-h)/w
 return .32*exp(-(t-1.08)**2)-.43*exp(-(t+.3)**2)
k=exp(-((a-.097)/.074)**2)*np.clip((z-.02)/.05,0,1)
plis=pli(1.015+.25*a+.015*sin(23*x),.012)+pli(1.040+.47*a+.018*sin(19*x),.011)+pli(1.128+.72*a-.02*sin(17*x),.014)
c*=(1+.78*k*plis-.25*exp(-((y-.91)/.013)**2)-.24*exp(-((y-1.37)/.027)**2)*exp(-(x/.087)**2))[:,None]
v[:,2]+=.007*k*plis
v,c,x,y,z=data(0)
a=abs(x)
c*=(1-.22*exp(-((y-.702)/.036)**2)-.29*exp(-((y-.232)/.024)**2)+.55*pli(.45+.44*(a-.16),.012)+.44*pli(.418-.32*(a-.16),.013))[:,None]
for m in g['meshes']:
 i=m['primitives'][0]['attributes']['POSITION'];v=arr(i)
 g['accessors'][i].update(min=v.min(0).tolist(),max=v.max(0).tolist())
save('jeu/atelier.glb',g,b)
