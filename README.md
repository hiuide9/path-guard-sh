# path-guard-sh

`path_guard.sh` removes duplicate entries from a `PATH` list and reports directories that no longer exist. It reads the current `PATH` by default, leaves your profile untouched, and exits non-zero when something needs fixing, so it can run from a login hook.

```
./path_guard.sh --check
./path_guard.sh --fix        # export PATH="..."
./path_guard.sh --json       # {"total":9,"unique":7,...}
```

`profile.snippet.sh` shows how to source the fix from `~/.profile`. Run the tests with `./tests/run_tests.sh`.
