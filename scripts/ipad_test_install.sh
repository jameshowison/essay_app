#!/usr/bin/env bash
# Install a tester build on a physical iPad/iPhone: release, with in-app
# feedback on (two-finger hold), and a fresh build stamp in each note.
#
#   bash scripts/ipad_test_install.sh ["Hazel iPad"]
#
# Stops the dev-ipad simulator run first: they share build/ios/.
set -euo pipefail
cd "$(dirname "$0")/.."
DEVICE="${1:-Hazel iPad}"
if [[ -p /tmp/flutter_ctl_essay_app_dev-ipad ]]; then
  bash scripts/dev_stop.sh --fifo /tmp/flutter_ctl_essay_app_dev-ipad || true
fi
bash scripts/gen_build_info.sh
bash scripts/ios_device_install.sh "$DEVICE" --release --dart-define=FEEDBACK=true
