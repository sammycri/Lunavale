#!/usr/bin/env bash
# Probe only the private QA app in a newly created, headless virtual device.
# Use the Linux SDK with the AOSP API 35 x86_64 image. Paths must be absolute.
set -euo pipefail
sdk=$1
work=$2
apk=$3
dest=$4
pkg=org.lunavale.qa.interface
port=${5:-5580}
adb_port=${6:-5097}
cores=${LUNAVALE_EMULATOR_CORES:-4}
[[ "$cores" =~ ^[1-8]$ ]] || { echo "Choose 1 to 8 emulator cores"; exit 1; }
serial=emulator-$port
if [[ ! -x "$sdk/emulator/emulator" || ! -x "$sdk/platform-tools/adb" || ! -d "$sdk/system-images/android-35/default/x86_64" ]];then
    echo "Missing AOSP API 35, emulator or adb"; exit 1
fi
if [[ -e "$work" ]];then
    echo "Provide a fresh scratch directory"; exit 1
fi
mkdir -p "$work/home" "$work/avd/ValleyInterface.avd"
export HOME="$work/home"
export ANDROID_USER_HOME="$HOME/.android"
export ANDROID_AVD_HOME="$work/avd"
export ANDROID_HOME="$sdk"
export ANDROID_SDK_ROOT="$sdk"
export ANDROID_ADB_SERVER_PORT=$adb_port
mkdir -p "$ANDROID_USER_HOME"
# Verify that the loopback ports chosen for this fixture are unused.
python3 - "$port" "$adb_port" <<'PY'
import socket,sys
for i in (int(sys.argv[1]),int(sys.argv[1])+1,int(sys.argv[2])):
    with socket.socket() as s:
        s.bind(('127.0.0.1',i))
PY
cat > "$ANDROID_AVD_HOME/ValleyInterface.ini" <<EOF
avd.ini.encoding=UTF-8
path=$ANDROID_AVD_HOME/ValleyInterface.avd
target=android-35
EOF
cat > "$ANDROID_AVD_HOME/ValleyInterface.avd/config.ini" <<EOF
AvdId=ValleyInterface
avd.ini.displayname=ValleyInterface
abi.type=x86_64
hw.cpu.arch=x86_64
hw.cpu.ncore=$cores
hw.ramSize=2048
hw.gpu.enabled=yes
hw.gpu.mode=swangle
hw.lcd.width=480
hw.lcd.height=800
hw.lcd.density=240
hw.keyboard=no
hw.audioInput=no
disk.dataPartition.size=2G
image.sysdir.1=system-images/android-35/default/x86_64/
tag.id=default
tag.display=Default
PlayStore.enabled=false
fastboot.forceColdBoot=yes
EOF
db="$sdk/platform-tools/adb"
adb() { "$db" -P "$adb_port" -s "$serial" "$@"; }
"$db" -P "$adb_port" start-server
"$sdk/emulator/emulator" -avd ValleyInterface -port "$port" -no-window -no-audio -no-snapshot -no-boot-anim \
    -camera-front none -camera-back none -gpu swangle -accel on -cores "$cores" -memory 2048 > "$work/emulator.log" 2>&1 &
epid=$!
stop() {
    adb emu kill >/dev/null 2>&1 || true
    if kill -0 "$epid" 2>/dev/null;then kill "$epid" || true;fi
    wait "$epid" || true
    "$db" -P "$adb_port" kill-server >/dev/null 2>&1 || true
}
trap stop EXIT
for i in $(seq 1 110);do
    if ! kill -0 "$epid" 2>/dev/null;then tail -8 "$work/emulator.log";exit 1;fi
    if [[ "$(adb shell getprop sys.boot_completed 2>/dev/null || true)" == 1 ]];then break;fi
    sleep 1
done
adb shell getprop ro.build.version.sdk
adb shell wm dismiss-keyguard
if [[ -n "${LUNAVALE_REFS:-}" ]];then
    [[ -s "$LUNAVALE_REFS/phase1.json" && -n "${7:-}" ]]
    mkdir "$dest"
    cp "$LUNAVALE_REFS"/*.png "$LUNAVALE_REFS"/phase{0,1}.json "$dest/"
else
# First-use fullscreen tutorial belongs to System UI and captures Back.
adb shell settings put secure immersive_mode_confirmations confirmed
backs=0
adb install --no-incremental "$apk"
intent=$(adb shell cmd package resolve-activity --brief "$pkg" |tail -1)
mkdir -p "$dest"
adb logcat -c
for phase in 0 1;do
    f="phase$phase.json"
    adb shell am start -W -n "$intent"
    for i in $(seq 1 700);do
        if adb shell run-as "$pkg" test -s "files/request_back_$backs" 2>/dev/null;then
            adb shell input keyevent KEYCODE_BACK
            adb shell run-as "$pkg" touch "files/sent_back_$backs"
            backs=$((backs+1))
            sleep 1
            adb shell pidof "$pkg" >/dev/null || { echo "Back closed the game";exit 1; }
        fi
        if adb shell run-as "$pkg" test -s files/"$f" 2>/dev/null;then
            sleep 1
            adb exec-out run-as "$pkg" cat "files/$f" > "$dest/$f"
            names=$(python3 - "$dest/$f" <<'PY'
import sys,re,json
report=json.load(open(sys.argv[1]))
for key in report['photos']:
    assert re.fullmatch(r'[a-z_]+',key)
    print(key)
PY
)
            for name in $names;do
                adb exec-out run-as "$pkg" cat "files/$name.png" > "$dest/$name.png"
            done
            break
        fi
        sleep 1
    done
    adb logcat -d -s godot AndroidRuntime > "$dest/android.log"
    [[ -s "$dest/$f" ]] || { echo "Phase $phase timeout"; exit 1; }
    python3 - "$dest/$f" <<'PY'
import sys,json
report=json.load(open(sys.argv[1]))
assert report['status']=='ready',report['failures']
print(report['stage'],report['checks'])
PY
    adb shell am force-stop "$pkg"
done
fi
if [[ -n "${7:-}" ]];then
    python3 "$(dirname "$0")/nativo.py" "$db" "$adb_port" "$serial" "$dest" "$7"
    adb logcat -d -s godot AndroidRuntime > "$dest/natural/android.log"
fi
