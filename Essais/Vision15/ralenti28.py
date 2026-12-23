"""Comparer les changements d’appui de 45 degrés au ralenti, deux gabarits."""
import subprocess,sys
from pathlib import Path
src,mp4=map(Path,sys.argv[1:])
assert all((src/f"{n:04}.png").is_file() for n in range(168))
filtres=[
 "pad=1280:728:0:72:color=0x193437",
 "drawbox=x=639:y=72:w=2:h=600:c=0xf5ebd9:t=fill",
 "drawtext=text='27    /    AVANT':fontsize=27:x=320-tw/2:y=22:fontcolor=white",
 "drawtext=text='28    /    APRÈS':fontsize=27:x=960-tw/2:y=22:fontcolor=0x9addc8",
 "drawtext=text='Gabarit mince    /    Rassemblement et virage de 45°    /    Vitesse 50 %':expansion=none:fontsize=23:x=(w-tw)/2:y=688:fontcolor=white:enable='lt(n,84)'",
 "drawtext=text='Gabarit fort    /    Rassemblement et virage de −45°    /    Vitesse 50 %':expansion=none:fontsize=23:x=(w-tw)/2:y=688:fontcolor=white:enable='gte(n,84)'"]
subprocess.run(['ffmpeg','-v','error','-n','-framerate','25','-i',str(src/'%04d.png'),'-vf',','.join(filtres),'-c:v','libx264','-threads','3','-crf','15','-pix_fmt','yuv420p','-movflags','+faststart',str(mp4)],check=True)
