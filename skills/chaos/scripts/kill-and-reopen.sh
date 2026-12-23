#!/usr/bin/env bash
# Simulates Android process death, then reopens the app from its launcher.
# Usage: kill-and-reopen.sh PACKAGE [SERIAL] [ACTIVITY]
# Pass "" as SERIAL to give only an ACTIVITY (for example com.app/.MainActivity).
set -u

pkg="${1:-}"
serial="${2:-}"
activity="${3:-}"

fail() { echo "ERROR: $1" >&2; exit 1; }

[ -n "$pkg" ] || fail "usage: kill-and-reopen.sh PACKAGE [SERIAL] [ACTIVITY]"
command -v adb >/dev/null || fail "adb is not on your PATH"

# adb itself reads ANDROID_SERIAL
[ -z "$serial" ] || export ANDROID_SERIAL="$serial"

[ "$(adb get-state 2>/dev/null | tr -d '\r')" = "device" ] ||
  fail "no single ready device; start an emulator or pass a SERIAL"

pid() { adb shell pidof "$pkg" | tr -d '\r'; }

old="$(pid)"
[ -n "$old" ] || fail "$pkg is not running; open it first"

if [ -z "$activity" ]; then
  activity="$(adb shell cmd package resolve-activity --brief \
    -c android.intent.category.LAUNCHER "$pkg" | tr -d '\r' | tail -n 1)"
fi
case "$activity" in
  "$pkg"/*) ;;
  *) fail "could not find one launcher activity; pass it as ACTIVITY" ;;
esac

adb shell input keyevent KEYCODE_HOME
sleep 3

for _ in 1 2 3; do
  adb shell am kill "$pkg"
  sleep 1
  [ -n "$(pid)" ] || break
done
[ -z "$(pid)" ] ||
  fail "$pkg is still running; a foreground service may be keeping it alive"

adb shell am start -a android.intent.action.MAIN \
  -c android.intent.category.LAUNCHER -n "$activity" >/dev/null
sleep 3

new="$(pid)"
[ -n "$new" ] || fail "$pkg did not come back; check adb logcat -d -b crash"

echo "OK: process $old was killed and $pkg restarted as process $new"
