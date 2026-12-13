#!/bin/sh
set -eu

repo=https://github.com/rawfeed/rawfeed-astro.git
minimum=22.23.4
fail() { printf 'RAWFeed Astro: %s\n' "$*" >&2; exit 1; }
usage() { printf 'Usage: %s [destination]\n' "$0"; }

case ${1-} in
  -h|--help) usage; exit 0 ;;
  --) shift ;;
  -*) usage >&2; exit 1 ;;
esac
[ "$#" -le 1 ] || fail 'Specify one destination.'
destination=${1-rawfeed-astro}
[ -n "$destination" ] || fail 'The destination cannot be empty.'
case $destination in /*) ;; *) destination=$PWD/$destination ;; esac
while [ "${destination%/}" != "$destination" ] && [ "$destination" != / ]; do
  destination=${destination%/}
done
[ ! -L "$destination" ] || fail "Destination is a symbolic link: $destination"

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

if [ -e "$destination" ]; then
  [ -d "$destination" ] || fail "Destination already exists: $destination"
  destination=$(cd -P "$destination" && pwd -P)
  root=$(git -C "$destination" rev-parse --show-toplevel 2>/dev/null) ||
    fail "Destination is not a RAWFeed Astro checkout: $destination"
  [ "$root" = "$destination" ] || fail "Destination is inside another repository: $destination"
  origin=$(git -C "$destination" config --get remote.origin.url) ||
    fail 'The checkout has no origin.'
  case ${origin%.git} in
    https://github.com/rawfeed/rawfeed-astro|git@github.com:rawfeed/rawfeed-astro|ssh://git@github.com/rawfeed/rawfeed-astro) ;;
    *) fail "Unexpected Git origin: $origin" ;;
  esac
  printf 'Using existing checkout: %s\n' "$destination"
else
  printf 'Cloning RAWFeed Astro into %s\n' "$destination"
  git clone --depth 1 -- "$repo" "$destination" || fail 'Git clone failed.'
fi

cd "$destination"
node -e 'if (require("./package.json").name !== "rawfeed-astro") process.exit(1)' ||
  fail 'Invalid RAWFeed Astro package.json.'
[ -f package-lock.json ] || fail 'package-lock.json is required.'
npm ci || fail 'npm ci failed.'
printf '\nRAWFeed Astro is ready in %s\nRun npm run serve there, then open http://localhost:4321.\n' "$destination"
