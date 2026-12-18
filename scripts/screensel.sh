#! /usr/bin/env bash

# default first, so mod+o, Enter always restores a known-good layout.
dir="$(~/.dotfiles/scripts/screenlayout-dir)"
choice=$({
	[ -x "$dir/default" ] && echo default
	find -L "$dir" -maxdepth 1 -type f -executable ! -name default -printf '%f\n' | sort
} | dmenu -i -p "Select a screen layout") || exit
# dmenu also accepts typed text: run only a real layout
[ -n "$choice" ] && [ -x "$dir/$choice" ] && [ "$(basename -- "$choice")" = "$choice" ] && "$dir/$choice"
