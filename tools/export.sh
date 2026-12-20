#!/usr/bin/env bash
# Requer modelos oficiais 4.7.2.stable e o projeto já importado.
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/windows build/linux
touch build/.gdignore
godot --headless --export-release Windows
godot --headless --export-release Linux
for dir in build/linux build/windows; do
    cp THIRD_PARTY_ASSETS.md CHANGELOG.md docs/polyhaven.json docs/PERFORMANCE_05.md docs/PERFORMANCE_06.md docs/PERFORMANCE_08.md README.md docs/DEVELOPMENT_STATUS.md docs/MOVEMENT.md docs/ENGINE_LICENSES.txt "$dir/"
    cp assets/interface/LICENSE.txt "$dir/FONT_LICENSE.txt"
done
chmod +x build/linux/KingsMedieval.x86_64
