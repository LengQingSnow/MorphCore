#!/usr/bin/env bash
set -euo pipefail
# Build private tools in the Linux home. Prerequisites are listed in README.md.
out=$(cd "$(dirname "$0")" && pwd)
cache=${SRAM_LVS_CACHE:-$HOME/projects/morphcore-sram-lvs}
mkdir -p "$cache"
cd "$cache"
magic_sha=6ca126a72484ac58d1a7116fe5a32ce162b9a15c
netgen_sha=676cca3747e60f730557f7037675ec7909770a9e
pdk_sha=0fe599b2afb6708d281543108caf8310912f54af
tar_sha=970d671d28ffcc4dcc9bc9c22d5ed3924c4ec308751fa8536b195eb2d60c3209
for entry in magic netgen; do
  ref=magic_sha
  if [[ $entry == netgen ]]; then ref=netgen_sha; fi
  sha=${!ref}
  if [[ ! -d $entry-src/.git ]]; then
    git init -q "$entry-src"
    git -C "$entry-src" remote add origin "https://github.com/RTimothyEdwards/$entry.git"
  fi
  if ! git -C "$entry-src" cat-file -e "$sha^{commit}" 2>/dev/null; then
    git -C "$entry-src" fetch --depth 1 origin "$sha"
  fi
  git -C "$entry-src" checkout -q --detach "$sha"
done
if [[ ! -f common.tar.zst ]]; then
  curl -fLsS --retry 3 -o common.tar.zst "https://github.com/chipfoundry/volare/releases/download/sky130-$pdk_sha/common.tar.zst"
fi
echo "$tar_sha  common.tar.zst" | sha256sum -c -
mkdir -p pdk
tar -xf common.tar.zst -C pdk --wildcards --no-anchored 'sky130A/libs.tech/magic/*' 'sky130A/libs.tech/netgen/*'
for entry in magic netgen; do
  (
    cd "$entry-src"
    ./configure --prefix="$cache/binroot" --with-tcl=/usr/lib/x86_64-linux-gnu/tcl8.6 --with-tk=/usr/lib/x86_64-linux-gnu/tk8.6
    make -j2
    make install
  ) > "$cache/$entry-build.log" 2>&1
  test -x "$cache/binroot/bin/$entry"
done
find "$cache/pdk" -name 'sky130A.tech' -o -name '*setup.tcl'
