#!/bin/sh
set -eu
root=/var/tmp/lunavale-stardew-bench
ns=$(cat "$root/namespace.pid")
[ -s "/proc/$ns/root/tmp/.X42-lock" ]
[ "$(readlink "/proc/$ns/ns/mnt")" != "$(readlink /proc/self/ns/mnt)" ]
exec nsenter --target "$ns" --user --mount --net --preserve-credentials -- env \
    DISPLAY=:42 LUNAVALE_PRIVATE_X=1 TMPDIR="$root/Pipe" \
    "LD_LIBRARY_PATH=$root/Extra/usr/lib/x86_64-linux-gnu" \
    "PATH=$root/Extra/usr/bin:/usr/bin:/bin" "$@"
