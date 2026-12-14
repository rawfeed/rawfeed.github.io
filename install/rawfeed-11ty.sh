#!/bin/sh
# Author: William C. Canin

set -eu

repo=https://github.com/rawfeed/rawfeed-11ty.git
minimum=22.23.4
fail() { printf 'RAWFeed Eleventy: %s\n' "$*" >&2; exit 1; }
usage() { printf 'Usage: %s [destination]\n' "$0"; }

case ${1-} in
  -h|--help) usage; exit 0 ;;
  --) shift ;;
  -*) usage >&2; exit 1 ;;
esac
[ "$#" -le 1 ] || fail 'Specify one destination.'
if [ "$#" -eq 0 ]; then
  printf 'Destination [rawfeed-11ty]: '
  read -r destination || fail 'No destination provided.'
  destination=${destination:-rawfeed-11ty}
else
  destination=$1
fi
[ -n "$destination" ] || fail 'The destination cannot be empty.'
case $destination in /*) ;; *) destination=$PWD/$destination ;; esac
while [ "${destination%/}" != "$destination" ] && [ "$destination" != / ]; do
  destination=${destination%/}
done
[ ! -e "$destination" ] && [ ! -L "$destination" ] ||
  fail "Destination already exists: $destination"

command -v node >/dev/null || fail "Install Node.js $minimum or newer."
for command in git npm; do
  command -v "$command" >/dev/null || fail "Install $command first."
done
node -e '
  const required = process.argv[1].split(".").map(Number);
  const current = process.versions.node.split(".").map(Number);
  if (process.version.includes("-")) process.exit(1);
  for (let i = 0; i < required.length; i++) {
    if (current[i] !== required[i]) process.exit(current[i] > required[i] ? 0 : 1);
  }
' "$minimum" || fail "Node.js $minimum or newer is required (found $(node --version))."

printf 'Downloading RAWFeed Eleventy into %s\n' "$destination"
git clone --depth 1 -- "$repo" "$destination" || fail 'Git clone failed.'
cd "$destination"
rm -rf .git .github docs tests DEVELOPMENT.md || fail 'Could not remove development files.'
[ -f package-lock.json ] || fail 'package-lock.json is required.'
npm ci --omit=dev || fail 'npm ci failed.'
printf '\nRAWFeed Eleventy is ready.\n\nNext steps:\n  cd \"%s\"\n  npm run serve\n\nOpen http://localhost:4321.\n' "$destination"
