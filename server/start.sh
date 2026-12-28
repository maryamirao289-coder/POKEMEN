#!/bin/sh
# From the repository or the compact windbell-server folder.
set -eu
cd "$(dirname "$0")"
ARENA_DOMAIN=${1:-${ARENA_DOMAIN:-}}
export LC_ALL=C
usage() {
  echo 'Usage: sh server/start.sh play.example.org [up|check|status|logs|stop|backup|verify|restore]' >&2
  exit 2
}
case "$ARENA_DOMAIN" in
  ""|*[!A-Za-z0-9.-]*|.*|*..*|*.|-*|*-|*.-*|*-.*) usage ;;
  *.*) ;;
  *) usage ;;
esac
case "${ARENA_DOMAIN##*.}" in
  [a-zA-Z]*) ;;
  *) usage ;;
esac
[ "${#ARENA_DOMAIN}" -le 150 ] || usage
[ "$#" -le 2 ] || usage
old_ifs=$IFS
IFS=.
for label in $ARENA_DOMAIN; do
  [ "${#label}" -le 63 ] || usage
done
IFS=$old_ifs
export ARENA_DOMAIN
compose() { docker compose -f compose.yaml "$@"; }
compose config --quiet
case "${2:-up}" in
  check)
    docker buildx version
    echo 'Compose configuration is valid. No services started.'
    exit 0 ;;
  status) compose ps; exit 0 ;;
  logs) compose logs --tail 80; exit 0 ;;
  stop) compose stop; exit 0 ;;
  backup|verify|restore)
    # Backups and restores require an offline writer. Verification works on
    # an isolated copy and does not look at the live standings.
    if [ "$2" = backup ]; then
      if [ -t 1 ]; then echo 'Redirect backup output to a new .tar.gz file.' >&2; exit 2; fi
    elif [ -t 0 ]; then echo 'Redirect a private backup archive to standard input.' >&2; exit 2; fi
    if [ "$2" != verify ]; then
      running=$(compose ps --status running -q arena)
      if [ -n "$running" ]; then
        echo 'Stop the arena for a consistent backup or restore first.' >&2
        exit 1
      fi
    fi
    if [ "$2" = backup ]; then
      compose run --rm --no-deps -T --entrypoint bash arena server/season.sh backup </dev/null
    else
      compose run --rm --no-deps -T --entrypoint bash arena server/season.sh "$2"
    fi
    exit 0 ;;
  up) ;;
  *) usage ;;
esac
docker buildx version >/dev/null
compose up --build --detach --wait
printf 'Windbell endpoint: wss://%s/arena\n' "$ARENA_DOMAIN"
printf 'Check TLS from a client and read the arena startup log before inviting players.\n'
compose logs --tail 8 arena
