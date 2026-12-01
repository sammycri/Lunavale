#!/bin/sh
# This recording uses its own display, network namespace, profile and audio mix.
set -eu
kit=/var/tmp/lunavale-display.iAPEwQ/stage
export VALE_MOVIE_KIT="$kit"
export VALE_MOVIE_ENGINE=/home/sammycri/.local/bin/godot
export VALE_MOVIE_AVI="$1"
case "$VALE_MOVIE_AVI" in /mnt/c/Users/*/AppData/Local/Temp/lunavale-film-*/regresso.avi) ;; *) exit 2 ;; esac
test ! -e "$VALE_MOVIE_AVI"
test -f project.godot
unshare --user --map-root-user --mount --net --propagation private sh -eu -c '
    mount -t tmpfs -o mode=1777,size=96m tmpfs /tmp
    mkdir -m 1777 /tmp/.X11-unix
    mount -t overlay -o "lowerdir=$VALE_MOVIE_KIT/usr/bin:/usr/bin" overlay /usr/bin
    export LD_LIBRARY_PATH="$VALE_MOVIE_KIT/usr/lib/x86_64-linux-gnu"
    export PATH="$VALE_MOVIE_KIT/usr/bin:$PATH" DISPLAY=:129
    unset WAYLAND_DISPLAY
    export XDG_DATA_HOME=$(mktemp -d /tmp/lunavale-film-XXXXXX)
    export XDG_CONFIG_HOME="$XDG_DATA_HOME/config" XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
    export LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=3
    Xvfb "$DISPLAY" -screen 0 960x540x24 -nolisten tcp >/tmp/xvfb.log 2>&1 &
    server=$!
    trap "kill $server 2>/dev/null || true" EXIT
    for i in $(seq 1 100); do [ -S /tmp/.X11-unix/X129 ] && break; sleep .05; done
    test -S /tmp/.X11-unix/X129
    "$VALE_MOVIE_ENGINE" --path . --display-driver x11 --rendering-method gl_compatibility --write-movie "$VALE_MOVIE_AVI" --fixed-fps 24 --resolution 960x540 --script res://docs/evidence/e7_abertura/filmar.gd
'
