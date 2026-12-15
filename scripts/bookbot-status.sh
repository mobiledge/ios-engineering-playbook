#!/usr/bin/env bash
# Show every part's pipeline at a glance, including which parts are blocked on a baseline.
#   ./scripts/bookbot-status.sh            # all parts
#   ./scripts/bookbot-status.sh part-3     # parts whose name starts with this
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
python3 - "$ROOT" "${1:-}" <<'PY'
import json, sys, pathlib
root, prefix = pathlib.Path(sys.argv[1]), sys.argv[2]
mark = {"done":"✅","awaiting-mac":"🔶","in-progress":"🔄","pending":"⬜","blocked":"❌"}
for f in sorted((root/".bookbot").glob("part-*.json")):
    s = json.loads(f.read_text())
    if prefix and not s["part"].startswith(prefix): continue
    base = s.get("starts_from")
    blocked = bool(base) and not (root/"code"/base).is_dir()
    head = f"{s['part']}  [{s.get('mode','write')}]  from {base or 'scratch'}"
    if blocked: head += f"  — BLOCKED: code/{base} not promoted yet"
    if s.get("baseline_provisional"): head += f"  — baseline PROVISIONAL since {s['baseline_provisional']}"
    if s["halted"]: head += f"  — HALTED: {s['halt_reason']}"
    if s.get("claimed_by"): head += f"  — claimed by {s['claimed_by']} ({s['claimed_at']})"
    print(head)
    for ch, c in sorted(s["chapters"].items()):
        plan = next(iter(sorted((root/"plans"/s["part"]).glob(f"ch{ch}-*.md"))), None)
        title = plan.stem[5:].replace("-", " ") if plan else "?"
        line = f"  {mark.get(c['status'],'?')} ch{ch}  {title:<46} {c['status']}"
        if c["attempts"]: line += f"  (attempt {c['attempts']})"
        print(line)
        if c["last_failure"]: print(f"        ↳ {c['last_failure'][:100]}")
    pend = [c for c, v in s["chapters"].items() if v["status"] == "awaiting-mac"]
    if pend:
        print(f"  queued for a Mac: {', '.join('ch'+c for c in pend)}  →  "
              f"./scripts/verify.sh --part {s['part']} --tier mac {pend[0]} && ./scripts/record-mac.sh {s['part']} {pend[0]} pass")
    print()
PY
