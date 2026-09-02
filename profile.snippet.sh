#!/usr/bin/env bash
# Add to ~/.profile: cleans PATH once per login shell.
# PATH_GUARD_HOME points at the checkout; override it before sourcing if needed.

PATH_GUARD_HOME="${PATH_GUARD_HOME:-$HOME/.local/share/path-guard}"

if [ -x "$PATH_GUARD_HOME/path_guard.sh" ]; then
  _guard_line=$("$PATH_GUARD_HOME/path_guard.sh" --fix 2>/dev/null)
  case $_guard_line in
    export\ PATH=*) eval "$_guard_line" ;;
  esac
  unset _guard_line
fi
