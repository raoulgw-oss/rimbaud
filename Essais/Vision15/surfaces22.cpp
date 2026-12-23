// Écart minimal entre deux surfaces déformées à chaque pose du banc.
#include <algorithm>
#include <array>
#include <cassert>
#include <cmath>
#include <fstream>
#include <iostream>
#include <vector>
using namespace std;
struct V {
    double x,y,z;
    V operator+(V b)const{return {x+b.x,y+b.y,z+b.z};}
    V operator-(V b)const{return {x-b.x,y-b.y,z-b.z};}
    V operator*(double t)const{return {x*t,y*t,z*t};}
    double operator[](int i)const{return i==0?x:i==1?y:z;}
};
double dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
V cross(V a,V b){return {a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x};}
double sq(V a){return dot(a,a);}
using Face=array<int,3>;
using Tri=array<V,3>;
double unit(double v){return clamp(v,0.,1.);}
double edges(V a,V b,V p,V q){
    V u=b-a,v=q-p,w=a-p;
    double A=sq(u),B=dot(u,v),C=sq(v),D=dot(u,w),E=dot(v,w),det=A*C-B*B;
    double s=det>1e-26?unit((B*E-C*D)/det):0.;
    double t=C>1e-22?unit((E+s*B)/C):0.;
    if(A>1e-22)s=unit((t*B-D)/A);
    return sq(w+u*s-v*t);
}
// En plus des arêtes, vérifier la projection des sommets et la traversée du plan.
double plane(Tri a,Tri b,double best){
    V n=cross(b[1]-b[0],b[2]-b[0]);
    double nn=sq(n);
    if(nn<1e-26)return best;
    auto inside=[&](V p){
        for(int i=0;i<3;i++)if(dot(cross(b[(i+1)%3]-b[i],p-b[i]),n)<-nn*1e-10)return false;
        return true;
    };
    for(int i=0;i<3;i++){
        V p=a[i],q=a[(i+1)%3];
        double x=dot(p-b[0],n),y=dot(q-b[0],n);
        if(x*y<0 && inside(p+(q-p)*(x/(x-y))))return 0;
        if(x*x<nn*best && inside(p))best=x*x/nn;
    }
    return best;
}
double distance2(Tri a,Tri b,double best){
    best=plane(b,a,plane(a,b,best));
    for(int i=0;i<3 && best>0;i++)for(int j=0;j<3;j++)
        best=min(best,edges(a[i],a[(i+1)%3],b[j],b[(j+1)%3]));
    return best;
}
struct Box {
    V lo{1e8,1e8,1e8},hi{-1e8,-1e8,-1e8};
    void add(V p){
        lo={min(lo.x,p.x),min(lo.y,p.y),min(lo.z,p.z)};
        hi={max(hi.x,p.x),max(hi.y,p.y),max(hi.z,p.z)};
    }
    double bound(const Box& b)const{
        double d=0;
        for(int k=0;k<3;k++){
            double v=max({0.,lo[k]-b.hi[k],b.lo[k]-hi[k]});d+=v*v;
        }
        return d;
    }
};
struct Node {Box box; int l,r,start,end;};
template<class T>vector<T> readn(ifstream& in,int n){
    vector<T> v(n);in.read((char*)v.data(),n*sizeof(T));assert(in);return v;
}
struct F {float x,y,z;operator V()const{return {x,y,z};}};
struct Mesh {
    vector<F> base[2];
    vector<int> bones;
    vector<float> weights;
    vector<V> points;
    vector<Face> faces;
    vector<Node> nodes;
    ifstream poses;
    Mesh(string name,int side):poses(name+".poses",ios::binary){
        ifstream in(name+".bin",ios::binary);
        auto counts=readn<int>(in,2);
        int n=counts[0];
        points.resize(n);
        for(auto& b:base)b=readn<F>(in,n);
        bones=readn<int>(in,4*n);
        weights=readn<float>(in,4*n);
        auto hand=readn<int>(in,n);
        for(Face f:readn<Face>(in,counts[1]/3)){
            if(side && (!hand[f[0]] || !hand[f[1]] || !hand[f[2]] || base[0][f[0]].x*side<0))continue;
            faces.push_back(f);
        }
        cerr<<name<<" "<<side<<" "<<faces.size()<<" triangles\n";
        assert(!faces.empty());build(0,faces.size());
    }
    int build(int s,int e){
        int id=nodes.size();
        nodes.push_back({{},-1,-1,s,e});
        if(e-s>4){
            Box box;
            for(int i=s;i<e;i++)for(int k:faces[i])box.add(base[0][k]);
            V size=box.hi-box.lo;
            int axis=size.x>size.y?0:1;if(size.z>size[axis])axis=2;
            int m=(s+e)/2;
            auto center=[&](Face f){return (V(base[0][f[0]])+base[0][f[1]]+base[0][f[2]])[axis];};
            nth_element(faces.begin()+s,faces.begin()+m,faces.begin()+e,[&](Face a,Face b){return center(a)<center(b);});
            int l=build(s,m),r=build(m,e);nodes[id].l=l;nodes[id].r=r;
        }
        return id;
    }
    void pose(double q){
        auto mat=readn<F>(poses,53*4);
        for(size_t i=0;i<points.size();i++){
            V p=V(base[0][i])*(1.-q)+V(base[1][i])*q,v{};
            for(int j=4*i;j<int(4*i+4);j++)if(weights[j]>0){
                int k=4*bones[j];assert(k>=0&&k<212);
                v=v+(V(mat[k])*p.x+V(mat[k+1])*p.y+V(mat[k+2])*p.z+mat[k+3])*weights[j];
            }
            points[i]=v;
        }
        for(auto it=nodes.rbegin();it!=nodes.rend();++it){
            auto& a=*it;a.box=Box{};
            if(a.l<0){for(int i=a.start;i<a.end;i++)for(int k:faces[i])a.box.add(points[k]);}
            else for(int k:{a.l,a.r}){a.box.add(nodes[k].box.lo);a.box.add(nodes[k].box.hi);}
        }
    }
    Tri tri(int i)const{Face f=faces[i];return {points[f[0]],points[f[1]],points[f[2]]};}
};
struct Pair {
    const Mesh &a,&b;
    double best=1.;
    V pos{};
    void visit(int i,int j){
        const auto& u=a.nodes[i];const auto& v=b.nodes[j];
        if(u.box.bound(v.box)>=best)return;
        if(u.l<0 && v.l<0){
            for(int x=u.start;x<u.end;x++)for(int y=v.start;y<v.end;y++){
                double d=distance2(a.tri(x),b.tri(y),best);
                if(d<best){best=d;pos=a.tri(x)[0];}
            }
        }else if(v.l<0 || (u.l>=0 && sq(u.box.hi-u.box.lo)>sq(v.box.hi-v.box.lo))){
            int l=u.l,r=u.r;
            if(a.nodes[l].box.bound(v.box)>a.nodes[r].box.bound(v.box))swap(l,r);
            visit(l,j);visit(r,j);
        }else{
            int l=v.l,r=v.r;
            if(b.nodes[l].box.bound(u.box)>b.nodes[r].box.bound(u.box))swap(l,r);
            visit(i,l);visit(i,r);
        }
    }
};
int main(int argc,char** argv){
    Tri a={V{0,0,0},V{1,0,0},V{0,1,0}};
    Tri b={V{.1,.1,-1},V{.2,.1,1},V{.2,.2,1}};
    assert(distance2(a,b,10.)==0.);
    for(auto& p:b)p.z=2.;
    assert(abs(distance2(a,b,10.)-4.)<1e-9);
    Mesh tunique("Tunique",0),g("Humain_001",1),d("Humain_001",-1);
    cout<<"image,volume,cote,mm,x,y,z\n";
    int frames=argc>=2?stoi(argv[1]):420;
    for(int i=0;i<frames;i++)for(int q:{0,1}){
        double volume=argc==4?stod(argv[2+q]):q;
        tunique.pose(volume);
        for(auto m:{&g,&d}){
            m->pose(volume);
            Pair p{*m,tunique};p.visit(0,0);
            cout<<i<<','<<volume<<','<<(m==&g?"g":"d")<<','<<sqrt(p.best)*1000<<','<<p.pos.x<<','<<p.pos.y<<','<<p.pos.z<<'\n';
        }
    }
}
