#include <cmath>
#include <algorithm>
#include <cstring>
struct alignas(16) Ray{float x,y,z,near,dx,dy,dz,time,far;unsigned mask,id,flags;};
extern "C" {
void* rtcNewDevice(const char*); void* rtcNewScene(void*); void* rtcNewGeometry(void*,int);
void* rtcSetNewGeometryBuffer(void*,int,unsigned,int,size_t,size_t);
void rtcCommitGeometry(void*);unsigned rtcAttachGeometry(void*,void*);
void rtcReleaseGeometry(void*); void rtcCommitScene(void*);void rtcOccluded1(void*,Ray*,void*);
void rtcReleaseScene(void*);void rtcReleaseDevice(void*);
void bake(int n,int m,float *p,float *norm,unsigned *faces,float *out){
 auto dev=rtcNewDevice("threads=4");auto sc=rtcNewScene(dev);auto g=rtcNewGeometry(dev,0);
 memcpy(rtcSetNewGeometryBuffer(g,1,0,0x9003,12,n),p,12*n);
 memcpy(rtcSetNewGeometryBuffer(g,0,0,0x5003,12,m),faces,12*m);
 rtcCommitGeometry(g);rtcAttachGeometry(sc,g);rtcReleaseGeometry(g);rtcCommitScene(sc);
 #pragma omp parallel for num_threads(5)
 for(int i=0;i<n;i++){
 auto v=p+3*i,u=norm+3*i;float sum=0,occ=0;
 for(int k=0;k<96;k++){
 float y=(k+.5f)/48-1,r=sqrtf(1-y*y),x=r*cosf(k*2.399963f),z=r*sinf(k*2.399963f);
 float w=(x*u[0]+y*u[1]+z*u[2])*(1.f+.52f*y);
 if(w<.05f) continue;
 Ray a={v[0],v[1],v[2],.00032f,x,y,z,0,.065f,~0u,0,0};
 sum+=w;rtcOccluded1(sc,&a,nullptr);if(a.far<0)occ+=w;
 }
 out[i]=sum?occ/sum:0;
 }
 rtcReleaseScene(sc);rtcReleaseDevice(dev);
}
}
