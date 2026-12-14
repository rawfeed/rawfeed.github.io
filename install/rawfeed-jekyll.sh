#!/bin/sh
# Author: William C. Canin

set -eu

repo=https://github.com/rawfeed/rawfeed-jekyll-starter.git
fail() { printf 'RAWFeed Jekyll: %s\n' "$*" >&2; exit 1; }
usage() { printf 'Usage: %s [--local | --docker] [destination]\n' "$0"; }

case ${1-} in
  -h|--help) usage; exit 0 ;;
  --local|--docker)
    mode=${1#--}
    shift
    [ "$#" -le 1 ] || fail 'Specify one destination.'
    destination=${1-my-site}
    ;;
  '')
    [ "$#" -eq 0 ] || fail 'Specify --local or --docker.'
    printf 'Install RAWFeed Jekyll locally [1] or with Docker [2]? '
    read -r choice || fail 'Pass --local or --docker to run without prompts.'
    case $choice in 1|local) mode=local ;; 2|docker) mode=docker ;; *) fail 'Choose 1 or 2.' ;; esac
    printf 'Destination [my-site]: '
    read -r destination || fail 'No destination provided.'
    destination=${destination:-my-site}
    ;;
  *) usage >&2; exit 1 ;;
esac

[ -n "$destination" ] || fail 'The destination cannot be empty.'
case $destination in /*) ;; *) destination=$PWD/$destination ;; esac
while [ "${destination%/}" != "$destination" ] && [ "$destination" != / ]; do
  destination=${destination%/}
done
[ ! -e "$destination" ] && [ ! -L "$destination" ] ||
  fail "Destination already exists: $destination"

command -v git >/dev/null || fail 'Install Git first.'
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

printf 'Cloning RAWFeed Jekyll Starter into %s\n' "$destination"
git clone --depth 1 -- "$repo" "$destination" || fail 'Git clone failed.'
cd "$destination"
rm -rf .git || fail 'Could not remove the starter repository history.'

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

printf '\nRAWFeed Jekyll is ready.\n\nNext steps:\n  cd \"%s\"\n  %s\n\nOpen http://localhost:4000.\n' "$destination" "$serve"
