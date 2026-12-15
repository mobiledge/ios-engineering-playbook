#!/usr/bin/env bash
# Promote a part's final chapter to its shared baseline, verbatim.
#   ./scripts/promote-baseline.sh part-1-application-engineering   # → code/part-1-end
#   ./scripts/promote-baseline.sh part-2-software-architecture     # → code/part-2-end
#
# Refuses unless the final chapter is cloud-green in .bookbot/<part>.json. Re-promoting replaces
# the baseline; dependent parts that already started must then re-check their chapter 1.
set -euo pipefail
PART="${1:?usage: promote-baseline.sh <part>}"
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"

case "$PART" in
  part-1-application-engineering) DEST=code/part-1-end ;;
  part-2-software-architecture)   DEST=code/part-2-end ;;
  *) echo "only Part I and Part II have baselines"; exit 1 ;;
esac

LAST_PLAN=$(ls plans/"$PART"/ch[0-9][0-9]-*.md | sort | tail -1)
LAST=$(basename "$LAST_PLAN" .md)
SRC="code/$PART/$LAST"
NN=${LAST:2:2}
[[ -d "$SRC" ]] || { echo "missing $SRC"; exit 1; }

python3 - "$PART" "$NN" <<'PY' || { echo "refusing: final chapter is not cloud-green"; exit 1; }
import json, sys
s = json.load(open(f".bookbot/{sys.argv[1]}.json"))
sys.exit(0 if s["chapters"][sys.argv[2]]["cloud_green"] else 1)
PY

rm -rf "$DEST"
mkdir -p "$DEST"
rsync -a --exclude '*.xcodeproj' --exclude xcuserdata --exclude .build --exclude DerivedData \
      --exclude .DS_Store --exclude __pycache__ "$SRC/" "$DEST/"
echo "promoted $SRC → $DEST"
echo "commit it together with the state update: git add $DEST .bookbot/$PART.json"
