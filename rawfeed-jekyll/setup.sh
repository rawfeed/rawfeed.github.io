#!/bin/sh
# Author: William C. Canin

set -eu

repo=rawfeed/rawfeed-jekyll-starter
fail() { printf 'RAWFeed Jekyll: %s\n' "$*" >&2; exit 1; }
usage() { printf 'Usage: %s [--local | --docker] [-v version] [destination]\n' "$0"; }

mode=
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
    --local|--docker)
      [ -z "$mode" ] || fail 'Specify one installation mode.'
      mode=${1#--}
      shift
      ;;
    --) shift; break ;;
    -*) usage >&2; exit 1 ;;
    *) break ;;
  esac
done
[ "$#" -le 1 ] || fail 'Specify one destination.'
if [ -z "$mode" ]; then
  printf 'Install RAWFeed Jekyll locally [1] or with Docker [2]? '
  read -r choice || fail 'Pass --local or --docker to select the installation mode.'
  case $choice in 1|local) mode=local ;; 2|docker) mode=docker ;; *) fail 'Choose 1 or 2.' ;; esac
  if [ "$#" -eq 0 ]; then
    printf 'Destination [my-site]: '
    read -r destination || fail 'No destination provided.'
    destination=${destination:-my-site}
  else
    destination=$1
  fi
else
  destination=${1-my-site}
fi

[ -n "$destination" ] || fail 'The destination cannot be empty.'
case $destination in /*) ;; *) destination=$PWD/$destination ;; esac
while [ "${destination%/}" != "$destination" ] && [ "$destination" != / ]; do
  destination=${destination%/}
done
[ ! -e "$destination" ] && [ ! -L "$destination" ] ||
  fail "Destination already exists: $destination"

for command in curl tar; do
  command -v "$command" >/dev/null || fail "Install $command first."
done
if [ "$mode" = docker ]; then
  command -v docker >/dev/null || fail 'Install Docker first.'
  docker compose version >/dev/null || fail 'Docker Compose is required.'
else
  command -v ruby >/dev/null || fail 'Install Ruby 3.0 or newer.'
  ruby -e 'exit(Gem::Version.new(RUBY_VERSION) >= Gem::Version.new("3.0"))' ||
    fail "Ruby 3.0 or newer is required (found $(ruby --version))."
  for command in bundle node npm; do
    command -v "$command" >/dev/null || fail "Install $command first."
  done
fi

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

printf 'Downloading RAWFeed Jekyll Starter %s into %s\n' "$tag" "$destination"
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

if [ "$mode" = docker ]; then
  docker compose build || fail 'Docker Compose build failed.'
  serve='docker compose up'
else
  if [ -f package-lock.json ]; then
    npm ci || fail 'Dependency installation failed.'
  else
    npm install || fail 'Dependency installation failed.'
  fi
  serve='npm run serve'
fi

incomplete_destination=
printf '\nRAWFeed Jekyll is ready.\n\nNext steps:\n  cd \"%s\"\n  %s\n\nOpen http://localhost:4000.\n' "$destination" "$serve"
