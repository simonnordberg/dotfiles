#!/usr/bin/env bash
set -u
script="$(dirname "$(readlink -f "$0")")/../error-policy.sh"
fails=0

check() {
  local name=$1 input=$2 want=$3 file got
  file=$(mktemp)
  printf '%s' "$input" >"$file"
  bash "$script" "$file" >/dev/null 2>&1
  got=$(cat "$file"; echo x); got=${got%x}
  if [ "$got" = "$want" ]; then
    echo "ok: $name"
  else
    echo "FAIL: $name"
    printf 'want:\n%s\ngot:\n%s\n' "$want" "$got"
    fails=$((fails + 1))
  fi
  rm -f "$file"
}

check "adds the policy" $'LogLevel warn\n' $'LogLevel warn\nErrorPolicy retry-job\n'
check "replaces another policy" $'ErrorPolicy stop-printer\nLogLevel warn\n' $'ErrorPolicy retry-job\nLogLevel warn\n'
check "leaves it alone when set" $'ErrorPolicy retry-job\n' $'ErrorPolicy retry-job\n'
check "adds a missing newline first" 'LogLevel warn' $'LogLevel warn\nErrorPolicy retry-job\n'
check "ignores commented lines" $'#ErrorPolicy stop-printer\n' $'#ErrorPolicy stop-printer\nErrorPolicy retry-job\n'

[ "$fails" -eq 0 ]
