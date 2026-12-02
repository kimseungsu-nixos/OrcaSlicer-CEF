#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

use_cef=false
if [[ "${1:-}" == "--cef" ]]; then
  use_cef=true
fi

if [[ ! -x build/src/Release/orca-slicer ]]; then
  echo "Release build not found. Build OrcaSlicer first." >&2
  exit 1
fi

# The current multi-config install script also refers to these libraries from
# build/src, while the compiled Release artifacts live in build/src/Release.
shopt -s nullglob
ffmpeg_libs=(
  build/src/Release/libavformat.so*
  build/src/Release/libavcodec.so*
  build/src/Release/libavutil.so*
  build/src/Release/libswresample.so*
  build/src/Release/libswscale.so*
)
if (( ${#ffmpeg_libs[@]} > 0 )); then
  cp -L "${ffmpeg_libs[@]}" build/src/
fi
shopt -u nullglob

nix-shell --run 'cmake --install build --config Release' \
  >build/nix-package-install.log 2>&1 || {
    tail -80 build/nix-package-install.log >&2
    exit 1
  }

nix-build package.nix --arg useCef "$use_cef" -o result-nix
