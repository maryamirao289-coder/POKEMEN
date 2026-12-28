#!/bin/bash
# Runs as the same unprivileged UID as the arena, inside a one-off container.
set -euo pipefail
umask 077
dir=/var/lib/windbell
case "$1" in
  backup) cd "$dir"; exec tar czf - -- season-*.jsonl ;;
  verify|restore) ;;
  *) exit 2 ;;
esac
inspect() {
  godot --headless --path /game --script server/headless.gd -- "$@" </dev/null
}
season=$(inspect --season-file | sed -n 's/^CURRENT //p')
[[ "$season" =~ ^season-[0-9]+\.jsonl$ ]] || exit 1
target="$dir/$season"
scratch=$(mktemp /tmp/season.XXXXXXXX)
stage=
cleanup() {
  rm -f -- "$scratch"
  if [[ -n "$stage" ]]; then rm -f -- "$stage"; fi
}
trap cleanup EXIT
# Never extract a path supplied by the archive directly onto the filesystem.
tar xOzf - -- "$season" > "$scratch"
inspect --verify-ledger "$scratch"
if [[ "$1" = verify ]]; then exit 0; fi
empty_target() {
  if [[ -L "$target" || -e "$target" && ( ! -f "$target" || -s "$target" ) ]]; then
    echo "Refusing to replace an existing ledger. Use a fresh, stopped instance." >&2
    exit 1
  fi
}
empty_target
stage=$(mktemp "$dir/.restore.XXXXXXXX")
cat "$scratch" > "$stage"
cmp -- "$scratch" "$stage"
empty_target
mv -T -- "$stage" "$target"
stage=
echo "Restored $season. Check standings before opening the server."
