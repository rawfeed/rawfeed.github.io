#!/bin/sh
# Author: William C. Canin

set -eu

repo=rawfeed/rawfeed-hugo
minimum_node=22.23.4
minimum_hugo=0.172.0
minimum_sass=1.109.0
fail() { printf 'RAWFeed Hugo: %s\n' "$*" >&2; exit 1; }
usage() { printf 'Usage: %s [-v version] [destination]\n' "$0"; }

version=
while [ "$#" -gt 0 ]; do
  case $1 in
    -h|--help) usage; exit 0 ;;
    -v)
      [ -z "$version" ] || fail 'Specify one version.'
      [ "$#" -ge 2 ] || fail 'Pass a version after -v (for example, 1.0.1).'
      version=${2#v}
      case $version in
        *[!0-9.]*) fail 'Use a version such as 1.0.1 or v1.0.1.' ;;
      esac
      printf '%s\n' "$version" | LC_ALL=C grep -Eq '^[0-9]+[.][0-9]+[.][0-9]+$' ||
        fail 'Use a version such as 1.0.1 or v1.0.1.'
      shift 2
      ;;
    --) shift; break ;;
    -*) usage >&2; exit 1 ;;
    *) break ;;
  esac
done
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

for command in curl tar node npm hugo sass; do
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

if [ -n "$version" ]; then
  tag=v$version
else
  command -v jq >/dev/null || fail 'Install jq to detect the latest version, or pass -v.'
  page=1
  tags=
  while :; do
    response=$(curl -fsSL "https://api.github.com/repos/$repo/tags?per_page=100&page=$page") ||
      fail 'Could not list GitHub tags.'
    count=$(printf '%s\n' "$response" | jq -e 'if type == "array" then length else error("Expected a tag list") end') ||
      fail 'Could not read GitHub tags.'
    tags="$tags
$response"
    [ "$count" -eq 100 ] || break
    page=$((page + 1))
  done
  tag=$(printf '%s\n' "$tags" | jq -rs '
    map(.[]) | map(.name | select(test("^v?[0-9]+[.][0-9]+[.][0-9]+$")))
    | max_by(ltrimstr("v") | split(".") | map(tonumber)) // empty
  ') || fail 'Could not select the latest version.'
  [ -n "$tag" ] || fail "No version tags found for $repo."
fi

printf 'Downloading RAWFeed Hugo %s into %s\n' "$tag" "$destination"
archive=$(mktemp "${TMPDIR:-/tmp}/rawfeed.XXXXXXXX") || fail 'Could not create a temporary file.'
case $archive in /*) ;; *) archive=$PWD/$archive ;; esac
incomplete_destination=
cleanup() {
  rm -f "$archive"
  if [ -n "$incomplete_destination" ]; then
    rm -rf "$incomplete_destination"
  fi
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
curl -fsSL -o "$archive" "https://github.com/$repo/archive/refs/tags/$tag.tar.gz" ||
  fail "Could not download GitHub tag $tag."
mkdir -p "${destination%/*}/" || fail 'Could not create the destination parent directory.'
mkdir "$destination" || fail "Could not create destination: $destination"
incomplete_destination=$destination
tar -xzf "$archive" --strip-components=1 -C "$destination" || fail 'Could not extract the GitHub archive.'
cd "$destination"
rm -rf .github docs tests DEVELOPMENT.md || fail 'Could not remove development files.'
[ -f package-lock.json ] || fail 'package-lock.json is required.'
npm ci --omit=dev || fail 'npm ci failed.'
incomplete_destination=
printf '\nRAWFeed Hugo is ready.\n\nNext steps:\n  cd \"%s\"\n  npm run serve\n\nOpen http://localhost:4321.\n' "$destination"
