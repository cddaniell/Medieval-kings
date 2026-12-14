#!/usr/bin/env bash
# Capture gameplay using the built-in simulation. Optional --mix-only reuses frames.
set -eu
cd "$(dirname "$0")/.."
if [ "${1:-}" != "--mix-only" ]; then
    export XDG_DATA_HOME="$(mktemp -d)"
    godot --audio-driver Dummy --fixed-fps 30 -s tests/fort_reel.gd
fi
mkdir -p build
touch build/.gdignore
ffmpeg -nostdin -v error -y -framerate 30 -i /tmp/km04/%04d.jpg \
    -i assets/audio/vale.ogg -i assets/audio/brisa.ogg -i assets/audio/sino.wav \
    -filter_complex '[1:a]volume=0.58[m];[2:a]volume=0.36[v];[3:a]volume=0.18,adelay=12930:all=1[b];[m][v][b]amix=inputs=3:normalize=0,afade=t=out:st=14.4:d=1.6[a]' \
    -map 0:v -map '[a]' -t 16 -c:v libx264 -pix_fmt yuv420p -crf 16 -preset veryfast -threads 2 \
    -c:a aac -b:a 160k -movflags +faststart build/Cidadela.mp4
