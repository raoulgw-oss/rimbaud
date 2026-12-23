"""Assembler les captures Godot du parcours à 25 images par seconde."""
import subprocess
import sys
from pathlib import Path

source, sortie = map(Path, sys.argv[1:3])
titres = [
    (0, "Départ de face"),
    (34, "Accélération vers 1,15 m/s"),
    (68, "Freinage et quart de tour"),
    (120, "Marche de profil"),
    (139, "Retour à 0,65 m/s"),
    (175, "Freinage et quart de tour"),
    (235, "Marche de dos"),
    (283, "Arrêt et repos"),
]
filtres = [
    "pad=1280:752:0:72:color=0x193437",
    "drawbox=x=639:y=72:w=2:h=640:c=0xf5ebd9:t=fill",
    "drawtext=text='RIMBAUD    /    HUMAIN     16':x=34:y=22:fontsize=24:fontcolor=0x9addc8",
    "drawtext=text='GÉNÉRIQUE':x=320-tw/2:y=722:fontsize=19:fontcolor=white",
    "drawtext=text='CAPITAINE':x=960-tw/2:y=722:fontsize=19:fontcolor=white",
]
for (debut, titre), (fin, _) in zip(titres, titres[1:]+[(325, "")]):
    filtres.append(f"drawtext=text='{titre}':x=w-tw-34:y=19:fontsize=29:fontcolor=white:enable='between(n,{debut},{fin-1})'")
subprocess.run(["ffmpeg","-v","error","-y","-framerate","25","-i",str(source/"%04d.png"),
                "-vf",",".join(filtres),"-c:v","libx264","-threads","4","-crf","15",
                "-pix_fmt","yuv420p","-movflags","+faststart",str(sortie)],check=True)
