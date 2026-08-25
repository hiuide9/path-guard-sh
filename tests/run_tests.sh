#!/usr/bin/env bash
# Test harness for path-guard. Plain bash, no extra tooling.
set -u

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
GUARD="$ROOT/path_guard.sh"
CHECKS=0
FAILURES=0

check() {
  _label=$1
  _expected=$2
  _actual=$3
  CHECKS=$((CHECKS + 1))
  if [ "$_expected" = "$_actual" ]; then
    printf 'ok   %s\n' "$_label"
  else
    printf 'FAIL %s (expected %s, got %s)\n' "$_label" "$_expected" "$_actual" >&2
    FAILURES=$((FAILURES + 1))
  fi
}

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/alpha" "$WORK/beta"

CLEAN="$WORK/alpha:$WORK/beta"
DOUBLE="$WORK/alpha:$WORK/beta:$WORK/alpha"
STALE="$WORK/alpha:$WORK/retired"

"$GUARD" --quiet --path "$CLEAN" >/dev/null 2>&1
check "clean list exits zero" "0" "$?"

"$GUARD" --quiet --path "$DOUBLE" >/dev/null 2>&1
check "duplicate list exits one" "1" "$?"

fixed=$("$GUARD" --fix --path "$DOUBLE")
check "fix prints deduped export" "export PATH=\"$WORK/alpha:$WORK/beta\"" "$fixed"

warnings=$("$GUARD" --path "$STALE" 2>&1 >/dev/null)
case $warnings in
  *"$WORK/retired"*) check "stale directory reported" "yes" "yes" ;;
  *) check "stale directory reported" "yes" "no" ;;
esac

summary=$("$GUARD" --path "$DOUBLE" 2>/dev/null | head -n 1)
check "summary counts duplicates" "entries 3, unique 2, duplicates 1, missing 0" "$summary"

json=$("$GUARD" --json --path "$CLEAN")
check "json reports clean" "1" "$(printf '%s' "$json" | grep -c '"clean":true')"

printf '%s checks, %s failures\n' "$CHECKS" "$FAILURES"
if [ "$FAILURES" -ne 0 ]; then
  exit 1
fi
exit 0
