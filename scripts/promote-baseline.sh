#!/usr/bin/env bash
# Promote a part's final chapter to its shared baseline, verbatim.
#   ./scripts/promote-baseline.sh part-1-application-engineering   # → code/part-1-end
#   ./scripts/promote-baseline.sh part-2-software-architecture     # → code/part-2-end
#
# By default verifies the final chapter with `--tier cloud` before promoting.
# Pass `--force` to promote an unfinished provisional baseline.
set -euo pipefail
FORCE=0
if [[ "${1:-}" == "--force" || "${1:-}" == "--provisional" ]]; then FORCE=1; shift; fi
PART="${1:?usage: promote-baseline.sh [--force] <part>}"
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

if (( ! FORCE )); then
  ./scripts/verify.sh --part "$PART" --tier cloud "$NN"
fi

rm -rf "$DEST"
mkdir -p "$DEST"
rsync -a --exclude '*.xcodeproj' --exclude xcuserdata --exclude .build --exclude DerivedData \
      --exclude .DS_Store --exclude __pycache__ "$SRC/" "$DEST/"
echo "promoted $SRC → $DEST"
