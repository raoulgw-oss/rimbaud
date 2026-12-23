#!/bin/bash
# Rimbaud – dernière version : met le jeu à jour depuis GitHub, puis le lance.
# Sans Internet, il lance simplement la version déjà installée.
# « lanceur.sh essai » (icône « Rimbaud – essai automatique ») : le jeu se joue seul environ
# cinq minutes, écrit un fichier dans « Rimbaud - à envoyer » sur le Bureau, puis se ferme.

DOSSIER="$HOME/Jeux/Rimbaud"
SOURCE="https://raw.githubusercontent.com/raoulgw-oss/rimbaud/livraisons"
mkdir -p "$DOSSIER"
cd "$DOSSIER" || exit 1

API="https://api.github.com/repos/raoulgw-oss/rimbaud/commits/livraisons"

derniere_livraison() {
	# L'empreinte de la dernière livraison : on télécharge exactement celle-là, jamais une vieille copie
	local json
	if command -v wget >/dev/null 2>&1; then
		json=$(wget -q -T 20 -O - --header="Accept: application/vnd.github.sha" "$API")
	else
		json=$(curl -fsS --max-time 20 -H "Accept: application/vnd.github.sha" "$API")
	fi
	echo "$json" | grep -o '[0-9a-f]\{40\}' | head -1
}

telecharger() {
	# $1 : fichier de la livraison, $2 : fichier local
	local url="$SOURCE/$1"
	if command -v wget >/dev/null 2>&1; then
		wget -q -T 20 -O "$2.tmp" "$url"
	else
		curl -fsSL --max-time 600 -o "$2.tmp" "$url"
	fi
	if [ $? -eq 0 ] && [ -s "$2.tmp" ]; then
		mv "$2.tmp" "$2"
		return 0
	fi
	rm -f "$2.tmp"
	return 1
}

message() {
	command -v notify-send >/dev/null 2>&1 && notify-send -i "$DOSSIER/icone.png" "Rimbaud" "$1"
}

mise_a_jour() {
	local empreinte
	empreinte=$(derniere_livraison)
	[ -n "$empreinte" ] || return 1
	SOURCE="https://raw.githubusercontent.com/raoulgw-oss/rimbaud/$empreinte"
	telecharger version.txt version.distante || return 1
	telecharger moteur.txt moteur.distant || return 1
	local version_locale moteur_local
	version_locale=$(cat version.txt 2>/dev/null)
	moteur_local=$(cat moteur.txt 2>/dev/null)
	# Le moteur : seulement s'il a changé (gros fichier, rarement)
	if [ "$(cat moteur.distant)" != "$moteur_local" ] || [ ! -x rimbaud.x86_64 ]; then
		message "Nouveau moteur du jeu : téléchargement (environ 20 Mo)…"
		telecharger moteur/rimbaud.x86_64.xz rimbaud.x86_64.xz || return 1
		xz -d -f rimbaud.x86_64.xz && chmod +x rimbaud.x86_64 && cp moteur.distant moteur.txt
	fi
	# Les décors (images et 3D de Codex) : un paquet à part, seulement quand ils changent
	telecharger decors.txt decors.distant || return 1
	if [ "$(cat decors.distant)" != "$(cat decors.txt 2>/dev/null)" ] || [ ! -s decors.pck ]; then
		message "Nouveaux décors : téléchargement (environ 30 Mo)…"
		telecharger decors.pck decors.pck || return 1
		cp decors.distant decors.txt
	fi
	# Le port en 3D : un 2e paquet de décors (un seul dépasserait la limite de 100 Mo de GitHub)
	if telecharger decors3d.txt decors3d.distant; then
		if [ "$(cat decors3d.distant)" != "$(cat decors3d.txt 2>/dev/null)" ] || [ ! -s decors3d.pck ]; then
			message "Nouveau port en 3D : téléchargement (environ 75 Mo)…"
			telecharger decors3d.pck decors3d.pck || return 1
			cp decors3d.distant decors3d.txt
		fi
	fi
	# Les personnages et les objets communs aux ports 3D : à part depuis la 0.14.14 (limite de 100 Mo)
	if telecharger bibliotheque.txt bibliotheque.distant; then
		if [ "$(cat bibliotheque.distant)" != "$(cat bibliotheque.txt 2>/dev/null)" ] || [ ! -s bibliotheque.pck ]; then
			message "Personnages du jeu : téléchargement (environ 25 Mo)…"
			telecharger bibliotheque.pck bibliotheque.pck || return 1
			cp bibliotheque.distant bibliotheque.txt
		fi
	fi
	# Zeila en 3D : son propre paquet (sans lui, Zeila reste peinte)
	if telecharger zeila.txt zeila.distant; then
		if [ "$(cat zeila.distant)" != "$(cat zeila.txt 2>/dev/null)" ] || [ ! -s zeila.pck ]; then
			message "Zeila en 3D : téléchargement (environ 20 Mo)…"
			telecharger zeila.pck zeila.pck || return 1
			cp zeila.distant zeila.txt
		fi
	fi
	# Le contenu du jeu : à chaque nouvelle version
	if [ "$(cat version.distante)" != "$version_locale" ] || [ ! -s rimbaud.pck ]; then
		message "Version $(cat version.distante) : téléchargement…"
		telecharger rimbaud.pck rimbaud.pck || return 1
		cp version.distante version.txt
		message "Rimbaud est à jour : version $(cat version.txt)."
	fi
	[ -s icone.png ] || telecharger icone.png icone.png
	# Le lanceur se met à jour lui-même. S'il a changé, on relance tout de suite le nouveau :
	# il prend les nouveaux paquets (un nouveau port…) dès ce lancement, sans second lancement.
	if telecharger lanceur.sh lanceur.nouveau && [ -s lanceur.nouveau ]; then
		chmod +x lanceur.nouveau
		if ! cmp -s lanceur.nouveau lanceur.sh && [ -z "$RIMBAUD_RELANCE" ]; then
			mv lanceur.nouveau lanceur.sh
			RIMBAUD_RELANCE=1 exec bash "$DOSSIER/lanceur.sh" "$@"
		fi
		mv lanceur.nouveau lanceur.sh
	fi
	rm -f version.distante moteur.distant decors.distant decors3d.distant bibliotheque.distant zeila.distant
}

