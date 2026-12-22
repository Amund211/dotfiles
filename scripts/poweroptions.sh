#! /usr/bin/bash

# Optionally pass screenlocker as only argument

options="Nothing\nShutdown\nReboot\nDisk-suspend\nHybrid-suspend\nRAM-suspend\nUEFI/BIOS\nWindows\nSuspend to Windows"

boot_windows_next() {
	local entry
	entry=$(efibootmgr | sed -nE '/Windows/s/^Boot([0-9A-Fa-f]{4}).*/\1/p' | head -n 1)

	# efibootmgr does not reject an empty boot number.
	if [ -z "$entry" ]; then
		notify-send -u critical "Power options" "No Windows boot entry found"
		return 1
	fi

	if ! sudo -n efibootmgr -n "$entry"; then
		notify-send -u critical "Power options" "Could not set Windows as the next boot"
		return 1
	fi
}

chosen=$(echo -e "$options" | dmenu -i -p "What action to perform?")

case "$chosen" in
Nothing) : ;;
Shutdown) shutdown -h now ;;
Reboot) reboot ;;
Disk-suspend) eval "$1" && systemctl hibernate ;;
Hybrid-suspend) eval "$1" && systemctl hybrid-sleep ;;
RAM-suspend) eval "$1" && systemctl suspend ;;
UEFI/BIOS) systemctl reboot --firmware-setup ;;
Windows) boot_windows_next && reboot ;;
"Suspend to Windows") boot_windows_next && { eval "$1" && systemctl hibernate || sudo -n efibootmgr -N; } ;;
esac
