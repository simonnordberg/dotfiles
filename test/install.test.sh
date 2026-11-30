#!/usr/bin/env bash
set -u
src="$(dirname "$(readlink -f "$0")")/../install.sh"
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
cp "$src" "$root/install.sh"
for s in base shell flatpak aaa zzz; do
  mkdir -p "$root/services/$s"
  echo "echo install-$s" >"$root/services/$s/install.sh"
done
# shellcheck disable=SC2016
echo 'read -r answer; echo "followup-aaa $answer"' >"$root/services/aaa/followup.sh"

fails=0
check() {
  if [ "$2" = "$3" ]; then
    echo "ok: $1"
  else
    printf 'FAIL: %s\n  want: %s\n  got:  %s\n' "$1" "$2" "$3"
    fails=$((fails + 1))
  fi
}
run() {
  (cd "$root" && echo typed | bash install.sh "$@" 2>&1 | grep -E '^(install|followup)-' | paste -sd' ')
}

check "full install: followup last, with stdin" \
  "install-base install-shell install-flatpak install-aaa install-zzz followup-aaa typed" "$(run)"
check "requested services only" \
  "install-aaa install-zzz followup-aaa typed" "$(run services/aaa services/zzz)"
check "no followup for other services" "install-zzz" "$(run services/zzz)"

[ "$fails" -eq 0 ]
