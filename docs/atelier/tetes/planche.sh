# planche2.sh sortie : photo | moteur | superposé ; puis face, trois quarts, profil, dos sous la lumière d'Aden
export MSAA=4 PORT=4 TAILLE=680x800; /tmp/rb2/banc.sh photo:0:carjat /tmp/rb2/c.jpg 1; cp /tmp/rb2/b_photo_0_carjat.png /tmp/rb2/k_photo.png; /tmp/rb2/banc.sh aden:0:tete,aden:42:tete,aden:90:profil,aden:-50:tete /tmp/rb2/v.jpg 4
python3 - "$1" <<'P'
import sys
exec(open('/tmp/rb2/ecart2.py').read().split("b=(200")[0].replace("print(","(lambda *a:0)("))
from PIL import ImageDraw,ImageFont
f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSerif.ttf',28); W,H=640,753; S=Image.new('RGB',(20+4*(W+16),2*(H+64)+20),(36,35,33)); D=ImageDraw.Draw(S)
g=lambda x:Image.fromarray((np.clip(x,0,1)*255).astype('u1')).convert('RGB')
im=.5+np.where(d[...,None]>0,np.array([.5,.15,-.4]),np.array([-.4,-.05,.5]))*np.clip(np.abs(d)/.35,0,1)[...,None]; b=(180,20,1140,1150)
for i,(x,t) in enumerate(((c,'La photo de Carjat'),(e2,'Le moteur du jeu, même angle'),((e2+c)/2,'Les deux superposés : la cible'),(im,'Écarts (orange : trop clair, bleu : trop sombre)'))): S.paste(g(x).crop(b).resize((W,H),3),(20+i*(W+16),20)); D.text((20+i*(W+16),20+H+12),t,(225,215,200),f if i!=3 else ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSerif.ttf',24))
for i,(n,t) in enumerate((('0','De face, lumière d\'Aden'),('42','Trois quarts'),('90','Profil'),('-50','L\'autre côté, à l\'ombre'))): S.paste(Image.open('/tmp/rb2/b_aden_%s_%s.png'%(n,'profil' if n=='90' else 'tete')).convert('RGB').resize((W,H),3),(20+i*(W+16),84+H)); D.text((20+i*(W+16),84+H+H+12),t,(225,215,200),f)
S.save(sys.argv[1],quality=92)
P
