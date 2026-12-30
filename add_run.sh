#!/bin/sh
# Adds a run to the file of its day, `results/2026-12/2026-12-30.csv`. The run is
# JSON on the standard input. The day is that of the commit, in UTC.
set -eu
cd "$(dirname "$0")"
run=$(cat)
file=$(printf '%s' "$run" | jq -r '"results/\(.date[:7])/\(.date[:10]).csv"')
rows=$(printf '%s' "$run" | jq -r -f to_csv.jq)
mkdir -p "$(dirname "$file")"
if [ ! -e "$file" ]; then
  echo date,commit,base_commit,benchmark,base_ms,ms,base_mwords,mwords,benchmarks_changed,cpu > "$file"
fi
printf '%s\n' "$rows" >> "$file"
