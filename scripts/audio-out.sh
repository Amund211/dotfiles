#! /usr/bin/sh

# Usage: audio-out.sh <name|sink>
# Sends all audio to <name> from screenlayout/<host>/audio-outputs,
# or to a sink that is not in the map (no profile change, no port wait).
# Streams on minecraft_sink stay there: OBS records that sink on its own track.

MAP="$("$HOME/.dotfiles/scripts/screenlayout-dir")/audio-outputs"
LOG="$HOME/.cache/audio-out.log"
SKIP_SINK="minecraft_sink"
NAME="$1"

log() {
	echo "$(date '+%F %T') $NAME: $1" >>"$LOG" 2>/dev/null
}

notify() {
	notify-send "$@" >/dev/null 2>&1 || true
}

fail() {
	echo "audio-out: $1" >&2
	log "FAIL $1"
	notify -u critical "audio-out" "$1"
	exit 1
}

[ -n "$NAME" ] || fail "usage: audio-out.sh <name|sink>"

# Layout scripts start us in the background: on fast switches, the last one wins.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/audio-out.lock"
flock 9

LINE=""
[ -r "$MAP" ] && LINE="$(awk -v n="$NAME" '$1 == n { print $2, $3, $4, $5; exit }' "$MAP")"
if [ -n "$LINE" ]; then
	# shellcheck disable=SC2086
	set -- $LINE
	CARD="$1"
	PROFILE="$2"
	PORT="$3"
	SINK="$4"
else
	CARD="-"
	PORT="-"
	SINK="$NAME"
fi
[ "$SINK" != "$SKIP_SINK" ] || fail "$SKIP_SINK must never be the default"

# Some ports report "availability unknown": only "not available" fails.
port_available() {
	pactl list cards | awk -v c="$CARD" -v p="$PORT" '
		/^\tName: / { cur = $2 }
		cur == c && index($0, "\t\t" p ": ") == 1 { print (/not available\)$/ ? "no" : "yes"); exit }
	' | grep -qx yes
}

active_profile() {
	pactl list cards | awk -v c="$CARD" '
		/^\tName: / { cur = $2 }
		cur == c && /^\tActive Profile: / { print $3; exit }
	'
}

sink_exists() {
	pactl list short sinks | cut -f2 | grep -qxF "$SINK"
}

# Wait up to 5 s: HDMI ports show as available some time after xrandr.
wait_for() {
	i=0
	while ! "$@"; do
		i=$((i + 1))
		[ "$i" -le 10 ] || return 1
		sleep 0.5
	done
}

if [ "$PORT" != "-" ]; then
	wait_for port_available || fail "$NAME: port $PORT is not available"
fi

if [ "$CARD" != "-" ] && [ "$(active_profile)" != "$PROFILE" ]; then
	pactl set-card-profile "$CARD" "$PROFILE" || fail "$NAME: cannot set profile $PROFILE"
fi

if [ -n "$LINE" ]; then
	wait_for sink_exists || fail "$NAME: sink $SINK is not there"
else
	sink_exists || fail "'$NAME' is not in the map and is not a sink"
fi

# Default first: streams that follow the default move by themselves.
pactl set-default-sink "$SINK" || fail "$NAME: cannot set default sink"

SKIP_INDEX="$(pactl list short sinks | awk -v s="$SKIP_SINK" '$2 == s { print $1 }')"
pactl list short sink-inputs | awk -v skip="$SKIP_INDEX" '$2 != skip { print $1 }' |
	while read -r INPUT; do
		pactl move-sink-input "$INPUT" "$SINK" ||
			echo "audio-out: cannot move sink-input $INPUT" >&2
	done

log "OK $SINK"
# The i3blocks volume block shows the default sink, but refreshes only on signal 10
pkill -RTMIN+10 i3blocks
notify "audio-out" "Audio: $NAME"
