#!/bin/sh
set -eu
test -f project.godot
test -s docs/evidence/e7_abertura/capturar.gd
test -s assets/art/opening/valley_wordmark.png.import
test -s scripts/intro_film.gd
case "${1:-galeria}" in
    galeria) LUNAVALE_OPENING_SCENE=capturar ;;
    titulo) LUNAVALE_OPENING_SCENE=animar_titulo ;;
    modem) LUNAVALE_OPENING_SCENE=validar_modem ;;
    *) exit 2 ;;
esac
export LUNAVALE_OPENING_SCENE
kit=/var/tmp/lunavale-display.iAPEwQ/stage
engine=/home/sammycri/.local/bin/godot
test -x "$kit/usr/bin/Xvfb"
test -x "$engine"
export LUNAVALE_CAPTURE_KIT="$kit" LUNAVALE_CAPTURE_GODOT="$engine"
unshare --user --map-root-user --mount --net --propagation private sh -eu -c '
    mount -t tmpfs -o mode=1777,size=96m tmpfs /tmp
    mkdir -m 1777 /tmp/.X11-unix
    mount -t overlay -o "lowerdir=$LUNAVALE_CAPTURE_KIT/usr/bin:/usr/bin" overlay /usr/bin
    export LD_LIBRARY_PATH="$LUNAVALE_CAPTURE_KIT/usr/lib/x86_64-linux-gnu"
    export PATH="$LUNAVALE_CAPTURE_KIT/usr/bin:$PATH"
    export DISPLAY=:108
    unset WAYLAND_DISPLAY
    export XDG_DATA_HOME=$(mktemp -d /tmp/lunavale-opening-XXXXXX)
    export LUNAVALE_OPENING_QA="$XDG_DATA_HOME" XDG_CONFIG_HOME="$XDG_DATA_HOME/config" XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
    export LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=2
    Xvfb "$DISPLAY" -screen 0 1600x960x24 -nolisten tcp > /tmp/xvfb.log 2>&1 &
    server=$!
    trap "kill $server 2>/dev/null || true" EXIT
    for i in $(seq 1 100); do [ -S /tmp/.X11-unix/X108 ] && break; sleep 0.05; done
    if [ ! -S /tmp/.X11-unix/X108 ]; then cat /tmp/xvfb.log; exit 2; fi
    "$LUNAVALE_CAPTURE_GODOT" --path . --display-driver x11 --rendering-method gl_compatibility --audio-driver Dummy --script "res://docs/evidence/e7_abertura/$LUNAVALE_OPENING_SCENE.gd"
    if [ "$LUNAVALE_OPENING_SCENE" = animar_titulo ]; then
        python3 docs/evidence/e7_abertura/montar_titulo.py "$XDG_DATA_HOME/quadros" docs/evidence/e7_abertura/capturas/titulo-animado.webp
    elif [ "$LUNAVALE_OPENING_SCENE" = validar_modem ]; then
        python3 docs/evidence/e7_abertura/montar_filme.py --modem "$XDG_DATA_HOME/frames-modem" docs/evidence/e7_abertura/capturas
    elif [ "$LUNAVALE_OPENING_SCENE" = capturar ]; then
        python3 docs/evidence/e7_abertura/montar_filme.py "$XDG_DATA_HOME/montagem" docs/evidence/e7_abertura/capturas
    fi
'
