// Compile des programmes GLSL pour une vraie NVA8 (sans carte) et imprime le nombre d'instructions.
#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GL/gl.h>
#include <GL/glext.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static PFNGLATTACHSHADERPROC p_glAttachShader;
static PFNGLCOMPILESHADERPROC p_glCompileShader;
static PFNGLCREATEPROGRAMPROC p_glCreateProgram;
static PFNGLCREATESHADERPROC p_glCreateShader;
static PFNGLDEBUGMESSAGECALLBACKPROC p_glDebugMessageCallback;
static PFNGLDEBUGMESSAGECONTROLPROC p_glDebugMessageControl;
static void(*p_glEnable)(GLenum);
static PFNGLGETPROGRAMINFOLOGPROC p_glGetProgramInfoLog;
static PFNGLGETPROGRAMIVPROC p_glGetProgramiv;
static PFNGLGETSHADERINFOLOGPROC p_glGetShaderInfoLog;
static PFNGLGETSHADERIVPROC p_glGetShaderiv;
static const GLubyte*(*p_glGetString)(GLenum);
static PFNGLLINKPROGRAMPROC p_glLinkProgram;
static PFNGLSHADERSOURCEPROC p_glShaderSource;
static void GLAPIENTRY dbg(GLenum s,GLenum t,GLuint id,GLenum sev,GLsizei l,const GLchar*m,const void*u){printf("  %s\n",m);}
static char*lire(const char*n){FILE*f=fopen(n,"rb");if(!f)return 0;fseek(f,0,2);long k=ftell(f);rewind(f);char*b=calloc(1,k+1);fread(b,1,k,f);fclose(f);return b;}
int main(int c,char**v){setvbuf(stdout,0,_IONBF,0);
 PFNEGLGETPLATFORMDISPLAYEXTPROC g=(void*)eglGetProcAddress("eglGetPlatformDisplayEXT");
 EGLDisplay d=g(EGL_PLATFORM_SURFACELESS_MESA,EGL_DEFAULT_DISPLAY,0);
 EGLint a,b;if(!eglInitialize(d,&a,&b)){printf("egl %x\n",eglGetError());return 1;}
 eglBindAPI(EGL_OPENGL_API);
 EGLint at[]={EGL_CONTEXT_MAJOR_VERSION,3,EGL_CONTEXT_MINOR_VERSION,3,EGL_CONTEXT_OPENGL_PROFILE_MASK,EGL_CONTEXT_OPENGL_CORE_PROFILE_BIT,EGL_CONTEXT_OPENGL_DEBUG,EGL_TRUE,EGL_NONE};
 EGLContext x=eglCreateContext(d,EGL_NO_CONFIG_KHR,EGL_NO_CONTEXT,at);
 if(!x||!eglMakeCurrent(d,EGL_NO_SURFACE,EGL_NO_SURFACE,x)){printf("ctx %x\n",eglGetError());return 1;}
p_glAttachShader=(void*)eglGetProcAddress("glAttachShader");p_glCompileShader=(void*)eglGetProcAddress("glCompileShader");p_glCreateProgram=(void*)eglGetProcAddress("glCreateProgram");p_glCreateShader=(void*)eglGetProcAddress("glCreateShader");p_glDebugMessageCallback=(void*)eglGetProcAddress("glDebugMessageCallback");p_glDebugMessageControl=(void*)eglGetProcAddress("glDebugMessageControl");p_glEnable=(void*)eglGetProcAddress("glEnable");p_glGetProgramInfoLog=(void*)eglGetProcAddress("glGetProgramInfoLog");p_glGetProgramiv=(void*)eglGetProcAddress("glGetProgramiv");p_glGetShaderInfoLog=(void*)eglGetProcAddress("glGetShaderInfoLog");p_glGetShaderiv=(void*)eglGetProcAddress("glGetShaderiv");p_glGetString=(void*)eglGetProcAddress("glGetString");p_glLinkProgram=(void*)eglGetProcAddress("glLinkProgram");p_glShaderSource=(void*)eglGetProcAddress("glShaderSource");
 printf("%s\n",p_glGetString(GL_RENDERER));
 p_glEnable(GL_DEBUG_OUTPUT);p_glEnable(GL_DEBUG_OUTPUT_SYNCHRONOUS);p_glDebugMessageCallback(dbg,0);
 p_glDebugMessageControl(GL_DONT_CARE,GL_DONT_CARE,GL_DONT_CARE,0,0,GL_TRUE);
 for(int i=1;i+1<c;i+=2){
  GLuint p=p_glCreateProgram();
  for(int k=0;k<2;k++){GLuint s=p_glCreateShader(k?GL_FRAGMENT_SHADER:GL_VERTEX_SHADER);char*t=lire(v[i+k]);if(!t)return 2;p_glShaderSource(s,1,(const char**)&t,0);p_glCompileShader(s);GLint o;p_glGetShaderiv(s,GL_COMPILE_STATUS,&o);if(!o){char e[4000];p_glGetShaderInfoLog(s,4000,0,e);printf("ERR %s\n%s",v[i+k],e);}p_glAttachShader(p,s);}
  printf("== %s\n",v[i+1]);p_glLinkProgram(p);GLint o;p_glGetProgramiv(p,GL_LINK_STATUS,&o);if(!o){char e[4000];p_glGetProgramInfoLog(p,4000,0,e);printf("LINK %s\n",e);}
 }
 return 0;}
