#!/bin/sh
# Author: William C. Canin

set -eu

repo=https://github.com/rawfeed/rawfeed-hugo.git
minimum_node=22.23.4
minimum_hugo=0.172.0
minimum_sass=1.109.0
fail() { printf 'RAWFeed Hugo: %s\n' "$*" >&2; exit 1; }
usage() { printf 'Usage: %s [destination]\n' "$0"; }

case ${1-} in
  -h|--help) usage; exit 0 ;;
  --) shift ;;
  -*) usage >&2; exit 1 ;;
esac
[ "$#" -le 1 ] || fail 'Specify one destination.'
if [ "$#" -eq 0 ]; then
  printf 'Destination [rawfeed-hugo]: '
  read -r destination || fail 'No destination provided.'
  destination=${destination:-rawfeed-hugo}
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

for command in git node npm hugo sass; do
  command -v "$command" >/dev/null || fail "Install $command first."
done
node -e '
  const required = process.argv[1].split(".").map(Number);
  const current = process.versions.node.split(".").map(Number);
  if (process.version.includes("-")) process.exit(1);
  for (let i = 0; i < required.length; i++) {
    if (current[i] !== required[i]) process.exit(current[i] > required[i] ? 0 : 1);
  }
' "$minimum_node" || fail "Node.js $minimum_node or newer is required (found $(node --version))."
hugo_version=$(hugo version)
HUGO_VERSION="$hugo_version" node -e '
  const text = process.env.HUGO_VERSION;
  const found = text.match(/v?(\d+\.\d+\.\d+)/);
  const cmp = (a, b) => { for (let i = 0; i < 3; i++) if (+a[i] !== +b[i]) return +a[i] > +b[i] ? 1 : -1; return 0; };
  if (!found || !/extended/i.test(text) || cmp(found[1].split("."), process.argv[1].split(".")) < 0) process.exit(1);
' "$minimum_hugo" || fail "Hugo Extended $minimum_hugo or newer is required (found $hugo_version)."
sass_version=$(sass --version)
SASS_VERSION="$sass_version" node -e '
  const found = process.env.SASS_VERSION.match(/(\d+\.\d+\.\d+)/);
  const cmp = (a, b) => { for (let i = 0; i < 3; i++) if (+a[i] !== +b[i]) return +a[i] > +b[i] ? 1 : -1; return 0; };
  if (!found || cmp(found[1].split("."), process.argv[1].split(".")) < 0) process.exit(1);
' "$minimum_sass" || fail "Dart Sass $minimum_sass or newer is required (found $sass_version)."

printf 'Downloading RAWFeed Hugo into %s\n' "$destination"
git clone --depth 1 -- "$repo" "$destination" || fail 'Git clone failed.'
cd "$destination"
rm -rf .git .github docs tests DEVELOPMENT.md || fail 'Could not remove development files.'
[ -f package-lock.json ] || fail 'package-lock.json is required.'
npm ci --omit=dev || fail 'npm ci failed.'
printf '\nRAWFeed Hugo is ready.\n\nNext steps:\n  cd \"%s\"\n  npm run serve\n\nOpen http://localhost:4321.\n' "$destination"
