#!/bin/sh
# Prints the commit of the last run, or nothing if there is none.
set -eu
cd "$(dirname "$0")"
for file in results/*/*.csv; do last=$file; done
[ ! -e "$last" ] || tail -n 1 "$last" | cut -d , -f 2
