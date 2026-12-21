#!/bin/bash
# Installe le lanceur « Rimbaud – dernière version » sur le bureau, puis lance le jeu.
DOSSIER="$HOME/Jeux/Rimbaud"
SOURCE="https://raw.githubusercontent.com/raoulgw-oss/rimbaud/livraisons"
mkdir -p "$DOSSIER"
cd "$DOSSIER" || exit 1
EMPREINTE=$( (wget -q -O - --header="Accept: application/vnd.github.sha" https://api.github.com/repos/raoulgw-oss/rimbaud/commits/livraisons 2>/dev/null || curl -fsS -H "Accept: application/vnd.github.sha" https://api.github.com/repos/raoulgw-oss/rimbaud/commits/livraisons) | grep -o '[0-9a-f]\{40\}' | head -1)
[ -n "$EMPREINTE" ] && SOURCE="https://raw.githubusercontent.com/raoulgw-oss/rimbaud/$EMPREINTE"
recuperer() {
	if command -v wget >/dev/null 2>&1; then wget -q -O "$2" "$SOURCE/$1"
	else curl -fsSL -o "$2" "$SOURCE/$1"; fi
}
echo "Installation de Rimbaud dans $DOSSIER…"
recuperer lanceur.sh lanceur.sh && chmod +x lanceur.sh
recuperer icone.png icone.png
BUREAU=$(xdg-user-dir DESKTOP 2>/dev/null)
[ -d "$BUREAU" ] || BUREAU="$HOME/Bureau"
[ -d "$BUREAU" ] || BUREAU="$HOME/Desktop"
mkdir -p "$HOME/.local/share/applications"
for CIBLE in "$BUREAU/rimbaud.desktop" "$HOME/.local/share/applications/rimbaud.desktop"; do
	cat > "$CIBLE" <<FIN
[Desktop Entry]
Type=Application
Name=Rimbaud – dernière version
Comment=Met le jeu à jour puis le lance
Exec=$DOSSIER/lanceur.sh
Icon=$DOSSIER/icone.png
Terminal=false
Categories=Game;
FIN
	chmod +x "$CIBLE"
	gio set "$CIBLE" metadata::trusted true 2>/dev/null
done
echo "C'est prêt : l'icône « Rimbaud – dernière version » est sur le bureau."
echo "Premier lancement : téléchargement du jeu (environ 110 Mo)…"
"$DOSSIER/lanceur.sh" &
