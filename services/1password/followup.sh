#!/usr/bin/env bash
set -euo pipefail

env_file="$HOME/.env"

if [ -n "${OP_ACCOUNT:-}" ] || grep -qsE '^(export )?OP_ACCOUNT=' "$env_file"; then
  exit 0
fi

if [ ! -t 0 ] && [ -z "${OP_ACCOUNT_PROMPT:-}" ]; then
  echo "OP_ACCOUNT is not set; add it to ~/.env"
  exit 0
fi

while read -rp "Default 1Password account address (blank to skip): " address; do
  if [ -z "$address" ]; then
    echo "Skipped; the next install asks again"
    break
  fi
  if [[ "$address" =~ ^[a-z0-9-]+\.1password\.(com|eu|ca)$ ]]; then
    umask 077
    if [ -s "$env_file" ] && [ -n "$(tail -c1 "$env_file")" ]; then echo >>"$env_file"; fi
    echo "export OP_ACCOUNT=$address" >>"$env_file"
    break
  fi
  echo "Expected an address like example.1password.com" >&2
done
