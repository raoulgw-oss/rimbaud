import ctypes
def bake():
 pv=[];nv=[];indices=[];base=0
 matrices=V([offsets.get(k,(np.eye(3),None))[0] for k in names])
 delta=V([offsets.get(k,(None,np.zeros(3)))[1] for k in names])
 for v,c,n,j,w,f in skinparts:
  j=j.astype(int)
  mat=np.einsum('nkij,nk->nij',matrices[j],w)
  pv.append(np.einsum('nij,nj->ni',mat,v)+np.einsum('nki,nk->ni',delta[j],w))
  nv.append(np.einsum('nij,nj->ni',mat,n))
  indices.append(f.astype(int)+base);base+=len(v)
 pts,normal,tri=[np.ascontiguousarray(np.vstack(l),dtype=d) for l,d in zip([pv,nv,indices],['f4','f4','u4'])]
 ao=np.zeros(len(pts),dtype='f4')
 ctypes.CDLL('./ombre.so').bake(len(pts),len(tri),*[ctypes.c_void_p(a.ctypes.data) for a in (pts,normal,tri,ao)])
 base=0
 for i,(v,c,n,j,w,f) in enumerate(skinparts):
  o=ao[base:base+len(v)]
  k=[1.6,1.22,.28,1.58][i]
  c*=np.exp(-k*o[:,None]*V([.93,1.,1.04]))
  base+=len(v)
 print('AO',ao.mean())
bake()
