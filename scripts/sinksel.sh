#! /usr/bin/sh

# Prompt user to select an audio output using dmenu: first the names from
# this host's audio map (screenlayout/<host>/audio-outputs), then the live
# sinks that are not in the map. minecraft_sink is never shown.

MAP="$("$HOME/.dotfiles/scripts/screenlayout-dir")/audio-outputs"

list() {
	MAPPED=""
	if [ -r "$MAP" ]; then
		awk '!/^#/ && NF { print $1 }' "$MAP"
		MAPPED="$(awk '!/^#/ && NF { print $5 }' "$MAP")"
	fi
	pactl list short sinks | cut -f2 | grep -vxF -e minecraft_sink -e "$MAPPED"
}

NAME="$(list | dmenu -i -p "Select an audio output")"

[ -n "$NAME" ] && exec "$HOME/.dotfiles/scripts/audio-out.sh" "$NAME"
