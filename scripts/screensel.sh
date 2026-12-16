#! /usr/bin/env bash

# default first, so mod+o, Enter always restores a known-good layout.
dir=~/.screenlayout
choice=$({
	[ -x "$dir/default" ] && echo "$dir/default"
	find -L "$dir" -type f -executable ! -name default | sort
} | dmenu -i -p "Select a screen layout") || exit
"$choice"
