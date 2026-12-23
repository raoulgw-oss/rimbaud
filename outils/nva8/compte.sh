# usage: compte.sh dossier  -> une ligne par programme couleur : instructions fragment, gpr, indice
ICI=$(cd "$(dirname "$0")"; pwd); cd "$1"; rm -rf /tmp/dd; mkdir /tmp/dd; A=""
for f in *.shader_test; do i=${f%.shader_test}; python3 $ICI/decouper.py $f /tmp/dd/$i >/dev/null; [ -f /tmp/dd/$i.f ] && [ -f /tmp/dd/$i.v ] && A="$A /tmp/dd/$i.v /tmp/dd/$i.f"; done
bash $ICI/nva8.sh $A > /tmp/dd/log
python3 - <<'P'
import re
t=open('/tmp/dd/log').read().split('== ')[1:]
R=[]
for b in t:
    n=b.split('\n')[0]
    m=re.search(r'type: 4.*?gpr: (\d+), inst: (\d+).*?bytes: (\d+)',b);v=re.search(r'type: 0.*?inst: (\d+)',b)
    if not m:continue
    s=open(n).read()
    u=sorted(set(re.findall(r'uniform (?:highp |mediump |lowp )?(?:sampler2D|vec\d|float|bool|mat\d) m_(\w+)',s)))
    R.append((int(m[2]),int(m[1]),int(v[1]) if v else 0,'unshaded' if 'MODE_UNSHADED' in s.split('void')[0] else 'lit',n[8:-2],','.join(u)[:90],s.count('texture(m_'), 'depth' if 'MODE_RENDER_DEPTH' in s[:3000] else ''))
for r in sorted(R,reverse=True)[:45]:print(*r)
P
