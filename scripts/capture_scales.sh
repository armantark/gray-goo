#!/bin/bash
# Recreate the scene picker photographs with a deterministic game clock, then import the WebPs.
set -euo pipefail
cd "$(dirname "$0")/.."
engine=/Applications/Godot.app/Contents/MacOS/Godot
"$engine" --audio-driver Dummy --path . --resolution 960x540 --fixed-fps 30 \
    --script scripts/capture_scales.gd -- "$@"
"$engine" --headless --path . --import --editor --quit
