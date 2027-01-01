#!/bin/bash
# Read-only macOS metrics. Serve a disposable copy directly via file://.
set -eu
export LC_ALL=C
cd "$(dirname "$0")"
umask 077
session=$(mktemp -d "${TMPDIR:-/tmp}/orbit.XXXXXXXX")
cleanup() {
  rm -f "$session/index.html" "$session/next.tmp" "$session/sample.js"
  rmdir "$session"
}
trap cleanup EXIT
trap 'exit 0' INT TERM HUP
cp index.html "$session/index.html"

sample() {
  # The last three columns of macOS iostat are the load averages.
  cpu=$(iostat -c 2 -w 1 2>/dev/null | awk 'END{if(NF>=6 && $(NF-3)~/^[0-9]+$/)print 100-$(NF-3)}')
  total=$(sysctl -n hw.memsize 2>/dev/null | awk '/^[0-9]+$/{print $1/1073741824}')
  used=$(vm_stat 2>/dev/null | awk '
    NR==1{p=$8}
    /Pages active:|Pages wired down:|Pages occupied by compressor:/{s+=$NF}
    END{if(s && p)printf "%.2f",s*p/1073741824}')
  disk=$(df -k /System/Volumes/Data 2>/dev/null | awk 'NR==2 && $2>0{printf "%.1f,%.1f",($2-$4)/976562.5,$2/976562.5}')
  battery=$(pmset -g batt 2>/dev/null | awk -F% '/%/{sub(/^.*[[:space:]]/,"",$1);if($1~/^[0-9]+$/)print $1;exit}')
  load=$(uptime 2>/dev/null | awk 'NF>=3 && $(NF-2)~/^[0-9.]+$/{print $(NF-2)}')
  printf 'window.sample=[%s,%s,%s,%s,%s,%s,%s];\n' \
    "${cpu:-null}" "${used:-null}" "${total:-null}" "${disk:-null,null}" \
    "${battery:-null}" "${load:-null}" "$(date +%s)" > "$session/next.tmp"
  mv "$session/next.tmp" "$session/sample.js"
}
sample
if [ "${1:-}" = --test ]; then
  cat "$session/sample.js"
  exit 0
fi
echo 'Orbit • Press Ctrl+C to stop monitoring'
open "$session/index.html"
while sleep 3; do
  sample
done
