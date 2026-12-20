#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
for test in smoke valley motion campaign logic integrity provisions charter fortress citadel banners council_ui crown_reel visual guard voices tailoring duel; do
    export XDG_DATA_HOME="$(mktemp -d)"
    result="$XDG_DATA_HOME/$test.log"
    status=0
    timeout -k 2 60 godot --headless -s "tests/$test.gd" > "$result" 2>&1 || status=$?
    cat "$result"
    if grep -Eq 'ERROR:|WARNING:' "$result" || [ "$status" != 0 ]; then exit 1; fi
done
