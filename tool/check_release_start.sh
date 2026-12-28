#!/bin/sh
# Starts the finished Android app on the connected phone or emulator and fails
# when it does not stay open. The app tests cannot see what the release build
# leaves out, and that once stopped the app at its start.
#
#     flutter build apk --release
#     sh tool/check_release_start.sh
set -eu
app=com.diiosolns.nizypdf
apk=${1:-build/app/outputs/flutter-apk/app-release.apk}

fail() {
  echo "FAILED: $1"
  adb logcat -d -b crash | tail -40
  exit 1
}

adb push "$apk" /data/local/tmp/nizy.apk >/dev/null
adb shell pm install -r /data/local/tmp/nizy.apk
adb shell rm /data/local/tmp/nizy.apk
adb shell am force-stop $app
adb logcat -c

# -W would wait for ever when the app stops at once.
adb shell am start -n $app/.MainActivity >/dev/null
seconds=0
until adb logcat -d | grep -q "Displayed $app"; do
  [ $seconds -lt 60 ] || fail "nothing on screen after a minute"
  adb logcat -d -b crash | grep -q "Process: $app" && fail "the app crashed"
  sleep 2
  seconds=$((seconds + 2))
done
# Time for the work that waits until after the first frame.
sleep 10
[ -n "$(adb shell pidof $app)" ] || fail "the app closed itself"
adb logcat -d -b crash | grep -q "Process: $app" && fail "the app crashed"
echo "OK: the release build starts and stays open"
