#!/bin/sh

exec >& $HOME/.wm.log

PATH="$PATH:$HOME/.local/bin"
PATH="$PATH:$HOME/.cargo/bin" # wiremix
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
# restart to connect to the new dbus-daemon
sv restart ~/.services/{pipewire,pipewire-pulse,wireplumber}

xset s 1200 5 \
     dpms 1210 1210 1210 \
     r rate 250 25
xss-lock -n ~/builds/xss-lock-dim-screen2.sh -- slock &
xwallpaper --zoom ~/Pictures/Wallpapers/wallhaven-zp3g6v_1920x1080.png --daemon &
gammastep -O 3000
dunst &
picom &
/usr/lib/mate-polkit/polkit-mate-authentication-agent-1 &
(sv check ~/.services/wireplumber && dwmblocks) &
playerctld &
sb-upd-mpris &

# https://wiki.archlinux.org/title/AppArmor#Get_desktop_notification_on_DENIED_actions
aa-notify -p -s 1 -w 60 -f /var/log/audit/audit.log

exec dwm
