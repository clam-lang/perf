#!/bin/sh
# Adds a run to the file of today in UTC, `results/2026-12/2026-12-30.csv`. The
# run is JSON on the standard input.
#
# It is the day of the run and not of the commit, as `last_commit.sh` takes the
# last row of the last file, and a commit can have an earlier date than its parent.
set -eu
cd "$(dirname "$0")"
rows=$(jq -r -f to_csv.jq)
if [ -z "$rows" ]; then
  echo "the run has no benchmarks" >&2
  exit 1
fi
file=results/$(date -u +%Y-%m/%Y-%m-%d).csv
mkdir -p "$(dirname "$file")"
if [ ! -e "$file" ]; then
  echo date,commit,base_commit,benchmark,base_ms,ms,base_mwords,mwords,benchmarks_changed,cpu > "$file"
fi
printf '%s\n' "$rows" >> "$file"
