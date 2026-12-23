"""Où se trouvent les données (à côté des scripts) et où vont les images de travail (dossier TRAVAIL, /tmp/tetes par défaut)."""
import os
ICI = os.path.dirname(os.path.abspath(__file__))
MODELE = os.path.join(ICI, 'donnees-rimbaud')
TRAVAIL = os.environ.get('TRAVAIL', '/tmp/tetes')
os.makedirs(TRAVAIL, exist_ok=True)
def ranger(nom): return os.path.join(TRAVAIL, nom)
