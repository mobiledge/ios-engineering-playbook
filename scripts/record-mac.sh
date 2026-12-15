#!/usr/bin/env bash
# Record the result of a Mac-tier verification so the next agent run can act on it.
#   ./scripts/record-mac.sh part-1-application-engineering 03 pass
#   ./scripts/record-mac.sh part-3-quality-engineering 02 fail "ContractTests: 2 failures"
set -euo pipefail
PART="${1:?usage: record-mac.sh <part> <NN> pass|fail [note]}"
CH=$(printf '%02d' "$((10#${2:?usage: record-mac.sh <part> <NN> pass|fail [note]}))")
RESULT="${3:?usage: record-mac.sh <part> <NN> pass|fail [note]}"
NOTE="${4:-}"
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

python3 - "$ROOT" "$PART" "$CH" "$RESULT" "$NOTE" <<'PY'
import json, sys, datetime, pathlib
root, part, ch, result, note = sys.argv[1:6]
p = pathlib.Path(root) / ".bookbot" / f"{part}.json"
s = json.loads(p.read_text())
c = s["chapters"][ch]
if result == "pass":
    c.update(mac_green=True, status="done", last_failure=None)
else:
    c.update(mac_green=False, status="awaiting-mac",
             last_failure=note or "mac tier failed (no note given)")
s["last_run"] = datetime.date.today().isoformat()
p.write_text(json.dumps(s, indent=2) + "\n")
print(f"{part} ch{ch}: {c['status']}" + (f" — {c['last_failure']}" if c["last_failure"] else ""))
PY
echo "Commit and push .bookbot/$PART.json so the next agent run sees this."
