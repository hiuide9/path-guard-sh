#!/usr/bin/env bash
# Helper functions for path-guard. Sourced by path_guard.sh, not executed.
set -u

pg_trim() {
  _pg_value=$1
  while [ "$_pg_value" != "/" ] && [ "${_pg_value%/}" != "$_pg_value" ]; do
    _pg_value=${_pg_value%/}
  done
  printf '%s\n' "$_pg_value"
}

pg_split() {
  _pg_rest=$1
  while [ -n "$_pg_rest" ]; do
    case $_pg_rest in
      *:*)
        _pg_item=${_pg_rest%%:*}
        _pg_rest=${_pg_rest#*:}
        ;;
      *)
        _pg_item=$_pg_rest
        _pg_rest=""
        ;;
    esac
    if [ -n "$_pg_item" ]; then
      printf '%s\n' "$_pg_item"
    fi
  done
}

pg_dedupe() {
  _pg_seen=" "
  while IFS= read -r _pg_entry; do
    if [ -z "$_pg_entry" ]; then
      continue
    fi
    case $_pg_seen in
      *" $_pg_entry "*) continue ;;
    esac
    _pg_seen="$_pg_seen$_pg_entry "
    printf '%s\n' "$_pg_entry"
  done
}

pg_missing() {
  while IFS= read -r _pg_entry; do
    if [ -z "$_pg_entry" ]; then
      continue
    fi
    if [ ! -d "$_pg_entry" ]; then
      printf '%s\n' "$_pg_entry"
    fi
  done
}
