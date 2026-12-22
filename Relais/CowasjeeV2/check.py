from scipy.spatial import cKDTree
exec(open('patron.py').read().split('P=[];C=[]')[0])
v,c,n,j,w,f=skinparts[1]
def main(s):
 mask=(v[:,0]*s>.4)&(v[:,1]<1.04)
 a=j[mask].astype(int);t=w[mask]
 m=V([offsets.get(k,(np.eye(3),None))[0] for k in names])
 d=V([offsets.get(k,(None,np.zeros(3)))[1] for k in names])
 return np.einsum('nkij,nk,nj->ni',m[a],t,v[mask])+np.einsum('nki,nk->ni',d[a],t)
a,b=main(1),main(-1)
xs=np.linspace(-.074,.074,300)
cane=V([xs,.887-.021*(xs/.074)**4,xs*0+.299]).T
for hand in (a,b):
 dist,k=cKDTree(cane).query(hand)
 gap=dist-.019*(.06+.94*sin(pi*k/299)**.23)
 print('écart canne mm',np.round(gap.min()*1000,2),'contact',np.sum(gap<.002),'min',hand[gap.argmin()])
print('contacts mains',np.sum(cKDTree(a).query(b)[0]<.002))
mask=(v[:,0]<-.4)&(v[:,1]<1.04)
m=V([offsets.get(k,(np.eye(3),None))[0] for k in names])
normal=np.einsum('nkij,nk,nj->ni',m[j[mask]],w[mask],n[mask])
for dy in [0]:
 x=a+[0,dy,0];dist,ix=cKDTree(b).query(x)
 delta=np.sum((x-b[ix])*normal[ix],axis=1)
 print(dy,np.round(min(delta[dist<.018]),4),np.sum(delta[dist<.018]<-.001),np.sum(dist<.002))
