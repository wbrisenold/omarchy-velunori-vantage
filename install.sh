#!/usr/bin/env bash
# Install Velunori's bar and lock screen, then apply the Omarchy theme overlay.

set -euo pipefail

ROOT=$(cd "$(dirname "$0")" && pwd)
DEST=${VELUNORI_DIR:-$HOME/.local/share/velunori}
SHELL_DIR=${OMARCHY_PATH:-/usr/share/omarchy}/shell

LIB_COMMIT=d4f6fee
BAR_COMMIT=86d605f
LOCK_COMMIT=c50e6cb

command -v git >/dev/null || {
  echo "git is required" >&2
  exit 1
}
[[ -f $SHELL_DIR/plugins/lock/Service.qml ]] || {
  echo "Omarchy shell not found at $SHELL_DIR" >&2
  exit 1
}

mkdir -p "$DEST"

clone() {
  local name=$1 commit=$2
  if [[ -d $DEST/$name/.git ]]; then
    echo "keep $DEST/$name"
    return 0
  fi
  git clone --quiet "https://github.com/Velunori/$name.git" "$DEST/$name"
  git -C "$DEST/$name" checkout --quiet "$commit"
}

clone lib "$LIB_COMMIT"
clone bar "$BAR_COMMIT"
clone lockscreen "$LOCK_COMMIT"

cp -a "$ROOT/overlay/." "$DEST/"
# Omarchy 4.6 lock service carries API the Velunori clone predates.
cp "$SHELL_DIR/plugins/lock/Service.qml" "$DEST/lockscreen/Service.qml"

bash "$DEST/lib/scripts/install-local.sh"
bash "$DEST/bar/scripts/install-local.sh"
( cd "$DEST" && bash lockscreen/scripts/install-local.sh )

# Orbit: three floating capsules.
python3 - <<'PY'
import json
import pathlib

path = pathlib.Path.home() / ".config/omarchy/shell.json"
data = json.loads(path.read_text())
bar = data.get("bar")
if isinstance(bar, dict) and bar.get("id") == "velunori.bar":
    bar.setdefault("velunori", {})["style"] = "orbit"
    path.write_text(json.dumps(data, indent=2) + "\n")
    print("layout set to orbit")
else:
    print("bar not active yet; choose Orbit from the bar settings")
PY

echo
echo "Done. Reload the shell if the bar does not change: omarchy-restart-shell"
