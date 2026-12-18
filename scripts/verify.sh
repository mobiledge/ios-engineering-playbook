#!/usr/bin/env bash
# Verify one chapter of one part against its plan.
#
#   ./scripts/verify.sh --part part-1-application-engineering --tier cloud 03
#   ./scripts/verify.sh --part part-3-quality-engineering     --tier mac   01
#
# The part's settings (baseline, headings, ledger rule, banned names) come from the fenced
# ```verify block(s) in plans/<part>/00-*.md — read in name order, later keys win.
# Exit 0 = green. Exit 1 = red, with every failure listed.
set -uo pipefail

TIER=cloud
PART=part-1-application-engineering
while [[ $# -gt 0 ]]; do
  case "$1" in
    --tier) TIER="$2"; shift 2 ;;
    --part) PART="$2"; shift 2 ;;
    *) CH="$1"; shift ;;
  esac
done
: "${CH:?usage: verify.sh [--part <part>] [--tier cloud|mac] <NN>}"
CH=$(printf '%02d' "$((10#$CH))")

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"
[[ -d "plans/$PART" ]] || { echo "FATAL: no plans/$PART/"; exit 1; }

# ─────────────────────────────────────────── part settings
cfg() {  # cfg <key> → value of the last `key=` line across the part's ```verify blocks
  local f; for f in plans/"$PART"/00-*.md; do awk '/^```verify/{f=1;next} /^```/{f=0} f' "$f"; done \
    | grep -E "^$1=" | tail -1 | cut -d= -f2-
}
STANDALONE=$(cfg standalone)
IFS='|' read -r -a HEADINGS <<< "$(cfg headings)"
IFS='|' read -r -a FIRST_SKIPS <<< "$(cfg first_chapter_skips)"
STRUCK_MIN=$(cfg struck_min); STRUCK_MIN=${STRUCK_MIN:-none}
PART_BANNED=$(cfg banned)
BANNED_EXEMPT=$(cfg banned_exempt)

