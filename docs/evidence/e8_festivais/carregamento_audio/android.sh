#!/usr/bin/env bash
# Probe only the private QA app in a newly created, headless virtual device.
# Use the Linux SDK with the AOSP API 35 x86_64 image. Paths must be absolute.
set -euo pipefail
sdk=$1
work=$2
apk=$3
dest=$4
pkg=org.lunavale.qa.valesound
port=${5:-5580}
adb_port=${6:-5097}
serial=emulator-$port
if [[ ! -x "$sdk/emulator/emulator" || ! -x "$sdk/platform-tools/adb" || ! -d "$sdk/system-images/android-35/default/x86_64" ]];then
    echo "Missing AOSP API 35, emulator or adb"; exit 1
fi
if [[ -e "$work" ]];then
    echo "Provide a fresh scratch directory"; exit 1
fi
mkdir -p "$work/home" "$work/avd/ValleyAudio.avd"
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
cat > "$ANDROID_AVD_HOME/ValleyAudio.ini" <<EOF
avd.ini.encoding=UTF-8
path=$ANDROID_AVD_HOME/ValleyAudio.avd
target=android-35
EOF
cat > "$ANDROID_AVD_HOME/ValleyAudio.avd/config.ini" <<EOF
AvdId=ValleyAudio
avd.ini.displayname=ValleyAudio
abi.type=x86_64
hw.cpu.arch=x86_64
hw.cpu.ncore=2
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
"$sdk/emulator/emulator" -avd ValleyAudio -port "$port" -no-window -no-audio -no-snapshot -no-boot-anim \
    -camera-front none -camera-back none -gpu swangle -accel on -cores 2 -memory 2048 > "$work/emulator.log" 2>&1 &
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
adb install "$apk"
intent=$(adb shell cmd package resolve-activity --brief "$pkg" |tail -1)
adb shell am start -W -n "$intent"
for i in $(seq 1 95);do
    if adb shell run-as "$pkg" test -s files/benchmark.json 2>/dev/null;then
        adb exec-out run-as "$pkg" cat files/benchmark.json > "$dest"
        echo 'BENCH_COMPLETE'
        exit 0
    fi
    sleep 1
done
adb logcat -d -s godot |tail -12
exit 1

