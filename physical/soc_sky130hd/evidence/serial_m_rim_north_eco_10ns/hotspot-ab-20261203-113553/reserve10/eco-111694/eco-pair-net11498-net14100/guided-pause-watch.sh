#!/bin/sh
set -eu
cid="$1"
out="$2"
case "$cid" in [0-9a-f][0-9a-f]*) ;; *) exit 1 ;; esac
pid=$(pidof dockerd | awk '{print $1}')
cli=/mnt/host/wsl/docker-desktop/cli-tools/usr/bin/docker
dr() { "$cli" -H "unix:///proc/$pid/root/run/docker.sock" "$@"; }
test "$(dr inspect -f '{{.Id}}' "$cid")" = "$cid"
while :; do
  status=$(dr inspect -f '{{.State.Status}}' "$cid")
  test "$status" = running || { printf '%s status=%s\n' "$(date -Is)" "$status"; exit; }
  if test -s "$out/hold.ready"; then
    dr pause "$cid"
    test "$(dr inspect -f '{{.State.Paused}}' "$cid")" = true
    {
      printf 'time=%s\nid=%s\npaused=true\n' "$(date -Is)" "$cid"
      cat "$out/hold.ready"
      dr top "$cid" -eo pid,stat,time,comm
    } > "$out/pause-receipt.tmp"
    mv "$out/pause-receipt.tmp" "$out/pause-receipt.txt"
    exit
  fi
  sleep 1
done
