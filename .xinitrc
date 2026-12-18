#! /bin/sh

# ~/.xinitrc

userresources=$HOME/.dotfiles/.Xresources
usermodmap=$HOME/.dotfiles/.Xmodmap
sysresources=/etc/X11/xinit/.Xresources
sysmodmap=/etc/X11/xinit/.Xmodmap

# merge in defaults and keymaps

if [ -f $sysresources ]; then







    xrdb -merge $sysresources

fi

if [ -f $sysmodmap ]; then
    xmodmap $sysmodmap
fi

if [ -f "$userresources" ]; then







    xrdb -merge "$userresources"

fi

# Per-machine DPI, so the same font size gives the same physical size
case "$(uname -n)" in
ficdep)
    echo "Xft.dpi: 96" | xrdb -merge
    # Alacritty keeps its 110 dpi size (110/96)
    export WINIT_X11_SCALE_FACTOR=1.1458333
    ;;
teledep)
    echo "Xft.dpi: 96" | xrdb -merge
    # Alacritty slightly larger than the rest (~104 dpi)
    export WINIT_X11_SCALE_FACTOR=1.08
    ;;
esac

if [ -f "$usermodmap" ]; then
    xmodmap "$usermodmap"
fi

# start some nice programs

if [ -d /etc/X11/xinit/xinitrc.d ] ; then
 for f in /etc/X11/xinit/xinitrc.d/?*.sh ; do
  [ -x "$f" ] && . "$f"
 done
 unset f
fi

# twm &
# xclock -geometry 50x50-1+1 &
# xterm -geometry 80x50+494+51 &
# xterm -geometry 80x20+494-0 &
# exec xterm -geometry 80x66+0+0 -name login

# Setting the default screenlayout
"$(~/.dotfiles/scripts/screenlayout-dir)/default"

# hopefully start i3 with X
exec i3 -c ~/.dotfiles/i3

