"""Synchroniser les deux gabarits et les deux directions à 40 % de la vitesse."""
from pathlib import Path
import subprocess,sys
d,out=map(Path,sys.argv[1:])
assert all((d/f"{i:04d}.png").exists() for i in range(200))
filtre=['[0:v][1:v]vstack=shortest=1','pad=1280:1060:0:58:color=0x193437',
        'drawbox=x=639:y=58:w=2:h=960:c=0x193437:t=fill',
        'drawbox=x=0:y=537:w=1280:h=2:c=0x193437:t=fill']
for x,y,s in [(24,16,'RIMBAUD    /    36     +45°'),(664,16,'−45°'),(1100,16,'Vitesse ×0,4'),
              (26,1026,'En haut    /    Mince de dos'),(664,1026,'En bas    /    Fort de face')]:
    filtre.append(f"drawtext=text='{s}':x={x}:y={y}:fontsize=23:fontcolor=0x9addc8")
subprocess.run(['ffmpeg','-v','error','-n','-framerate','25','-i',str(d/'%04d.png'),
                '-framerate','25','-start_number','100','-i',str(d/'%04d.png'),
                '-filter_complex',','.join(filtre),'-frames:v','100','-c:v','libx264','-threads','4',
                '-crf','15','-pix_fmt','yuv420p','-movflags','+faststart',str(out/'Diagonales.mp4')],check=True)
