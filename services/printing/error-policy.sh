#!/usr/bin/env bash
set -eu
conf=$1

if grep -q '^ErrorPolicy ' "$conf"; then
  sed -i 's/^ErrorPolicy .*/ErrorPolicy retry-job/' "$conf"
else
  [ -s "$conf" ] && [ -n "$(tail -c1 "$conf")" ] && echo >>"$conf"
  echo 'ErrorPolicy retry-job' >>"$conf"
fi