PLAN=$(ls "plans/$PART/ch$CH-"*.md 2>/dev/null | head -1)
[[ -f "$PLAN" ]] || { echo "FATAL: no plan file for chapter $CH in plans/$PART/"; exit 1; }
SLUG=$(basename "$PLAN" .md); SLUG=${SLUG#ch$CH-}
PROSE="$PART/$CH-$SLUG.md"
CODE="code/$PART/ch$CH-$SLUG"
PREV_CODE=""
if [[ "$STANDALONE" != "true" ]]; then
  PREV_N=$(printf '%02d' "$((10#$CH - 1))")
  PREV_PLAN=$(ls "plans/$PART/ch$PREV_N-"*.md 2>/dev/null | head -1)
  if [[ -n "$PREV_PLAN" ]]; then
    PREV_SLUG=$(basename "$PREV_PLAN" .md); PREV_SLUG=${PREV_SLUG#ch$PREV_N-}
    PREV_CODE="code/$PART/ch$PREV_N-$PREV_SLUG"
  fi
fi

FAILURES=()
fail() { FAILURES+=("$1"); }
note() { printf '  %s\n' "$1"; }

echo "── verify $PART · chapter $CH ($SLUG) · tier=$TIER"
echo "   prose: $PROSE"
echo "   code:  $CODE"
[[ -n "$PREV_CODE" ]] && echo "   from:  $PREV_CODE"

if [[ -n "$PREV_CODE" && ! -d "$PREV_CODE" ]]; then
  fail "previous state missing: $PREV_CODE"
fi

# ─────────────────────────────────────────── prose
if [[ ! -f "$PROSE" ]]; then
  fail "prose file missing: $PROSE"
else
  LAST_POS=0
  for h in ${HEADINGS[@]+"${HEADINGS[@]}"}; do
    [[ -z "$h" ]] && continue
    if [[ "$CH" == "01" ]]; then
      skip=0; for s in ${FIRST_SKIPS[@]+"${FIRST_SKIPS[@]}"}; do [[ "$s" == "$h" ]] && skip=1; done
      (( skip )) && continue
    fi
    POS=$(grep -n -F -m1 "## $h" "$PROSE" | cut -d: -f1)
    if [[ -z "$POS" ]]; then fail "prose missing heading: ## $h"
    elif (( POS < LAST_POS )); then fail "prose heading out of order: ## $h"
    else LAST_POS=$POS; fi
  done

  case "$STRUCK_MIN" in
    chapter)   WANT_STRUCK=$((10#$CH)) ;;
    chapter-1) WANT_STRUCK=$((10#$CH - 1)) ;;
    *)         WANT_STRUCK=0 ;;
  esac
  if (( WANT_STRUCK > 0 )); then
    GOT_STRUCK=$(grep -c '^|.*~~' "$PROSE" || true)
    (( GOT_STRUCK >= WANT_STRUCK )) || fail "ledger: expected >= $WANT_STRUCK struck-through rows, found $GOT_STRUCK"
  fi
fi

# ─────────────────────────────────────────── code folder + manifest
list_files() {  # every file under $1, minus generated artifacts and OS clutter
  ( cd "$1" && find . \( -name .DS_Store -o -name '*.xcodeproj' -o -name xcuserdata -o -name .build \
      -o -name .swiftpm -o -name DerivedData -o -name build -o -name __pycache__ \) -prune -o -type f -print \
    | sed 's|^\./||' | LC_ALL=C sort )
}

if [[ ! -d "$CODE" ]]; then
  fail "code folder missing: $CODE"
else
  MAN=$(awk '/^```manifest/{f=1;next} /^```/{f=0} f' "$PLAN")
  if [[ -z "$MAN" ]]; then
    note "plan declares no manifest — skipping file checks"
  else
    while read -r sign path; do
      [[ -z "${path:-}" ]] && continue
      case "$sign" in
        +) [[ -e "$CODE/$path" ]] || fail "manifest: missing $CODE/$path" ;;
        -) [[ ! -e "$CODE/$path" ]] || fail "manifest: should not exist: $CODE/$path" ;;
        \~) [[ -e "$CODE/$path" ]] || fail "manifest: missing modified file $CODE/$path" ;;
      esac
    done <<< "$MAN"
  fi

  # ── continuity: the file-level delta against the previous state must equal the manifest.
  #    `+` / `-` must match exactly. `~` is enforced once a plan declares any `~` line.
  if [[ -n "$PREV_CODE" && -d "$PREV_CODE" && -n "$MAN" ]]; then
    manifest_paths() {  # $1 = sign, $2 = folder a directory entry expands against
      echo "$MAN" | while read -r sign path; do
        [[ "$sign" == "$1" && -n "${path:-}" ]] || continue
        if [[ -d "$2/$path" ]]; then list_files "$2" | grep "^${path%/}/"; else echo "$path"; fi
      done | LC_ALL=C sort -u
    }
    TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
    list_files "$PREV_CODE" > "$TMP/prev"
    list_files "$CODE" > "$TMP/cur"
    LC_ALL=C comm -13 "$TMP/prev" "$TMP/cur" > "$TMP/added"
    LC_ALL=C comm -23 "$TMP/prev" "$TMP/cur" > "$TMP/removed"
    LC_ALL=C comm -12 "$TMP/prev" "$TMP/cur" | while IFS= read -r f; do
      cmp -s "$PREV_CODE/$f" "$CODE/$f" || echo "$f"
    done > "$TMP/modified"
    manifest_paths +  "$CODE"      > "$TMP/want_added"
    manifest_paths -  "$PREV_CODE" > "$TMP/want_removed"
    manifest_paths \~ "$CODE"      > "$TMP/want_modified"

    note "continuity vs $PREV_CODE: $(grep -c . "$TMP/added") added, $(grep -c . "$TMP/removed") removed, $(grep -c . "$TMP/modified") modified"
    for kind in added removed modified; do
      if [[ "$kind" == modified && ! -s "$TMP/want_modified" ]]; then
        [[ -s "$TMP/modified" ]] && note "  modified (plan declares no ~ lines, not enforced): $(tr '\n' ' ' < "$TMP/modified")"
        continue
      fi
      EXTRA=$(LC_ALL=C comm -13 "$TMP/want_$kind" "$TMP/$kind" | tr '\n' ' ')
      MISSING=$(LC_ALL=C comm -23 "$TMP/want_$kind" "$TMP/$kind" | tr '\n' ' ')
      [[ -n "$EXTRA" ]]   && fail "continuity: $kind but not in manifest: $EXTRA"
      [[ -n "$MISSING" ]] && fail "continuity: manifest says $kind, but it isn't: $MISSING"
    done
  fi

  # ── plan-specific checks: each line of a ```check block runs in the code folder and must exit 0
  CHECKS=$(awk '/^```check/{f=1;next} /^```/{f=0} f' "$PLAN")
  if [[ -n "$CHECKS" ]]; then
    N_CHECKS=0
    while IFS= read -r c; do
      [[ -z "$c" || "$c" == \#* ]] && continue
      N_CHECKS=$((N_CHECKS+1))
      ( cd "$CODE" && bash -c "$c" ) </dev/null >/dev/null 2>&1 || fail "check failed: $c"
    done <<< "$CHECKS"
    note "plan checks: $N_CHECKS run"
  fi

  # ── swift syntax check, if a toolchain exists
  if command -v swiftc >/dev/null 2>&1; then
    SYNTAX_ERRS=0
    while IFS= read -r f; do
      swiftc -parse "$f" >/dev/null 2>&1 || { fail "swift syntax error: $f"; SYNTAX_ERRS=$((SYNTAX_ERRS+1)); }
    done < <(find "$CODE" -name '*.swift' -not -path '*/.build/*')
    note "swiftc -parse: $SYNTAX_ERRS error(s)"
  else
    note "swiftc not present — syntax check skipped"
  fi
fi

# ─────────────────────────────────────────── banned names (series glossary + part glossary)
SERIES_BANNED='iTunesSearchApp|NetworkManager|APIService|MainCoordinator|NavigationManager|ObservableObject|UIViewController|pushViewController'
BANNED="$SERIES_BANNED${PART_BANNED:+|$PART_BANNED}"
HITS=$(grep -rnE "$BANNED" "$PROSE" "$CODE" 2>/dev/null | grep -v 'SKILL.md' || true)
[[ -n "$HITS" && -n "$BANNED_EXEMPT" ]] && HITS=$(echo "$HITS" | grep -vE "$BANNED_EXEMPT" || true)
[[ -n "$HITS" ]] && { fail "banned names found ($(echo "$HITS" | wc -l | tr -d ' ') hits)"; echo "$HITS" | head -10; }

# ─────────────────────────────────────────── markdown links resolve
if [[ -f "$PROSE" ]] && command -v python3 >/dev/null 2>&1; then
  BROKEN=$(python3 - "$PROSE" <<'PY'
import re, sys, pathlib
md = pathlib.Path(sys.argv[1])
bad = []
for t in re.findall(r'\]\(([^)\s]+)\)', md.read_text()):
    if t.startswith(('http://','https://','#','mailto:')): continue
    p = t.split('#')[0]
    if p and not (md.parent / p).exists(): bad.append(t)
print('\n'.join(bad))
PY
)
  [[ -n "$BROKEN" ]] && fail "broken links in $PROSE: $BROKEN"
fi

# ─────────────────────────────────────────── skills declared by the plan
while read -r skill; do
  [[ -z "$skill" ]] && continue
  SK="$CODE/.claude/skills/$skill/SKILL.md"
  [[ -f "$SK" ]] || { fail "skill missing: $SK"; continue; }
  [[ "$(head -1 "$SK")" == "---" ]] || fail "skill $skill: must open with YAML frontmatter"
  grep -qx "name: $skill" "$SK"   || fail "skill $skill: frontmatter needs 'name: $skill'"
  grep -q '^description: ' "$SK"  || fail "skill $skill: frontmatter needs a description"
  LAST_POS=0
  for h in "## Best practices" "## Acceptance checks"; do
    POS=$(grep -n -x -m1 "$h" "$SK" | cut -d: -f1)
    if [[ -z "$POS" ]]; then fail "skill $skill: missing heading: $h"
    elif (( POS < LAST_POS )); then fail "skill $skill: heading out of order: $h"
    else LAST_POS=$POS; fi
  done
  PROJECT_REFS=$(grep -nE 'Medley|`(Sources|Tests)/' "$SK" || true)
  [[ -z "$PROJECT_REFS" ]] || fail "skill $skill: must be project-agnostic, found: $(echo "$PROJECT_REFS" | head -3 | tr '\n' ' ')"
  grep -q "\`$skill\`" "$CODE/CLAUDE.md" 2>/dev/null || fail "skill $skill: not listed in CLAUDE.md"
done < <(grep -oE '^\+ \.claude/skills/[a-z0-9-]+/SKILL\.md' "$PLAN" | sed 's|^+ \.claude/skills/||; s|/SKILL\.md$||')

# ─────────────────────────────────────────── mac tier: build + test
run_mac_project() {
  local dir="$1"
  if [[ -f "$dir/project.yml" ]]; then
    ( cd "$dir" && PATH="/opt/homebrew/bin:/usr/local/bin:$PATH" command -v xcodegen >/dev/null 2>&1 && PATH="/opt/homebrew/bin:/usr/local/bin:$PATH" xcodegen generate >/dev/null 2>&1 ) \
      || { fail "xcodegen generate failed in $dir"; return; }
  fi
  local proj
  proj=$(cd "$dir" && ls -d *.xcodeproj 2>/dev/null | head -1)
  if [[ -z "$proj" ]]; then
    fail "no Xcode project in $dir (neither project.yml nor a committed .xcodeproj)"
    return
  fi
  local scheme=${proj%.xcodeproj}
  ( cd "$dir" && xcodebuild -project "$proj" -scheme "$scheme" -destination 'generic/platform=iOS Simulator' build >"$LOGDIR/build.log" 2>&1 ) \
    || { fail "xcodebuild build failed in $dir (see $LOGDIR/build.log)"; return; }
  local sim
  sim=$(xcrun simctl list devices available | grep -E '^ +iPhone ' | grep -oE '[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}' | head -1)
  if [[ -n "$sim" ]]; then
    ( cd "$dir" && xcodebuild -project "$proj" -scheme "$scheme" \
        -destination "platform=iOS Simulator,id=$sim" test >"$LOGDIR/test.log" 2>&1 ) \
      || { fail "xcodebuild test failed in $dir (see $LOGDIR/test.log)"; return; }
    local result
    result=$(grep -E 'Test run with [0-9]+ tests' "$LOGDIR/test.log" | tail -1)
    [[ -n "$result" ]] && note "$dir: ${result#*✔ }"
  else
    fail "no iOS simulator available to run tests"
  fi
}

if [[ "$TIER" == "mac" && -d "$CODE" ]]; then
  LOGDIR="${TMPDIR:-/tmp}/medley-verify"; mkdir -p "$LOGDIR"
  if ! command -v xcodebuild >/dev/null 2>&1; then
    fail "tier=mac requested but xcodebuild is not available"
  elif [[ "$STANDALONE" == "true" && -d "$CODE/starter" && -d "$CODE/final" ]]; then
    run_mac_project "$CODE/starter"
    run_mac_project "$CODE/final"
  else
    run_mac_project "$CODE"
  fi
fi

# ─────────────────────────────────────────── report
echo
if (( ${#FAILURES[@]} == 0 )); then
  echo "✅ $PART ch$CH tier=$TIER GREEN"
  exit 0
fi
echo "❌ $PART ch$CH tier=$TIER RED — ${#FAILURES[@]} failure(s):"
printf '  • %s\n' "${FAILURES[@]}"
exit 1
