#!/usr/bin/env bash
# Install a tester build on a physical iPad/iPhone: release, with in-app
# feedback on (two-finger hold), and a fresh build stamp in each note.
#
#   bash scripts/ipad_test_install.sh ["Hazel iPad"]
#
# Builds from a mirror of this working tree (uncommitted changes included)
# with its own build/, so a dev-ipad simulator run keeps going: the two used
# to share build/ios/, and the install had to stop the simulator.
set -euo pipefail
cd "$(dirname "$0")/.."
DEVICE="${1:-Hazel iPad}"
MIRROR="${ESSAY_DEVICE_MIRROR:-$HOME/Library/Caches/essay_app-device-build}"
bash scripts/gen_build_info.sh
mkdir -p "$MIRROR"
# --delete drops files removed here; excluded paths (the mirror's own build/,
# .dart_tool/, Pods) are kept between runs, so later builds are incremental.
rsync -a --delete \
  --exclude '/.git/' --exclude '/build/' --exclude '/.dart_tool/' \
  --exclude '/ios/Pods/' --exclude '/macos/Pods/' \
  --exclude '/flutter_run*.log' --exclude '/device_install.log' \
  --exclude '/feedback_inbox/' \
  ./ "$MIRROR/"
echo "building in $MIRROR (log: $MIRROR/device_install.log)"
bash "$MIRROR/scripts/ios_device_install.sh" "$DEVICE" --release --dart-define=FEEDBACK=true
