import sys,re
n,o=sys.argv[1:]
t=open(n).read()
P=re.split(r'^\[(\w+) shader\]\n',t,flags=re.M)
d=dict(zip(P[1::2],P[2::2]))
print(n,list(d),t[:60].replace('\n',' '))
for k in('vertex','fragment'):
  x=d.get(k)
  if x:open(o+'.'+k[0],'w').write(re.split(r'^\[test\]',x,flags=re.M)[0])
