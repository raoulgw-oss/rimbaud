from chemins import *
from argile import *
def anneaux(s=0,n=12):
    e={}
    for f in QT:
        for i in range(4): a,b=int(f[i]),int(f[(i+1)%4]); e.setdefault(a,set()).add(b); e.setdefault(b,set()).add(a)
    q=np.flatnonzero((np.arange(len(base))>=N)&((base[:,0]>0)==(s==0))); c=base[q].mean(0)
    def suivre(a,b):   # boucle d'arêtes : à chaque point de valence 4, tout droit
        L=[a,b]
        while True:
            p,k=L[-2],L[-1]; v=e[k]-{p}; fa=[set(map(int,f)) for f in QT if k in f and p in f]; ex=set().union(*fa); r=[x for x in v if x not in ex]
            if len(r)!=1: return L,False
            if r[0]==L[0]: return L,True
            L.append(r[0])
            if len(L)>200: return L,False
    ids=np.arange(len(base)); A0=min((i for i in range(7773,7799)) ,key=lambda i:np.linalg.norm(base[i]-c)) if s==0 else None
    return e,c,suivre
if __name__=='__main__':
    e,c,su=anneaux()
    L,ok=su(7784,7785); print(ok,len(L),L)
    vus=set(L); R=[L]
    # sens extérieur : voisins de L contenant 7756-ish
    cur=L
    for k in range(12):
        nb=set().union(*[e[i] for i in cur])-vus
        if k==0: nb={i for i in nb if (base[i]-c)[2]>8.0 or i in range(7747,7773)}
        a=next(iter(nb)); b=[x for x in e[a] if x in nb]
        L,ok=su(a,b[0]) if b else ([a],False); print(k,ok,len(L),len(nb), 'x %.1f..%.1f y %.1f..%.1f'%tuple(np.r_[np.array([(base[L][:,0]-c[0]).min(),(base[L][:,0]-c[0]).max(),(base[L][:,1]-c[1]).min(),(base[L][:,1]-c[1]).max()])*1000]),L[:4])
        if not ok: break
        vus|=set(L); R.append(L); cur=L
    for L in R[:6]:
        a=np.degrees(np.arctan2(base[L,1]-c[1]-.0015,base[L,0]-c[0])); print([(int(x),*(1000*(base[i]-c)).round(1).tolist()) for x,i in sorted(zip(a,L))][::3])
