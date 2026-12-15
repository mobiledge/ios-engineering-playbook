#!/usr/bin/env bash
# Promote a part's final chapter to its shared baseline, verbatim.
#   ./scripts/promote-baseline.sh part-1-application-engineering   # → code/part-1-end
#   ./scripts/promote-baseline.sh part-2-software-architecture     # → code/part-2-end
#
# Refuses unless the final chapter is cloud-green in .bookbot/<part>.json. Re-promoting replaces
# the baseline; dependent parts that already started must then re-check their chapter 1.
#
#   --provisional  promote a final chapter whose code is built and mac-tested but whose part is
#                  unfinished (earlier chapters or prose missing). Records `baseline_provisional`
#                  in the state file so nobody mistakes it for a finished part.
set -euo pipefail
PROVISIONAL=0
if [[ "${1:-}" == "--provisional" ]]; then PROVISIONAL=1; shift; fi
PART="${1:?usage: promote-baseline.sh [--provisional] <part>}"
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

python3 - "$PART" "$NN" "$PROVISIONAL" <<'PY' || { echo "refusing: final chapter is not cloud-green (use --provisional to promote unfinished work, labelled as such)"; exit 1; }
import json, sys
import datetime
path = f".bookbot/{sys.argv[1]}.json"
s = json.load(open(path))
if sys.argv[3] == "1":
    s["baseline_provisional"] = datetime.date.today().isoformat()
    open(path, "w").write(json.dumps(s, indent=2) + "\n")
    sys.exit(0)
s.pop("baseline_provisional", None)
open(path, "w").write(json.dumps(s, indent=2) + "\n")
sys.exit(0 if s["chapters"][sys.argv[2]]["cloud_green"] else 1)
PY

rm -rf "$DEST"
mkdir -p "$DEST"
rsync -a --exclude '*.xcodeproj' --exclude xcuserdata --exclude .build --exclude DerivedData \
      --exclude .DS_Store --exclude __pycache__ "$SRC/" "$DEST/"
echo "promoted $SRC → $DEST"
echo "commit it together with the state update: git add $DEST .bookbot/$PART.json"
