#!/usr/bin/env bash
# Run the exported game in a separate X server and profile.
set -euo pipefail
exe=$(realpath "$1")
output=$(realpath -m "$2")
mkdir "$output"
work=$(mktemp -d "$output/session.XXXXXX")
mkdir "$work"/{data,home,cache,config,runtime}
export HOME="$work/home" XDG_DATA_HOME="$work/data" XDG_CACHE_HOME="$work/cache" XDG_CONFIG_HOME="$work/config" XDG_RUNTIME_DIR="$work/runtime"
unset WAYLAND_DISPLAY DISPLAY XAUTHORITY
export GALLIUM_DRIVER=llvmpipe LIBGL_ALWAYS_SOFTWARE=1
export LP_NUM_THREADS=3
# WSLg can have a filesystem socket at :0 without an abstract socket. Use
# a private high display and verify that neither form was in use.
screen=$((200 + $$ % 1000))
sock="/tmp/.X11-unix/X$screen"
if [[ -e "$sock" ]] || grep -Fq "$sock" /proc/net/unix;then echo "Display occupied";exit 1;fi
Xvfb ":$screen" -screen 0 1280x720x24 -nolisten tcp -nolisten unix > "$work/display.log" 2>&1 &
xp=$!
trap 'kill "$xp" 2>/dev/null || true;wait "$xp" || true' EXIT
for _i in $(seq 1 50);do
    if ! kill -0 "$xp";then tail -8 "$work/display.log";exit 1;fi
    if grep -Fq "@$sock" /proc/net/unix;then break;fi
    sleep .1
done
grep -Fq "@$sock" /proc/net/unix
printf "%s\n" "$screen" > "$work/display"
export DISPLAY=":$screen"
for stage in 0 1;do
    code=0
    log="$output/phase$stage.log"
    timeout 480 "$exe" --display-driver x11 --rendering-method gl_compatibility --audio-driver Dummy --windowed --resolution 960x540 > "$log" 2>&1 || code=$?
    result=$(find "$work/data" -name "phase$stage.json" |head -1)
    if [[ -z "$result" ]];then tail -8 "$log";exit 1;fi
    cp "$result" "$output/"
    cp "$(dirname "$result")"/*.png "$output/"
    python3 - "$result" <<'PY'
import sys,json
r=json.load(open(sys.argv[1]))
print(r['stage'],r['status'],r['checks'],r['failures'])
assert r['status']=='ready',r['failures']
PY
    if [[ "$code" != 0 ]] || grep -m3 -E 'SCRIPT ERROR:|^ERROR:' "$log";then exit 1;fi
done
