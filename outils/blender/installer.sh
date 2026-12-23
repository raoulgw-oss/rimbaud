#!/usr/bin/env bash
# Installe Blender sans écran dans un conteneur (pour le fil qui code).
# Le site blender.org n'est pas joignable d'ici : on prend « bpy », le Blender
# officiel de la fondation Blender publié sur PyPI (même moteur, même format .blend).
set -euo pipefail
VERSION="${1:-5.3.1}"
python3 -m venv /opt/blender-venv
/opt/blender-venv/bin/pip install -q "bpy==${VERSION}"
# Commande « blender-py script.py » : lance un script Blender (import bpy).
cat > /usr/local/bin/blender-py <<'EOS'
#!/usr/bin/env bash
exec /opt/blender-venv/bin/python3 "$@"
EOS
chmod +x /usr/local/bin/blender-py
blender-py "$(dirname "$0")/essai.py" | tail -1
