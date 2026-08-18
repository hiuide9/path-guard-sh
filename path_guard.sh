#!/usr/bin/env bash
# PATH Guard: deduplicate PATH entries and warn about missing directories.
set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/dedupe.sh
. "$SCRIPT_DIR/lib/dedupe.sh"

MODE="check"
FORMAT="text"
QUIET=0
TARGET="${PATH-}"

usage() {
  cat <<'EOF'
path-guard - deduplicate PATH entries and flag missing directories

Usage: path-guard [options]

  --check       report duplicates and missing directories (default)
  --fix         print an export line with the duplicates removed
  --path LIST   inspect LIST instead of the current PATH
  --json        machine readable report
  --quiet       drop the summary line, keep the warnings
  --help        show this message

Exit codes: 0 clean, 1 problems found, 2 usage error.
EOF
}

fail_usage() {
  printf 'path-guard: %s\n' "$1" >&2
  exit 2
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --check) MODE="check" ;;
    --fix) MODE="fix" ;;
    --json) FORMAT="json" ;;
    --quiet) QUIET=1 ;;
    --help|-h) usage; exit 0 ;;
    --path)
      shift
      if [ "$#" -eq 0 ]; then
        fail_usage "--path needs a value"
      fi
      TARGET=$1
      ;;
    *) fail_usage "unknown option: $1" ;;
  esac
  shift
done

trimmed=$(pg_split "$TARGET" | while IFS= read -r entry; do pg_trim "$entry"; done)
unique=$(printf '%s\n' "$trimmed" | pg_dedupe)
missing=$(printf '%s\n' "$unique" | pg_missing)

count_entries() {
  if [ -z "$1" ]; then
    printf '0\n'
  else
    printf '%s\n' "$1" | grep -c .
  fi
}

join_entries() {
  printf '%s\n' "$1" | awk 'NF { printf "%s%s", sep, $0; sep=":" }'
}

json_array() {
  body=$(printf '%s\n' "$1" | awk 'NF { printf "%s\"%s\"", sep, $0; sep="," }')
  printf '[%s]' "$body"
}

total=$(count_entries "$trimmed")
kept=$(count_entries "$unique")
dropped=$((total - kept))
gone=$(count_entries "$missing")
suggested=$(join_entries "$unique")

if [ "$MODE" = "fix" ]; then
  printf 'export PATH="%s"\n' "$suggested"
  exit 0
fi

if [ "$FORMAT" = "json" ]; then
  if [ "$dropped" -eq 0 ] && [ "$gone" -eq 0 ]; then
    clean=true
  else
    clean=false
  fi
  printf '{"total":%s,"unique":%s,"duplicates":%s,"missing":%s,"clean":%s}\n' \
    "$total" "$kept" "$dropped" "$(json_array "$missing")" "$clean"
  if [ "$dropped" -gt 0 ] || [ "$gone" -gt 0 ]; then
    exit 1
  fi
  exit 0
fi

if [ "$QUIET" -eq 0 ]; then
  printf 'entries %s, unique %s, duplicates %s, missing %s\n' \
    "$total" "$kept" "$dropped" "$gone"
fi

if [ "$gone" -gt 0 ]; then
  printf 'missing directories:\n' >&2
  printf '%s\n' "$missing" | while IFS= read -r dir; do
    if [ -n "$dir" ]; then
      printf '  %s\n' "$dir" >&2
    fi
  done
fi

if [ "$QUIET" -eq 0 ]; then
  printf 'suggested:\nexport PATH="%s"\n' "$suggested"
fi

if [ "$dropped" -gt 0 ] || [ "$gone" -gt 0 ]; then
  exit 1
fi
exit 0
