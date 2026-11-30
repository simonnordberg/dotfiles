#!/usr/bin/env bash
set -u
script="$(dirname "$(readlink -f "$0")")/../followup.sh"
unset OP_ACCOUNT
fails=0

check() {
  local name=$1 input=$2 want=$3 home got rc
  home=$(mktemp -d)
  [ $# -ge 4 ] && printf '%s' "$4" >"$home/.env"
  printf '%s' "$input" | HOME="$home" OP_ACCOUNT_PROMPT=1 bash "$script" >/dev/null 2>&1
  rc=$?
  if [ -e "$home/.env" ]; then got=$(cat "$home/.env"; echo x); got=${got%x}; else got=-; fi
  if [ "$rc" -eq 0 ] && [ "$got" = "$want" ]; then
    echo "ok: $name"
  else
    echo "FAIL: $name (rc=$rc)"
    fails=$((fails + 1))
  fi
  rm -rf "$home"
}

line=$'export OP_ACCOUNT=example.1password.com\n'
check "writes the answer" $'example.1password.com\n' "$line"
check "blank skips" $'\n' -
check "end of input skips" '' -
check "asks again after a bad address" $'x; rm -rf ~\nexample.1password.com\n' "$line"
check "keeps existing lines" $'example.1password.com\n' $'A=1\n'"$line" $'A=1\n'
check "adds a missing newline first" $'example.1password.com\n' $'A=1\n'"$line" 'A=1'
check "leaves an existing setting alone" $'example.1password.com\n' $'export OP_ACCOUNT=old\n' $'export OP_ACCOUNT=old\n'

home=$(mktemp -d)
printf 'example.1password.com\n' | HOME="$home" OP_ACCOUNT=set OP_ACCOUNT_PROMPT=1 bash "$script" >/dev/null 2>&1
if [ ! -e "$home/.env" ]; then echo "ok: set in the environment"; else echo "FAIL: set in the environment"; fails=$((fails + 1)); fi
printf 'example.1password.com\n' | HOME="$home" bash "$script" >/dev/null 2>&1
if [ ! -e "$home/.env" ]; then echo "ok: no terminal, no prompt"; else echo "FAIL: no terminal, no prompt"; fails=$((fails + 1)); fi
printf 'example.1password.com\n' | HOME="$home" OP_ACCOUNT_PROMPT=1 bash "$script" >/dev/null 2>&1
if [ "$(stat -c %a "$home/.env" 2>/dev/null)" = 600 ]; then echo "ok: new file is private"; else echo "FAIL: new file is private"; fails=$((fails + 1)); fi
rm -rf "$home"

[ "$fails" -eq 0 ]
