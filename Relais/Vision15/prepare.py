import json,struct,copy
def read(p):
 f=open(p,'rb');f.seek(12);n=struct.unpack('<I',f.read(4))[0];f.seek(20);g=json.loads(f.read(n));f.read(8);return g,bytearray(f.read())
def save(p,g,b):
 b+=b'\0'*(-len(b)%4);g['buffers']=[{'byteLength':len(b)}];j=json.dumps(g,separators=(',',':')).encode();j+=b' '*(-len(j)%4)
 open(p,'wb').write(struct.pack('<4sIIII',b'glTF',2,28+len(j)+len(b),len(j),0x4e4f534a)+j+struct.pack('<I4s',len(b),b'BIN\0')+b)
