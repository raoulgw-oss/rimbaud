"""Écrire les cinq dessins du pli autour du même patron et du même éclairage."""
from pathlib import Path
import shutil,sys
jeu,sortie=map(Path,sys.argv[1:])
shader=(jeu/'cuir38.gdshader').read_text()
debut=shader[:shader.index(' float ligne=')].replace('force_pli=.75;', 'force_pli=1.;')
plis={
    'a':''' float ligne=h-83.-.38*(z-75.)+.003*(z-75.)*(z-75.);
 float zone=smoothstep(29.,74.,z)*(1.-smoothstep(91.,112.,z));
 float creux=(-.20*trait(ligne,2.1,px)+.16*trait(ligne+3.8,2.45,px)
             -.12*trait(ligne-8.,1.5,px)+.09*trait(ligne-11.,2.,px))*zone;
 float f=1.+visible*(couture*bord+(pli+.25*c)*plis+bout*pointe+c*creux);
 ALBEDO=ton*(OUTPUT_IS_SRGB?f:pow(f,2.2));
}
''',
    'b':''' float ligne=z-91.+.31*(h-72.)+.006*(h-72.)*(h-72.);
 float zone=smoothstep(42.,74.,h)*(1.-smoothstep(80.,101.,h))*smoothstep(2.,11.,rabat);
 float creux=(-.20*trait(ligne,2.1,px)+.16*trait(ligne+3.8,2.45,px)
             -.10*trait(ligne-8.+.13*(h-69.),1.3,px)+.09*trait(ligne-11.+.13*(h-69.),2.,px))*zone;
 float f=1.+visible*(couture*bord+(pli+.25*c)*plis+bout*pointe+c*creux);
 ALBEDO=ton*(OUTPUT_IS_SRGB?f:pow(f,2.2));
}
''',
    'c':''' float ligne=z-90.+.08*(h-72.)-.013*(h-72.)*(h-72.);
 float zone=smoothstep(42.,74.,h)*(1.-smoothstep(80.,101.,h))*smoothstep(2.,11.,rabat);
 float creux=(-.20*trait(ligne,2.1,px)+.16*trait(ligne+3.8,2.45,px)
             -.10*trait(ligne-8.+.13*(h-69.),1.3,px)+.09*trait(ligne-11.+.13*(h-69.),2.,px))*zone;
 float f=1.+visible*(couture*bord+(pli+.25*c)*plis+bout*pointe+c*creux);
 ALBEDO=ton*(OUTPUT_IS_SRGB?f:pow(f,2.2));
}
''',
    'd':''' float ligne=z-92.+.07*(h-70.)-.017*(h-70.)*(h-70.);
 float zone=smoothstep(43.,71.,h)*(1.-smoothstep(80.,101.,h))*smoothstep(2.,11.,rabat);
 float largeur=1.6+.75*c;
 float creux=(-.20*trait(ligne,largeur,px)+.14*trait(ligne+3.8,2.4,px)
             -.08*trait(ligne-7.+.20*(h-69.),1.4,px)*smoothstep(55.,73.,h))*zone;
 float f=1.+visible*(couture*bord+(pli+.25*c)*plis+bout*pointe+c*creux);
 ALBEDO=ton*(OUTPUT_IS_SRGB?f:pow(f,2.2));
}
''',
    'e':''' float ligne=z-93.+.18*(h-70.)-.013*(h-70.)*(h-70.);
 float zone=smoothstep(43.,71.,h)*(1.-smoothstep(80.,101.,h))*smoothstep(2.,11.,rabat);
 float largeur=1.6+.75*c;
 float creux=(-.20*trait(ligne,largeur,px)+.14*trait(ligne+3.8,2.4,px)
             -.09*trait(ligne+8.-.16*(h-69.),1.4,px)*smoothstep(49.,66.,h))*zone;
 float f=1.+visible*(couture*bord+(pli+.13*c)*plis+bout*pointe+c*creux);
 ALBEDO=ton*(OUTPUT_IS_SRGB?f:pow(f,2.2));
}
''',
}
for nom,texte in plis.items():
    d=sortie if nom=='a' else sortie/nom
    d.mkdir(parents=True)
    (d/'cuir.gdshader').write_text(debut+texte)
    shutil.copyfile(jeu/'bas38.res',d/'bas38.res')