icone_essai() {
	# Une seule fois : si Gwendal retire l'icône du bureau, elle ne revient pas
	[ -e "$DOSSIER/.icone-essai" ] && return
	local bureau
	bureau=$(xdg-user-dir DESKTOP 2>/dev/null)
	[ -d "$bureau" ] || bureau="$HOME/Bureau"
	[ -d "$bureau" ] || return
	cat > "$bureau/rimbaud-essai.desktop" <<FIN
[Desktop Entry]
Type=Application
Name=Rimbaud – essai automatique
Comment=Le jeu se joue seul cinq minutes et écrit un fichier de mesures
Exec=$DOSSIER/lanceur.sh essai
Icon=$DOSSIER/icone.png
Terminal=false
Categories=Game;
FIN
	chmod +x "$bureau/rimbaud-essai.desktop"
	gio set "$bureau/rimbaud-essai.desktop" metadata::trusted true 2>/dev/null
	touch "$DOSSIER/.icone-essai"
}

# UN SEUL JEU À LA FOIS (Gwendal, 0.14.12) : deux jeux ouverts, ou un ancien qui n'a pas fini de se
# fermer, remplissent la mémoire du PC. Le verrou est tenu par le jeu et tombe tout seul quand il se ferme.
if command -v flock >/dev/null 2>&1; then
	exec 9>"$DOSSIER/.jeu-ouvert"
	if ! flock -n 9; then
		if command -v zenity >/dev/null 2>&1; then
			if ! zenity --question --title="Rimbaud" --width=420 --ok-label="Le fermer et relancer" --cancel-label="Annuler" \
				--text="Le jeu est déjà ouvert, ou n'a pas fini de se fermer.\n\nLe fermer tout de suite et le relancer ?" 2>/dev/null; then
				exit 0
			fi
			# Seulement les jeux lancés depuis ce dossier
			for p in $(pgrep -f "rimbaud.x86_64"); do
				[ "$(readlink "/proc/$p/exe" 2>/dev/null)" = "$DOSSIER/rimbaud.x86_64" ] && kill -9 "$p" 2>/dev/null
			done
			if ! flock -w 30 9; then
				message "L'ancien jeu n'arrive pas à se fermer. Redémarrez le PC avant de rejouer."
				exit 1
			fi
		else
			message "Le jeu est déjà ouvert, ou n'a pas fini de se fermer. Attendez un peu avant de le relancer."
			exit 0
		fi
	fi
fi

mise_a_jour || message "Pas de mise à jour (pas d'Internet ?). Lancement de la version installée."

if [ -x rimbaud.x86_64 ] && [ -s rimbaud.pck ] && [ -s decors.pck ]; then
	# La mémoire que le jeu libère est rendue au PC tout de suite, au lieu d'être gardée en réserve
	export MALLOC_ARENA_MAX=2 MALLOC_TRIM_THRESHOLD_=1048576 MALLOC_MMAP_THRESHOLD_=262144
	icone_essai
	if [ "$1" = "essai" ]; then
		message "Essai automatique : environ cinq minutes, ne touchez à rien."
		exec ./rimbaud.x86_64 -- --essai-auto
	fi
	exec ./rimbaud.x86_64
else
	message "Le jeu n'est pas encore installé : il faut Internet la première fois."
fi
