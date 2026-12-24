#!/usr/bin/env bash
# Prints the current screen as one short line per useful element.
# Usage: dump-ui.sh [SERIAL]
#        dump-ui.sh --file SAVED.xml   (reads a saved uiautomator dump)
# Line format: Class "text" id=ID desc="..." [states] @centerX,centerY
set -u
export MSYS_NO_PATHCONV=1 # stops Git Bash on Windows rewriting device paths

remote=/data/local/tmp/chaos-ui.xml

fail() { echo "ERROR: $1" >&2; exit 1; }

xml=""
if [ "${1:-}" = "--file" ]; then
  xml="$(tr -d '\r' < "${2:?usage: dump-ui.sh --file SAVED.xml}")"
else
  [ -z "${1:-}" ] || export ANDROID_SERIAL="$1"
  command -v adb >/dev/null || fail "adb is not on your PATH"
  for _ in 1 2 3; do
    # Remove the old dump first so a failed one can't return a stale screen
    adb shell rm -f "$remote" >/dev/null 2>&1
    adb shell uiautomator dump "$remote" >/dev/null 2>&1
    xml="$(adb shell cat "$remote" 2>/dev/null | tr -d '\r')"
    case "$xml" in *"</hierarchy>"*) break ;; esac
    xml=""
    sleep 1
  done
fi

case "$xml" in
  *"</hierarchy>"*) ;;
  *) fail "could not read the screen; an animation may be running, or no single device is ready" ;;
esac

printf '%s\n' "$xml" | awk '
  BEGIN { RS = "<" }
  function attr(name,    key, start, rest) {
    key = " " name "=\""
    start = index($0, key)
    if (!start) return ""
    rest = substr($0, start + length(key))
    return substr(rest, 1, index(rest, "\"") - 1)
  }
  function clean(s) {
    gsub(/&#10;|\n/, "\\n", s)
    gsub(/&quot;/, "\\\"", s)
    gsub(/&apos;|&#39;/, "\047", s)
    gsub(/&lt;/, "<", s)
    gsub(/&gt;/, ">", s)
    gsub(/&amp;/, "\\&", s)
    return s
  }
  /^node / {
    text = attr("text"); desc = attr("content-desc"); id = attr("resource-id")
    hint = attr("hint"); cls = attr("class"); pkg = attr("package")

    if (pkg != "" && pkg != lastpkg) { print "# package " pkg; lastpkg = pkg }

    flags = ""
    if (attr("checkable") == "true")
      flags = flags (attr("checked") == "true" ? " checked" : " unchecked")
    if (attr("selected") == "true")   flags = flags " selected"
    if (attr("focused") == "true")    flags = flags " focused"
    if (attr("enabled") == "false")   flags = flags " disabled"
    if (attr("password") == "true")   flags = flags " password"
    if (attr("scrollable") == "true") flags = flags " scrollable"
    if (attr("clickable") == "true")  flags = flags " clickable"

    if (text == "" && desc == "" && id == "" && flags == "") next

    sub(/^.*\./, "", cls)
    sub(/^.*:id\//, "", id)
    line = cls
    # An empty field can report its hint as its text
    if (hint != "" && (text == hint || text == ""))
      line = line " empty hint=\"" clean(hint) "\""
    else if (text != "") line = line " \"" clean(text) "\""
    else if (cls ~ /EditText/) line = line " empty"
    if (id != "")    line = line " id=" id
    if (desc != "")  line = line " desc=\"" clean(desc) "\""
    if (flags != "") line = line " [" substr(flags, 2) "]"

    b = attr("bounds")
    gsub(/[^0-9-]+/, " ", b)
    split(b, p, " ")
    print line " @" int((p[1] + p[3]) / 2) "," int((p[2] + p[4]) / 2)
  }'
