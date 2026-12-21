#!/bin/sh

exec >& $HOME/.wm.log

PATH="$PATH:$HOME/.local/bin"
PATH="$PATH:$HOME/.cargo/bin"
export PATH

export GTK_THEME=Adwaita:dark
export NO_AT_BRIDGE=1 # disable at-spi-bus-launcher https://bbs.archlinux.org/viewtopic.php?id=237697

userresources=$HOME/.Xresources
if [ -f "$userresources" ]; then
    xrdb -merge "$userresources"
fi
if [ -d /etc/X11/xinit/xinitrc.d ]; then
    for f in /etc/X11/xinit/xinitrc.d/* ; do
        [ -x "$f" ] && . "$f"
    done
    unset f
fi

xset s 1200 5 \
     dpms 1210 1210 1210 \
     r rate 250 25
xss-lock -n ~/builds/xss-lock-dim-screen2.sh -- slock &
xwallpaper --zoom ~/Pictures/Wallpapers/wallhaven-1qkzd9_1920x1080.png --daemon &
gammastep -O 3000
artix-pipewire-launcher &
dunst &
picom &
(sleep 2 && dwmblocks) & # hacky, avoid defuncts if sb-vol runs before wireplumber
/usr/lib/mate-polkit/polkit-mate-authentication-agent-1 &
playerctld &
sb-upd-mpris &

# https://wiki.archlinux.org/title/AppArmor#Get_desktop_notification_on_DENIED_actions
aa-notify -p -s 1 -w 60 -f /var/log/audit/audit.log

exec dwm
