#!/usr/bin/env bash
# Pull tester notes (lib/feedback/) off a device into feedback_inbox/<device>/:
# one .json, one .png screenshot and one line in notes.md per note.
#
#   bash scripts/pull_feedback.sh "Hazel iPad"     # physical iOS (unlocked)
#   bash scripts/pull_feedback.sh macos            # the macOS dev app
#
# Notes stay on the device; pulling again only adds new ones.
set -euo pipefail
cd "$(dirname "$0")/.."
DEVICE="${1:?usage: $0 <device name | macos>}"
BUNDLE=name.howison.essayApp
# macOS adds a bundle-id folder under Application Support; iOS doesn't.
MAC_STORE="$HOME/Library/Containers/$BUNDLE/Data/Library/Application Support/$BUNDLE/store"
IOS_STORE="Library/Application Support/store"
OUT="feedback_inbox/$DEVICE"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
mkdir -p "$OUT"

if [[ "$DEVICE" == macos ]]; then
  cp "$MAC_STORE"/feedback.*.json "$TMP"/ 2>/dev/null || true
else
  xcrun devicectl device copy from --device "$DEVICE" \
    --domain-type appDataContainer --domain-identifier "$BUNDLE" \
    --source "$IOS_STORE" --destination "$TMP/store" >/dev/null \
    || { echo "copy failed: is $DEVICE unlocked and plugged in?" >&2; exit 1; }
  find "$TMP/store" -name 'feedback.*.json' -exec mv {} "$TMP"/ \;
fi

python3 -I - "$TMP" "$OUT" <<'PY'
import base64, glob, json, os, sys
src, out = sys.argv[1], sys.argv[2]
new = 0
for path in sorted(glob.glob(os.path.join(src, 'feedback.*.json'))):
    name = os.path.basename(path)[:-5]
    if os.path.exists(os.path.join(out, name + '.json')):
        continue
    rec = json.load(open(path))
    png = rec.pop('screenshotPng', None)
    if png:
        open(os.path.join(out, name + '.png'), 'wb').write(base64.b64decode(png))
    json.dump(rec, open(os.path.join(out, name + '.json'), 'w'), indent=2)
    with open(os.path.join(out, 'notes.md'), 'a') as md:
        md.write(f"- **{rec['at'][:19]}** · {rec['screen']} · build {rec['build']}\n"
                 f"  - {rec['text']}\n  - last action: {rec.get('lastAction')}\n"
                 f"  - screenshot: {name + '.png' if png else 'none'}\n")
    new += 1
print(f"{new} new note(s) in {out}/ (see notes.md)")
PY
