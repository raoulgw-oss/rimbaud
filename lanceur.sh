#!/bin/bash
# Rimbaud – dernière version : met le jeu à jour depuis GitHub, puis le lance.
# Sans Internet, il lance simplement la version déjà installée.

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
			message "Nouveau port en 3D : téléchargement (environ 90 Mo)…"
			telecharger decors3d.pck decors3d.pck || return 1
			cp decors3d.distant decors3d.txt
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
	rm -f version.distante moteur.distant decors.distant decors3d.distant zeila.distant
}

mise_a_jour || message "Pas de mise à jour (pas d'Internet ?). Lancement de la version installée."

if [ -x rimbaud.x86_64 ] && [ -s rimbaud.pck ] && [ -s decors.pck ]; then
	exec ./rimbaud.x86_64
else
	message "Le jeu n'est pas encore installé : il faut Internet la première fois."
fi
