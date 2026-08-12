# path-guard-sh

Shell helper that deduplicates `PATH` entries and reports directories that are gone. It reads the current `PATH`, prints a suggested `export` line, and exits non-zero when something needs attention.
