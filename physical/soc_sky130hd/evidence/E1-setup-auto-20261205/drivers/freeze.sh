#!/usr/bin/env bash
set -euo pipefail
target=$1
path=$2
id=$(docker inspect -f '{{.Id}}' "$target")
while [[ "$(docker inspect -f '{{.State.Running}}' "$id")" == true ]]; do
  if [[ -s "$path/hold-ready.json" && -s "$path/last.odb" ]]; then
    ( cd "$path" && sha256sum -c last.sha256 )
    if [[ "$(docker inspect -f '{{.State.Paused}}' "$id")" == false ]]; then docker pause "$id"; fi
    {
      date -Iseconds
      docker inspect -f 'container={{.Name}} running={{.State.Running}} paused={{.State.Paused}}' "$id"
      cat "$path/hold-ready.json"
    } > "$path/pause-receipt.txt.tmp"
    mv "$path/pause-receipt.txt.tmp" "$path/pause-receipt.txt"
    exit 0
  fi
  sleep 10
done
