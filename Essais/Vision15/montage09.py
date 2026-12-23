"""Assembler les captures Godot du parcours à 25 images par seconde."""
import subprocess
import sys
from pathlib import Path

source, sortie = map(Path, sys.argv[1:3])
titres = [
    (0, "Départ et marche de profil"),
    (64, "Freinage et quart de tour"),
    (116, "Marche de face"),
    (157, "Arrêt et pivot opposé"),
    (208, "Pas court de 7 cm"),
    (235, "Demi-tour"),
    (299, "Retour de profil"),
    (367, "Arrêt et repos"),
]
filtres = [
    "pad=1680:752:0:72:color=0x193437",
    "drawbox=x=839:y=72:w=2:h=640:c=0xf5ebd9:t=fill",
    "drawtext=text='RIMBAUD    /    HUMAIN     09':x=34:y=22:fontsize=24:fontcolor=0x9addc8",
    "drawtext=text='MINCE':x=420-tw/2:y=722:fontsize=19:fontcolor=white",
    "drawtext=text='FORT':x=1260-tw/2:y=722:fontsize=19:fontcolor=white",
]
for (debut, titre), (fin, _) in zip(titres, titres[1:]+[(398, "")]):
    filtres.append(f"drawtext=text='{titre}':x=w-tw-34:y=19:fontsize=29:fontcolor=white:enable='between(n,{debut},{fin-1})'")
subprocess.run(["ffmpeg","-v","error","-y","-framerate","25","-i",str(source/"%04d.png"),
                "-vf",",".join(filtres),"-c:v","libx264","-threads","4","-crf","15",
                "-pix_fmt","yuv420p","-movflags","+faststart",str(sortie)],check=True)
