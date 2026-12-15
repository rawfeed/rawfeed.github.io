#!/bin/sh
# Author: William C. Canin

set -eu

repo=rawfeed/rawfeed-jekyll
# The starter has no release tags. Select the theme gem separately.
starter=3f8fba8bad01505920feaae1552d820d88e8ba78
fail() { printf 'RAWFeed Jekyll: %s\n' "$*" >&2; exit 1; }
usage() { printf 'Usage: %s [--local | --docker] [-v version | --repair-updater] [destination]\n' "$0"; }

repair=false
mode=
version=
while [ "$#" -gt 0 ]; do
  case $1 in
    -h|--help) usage; exit 0 ;;
    --repair-updater) repair=true; shift ;;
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
if [ "$repair" = true ]; then
  [ -z "$version" ] || fail 'Use --repair-updater without -v.'
  destination=${1-.}
elif [ -z "$mode" ]; then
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
if [ "$repair" = true ]; then
  [ ! -L "$destination" ] || fail 'Expected a site directory.'
  cd "$destination" || fail 'Cannot open site.'
  if [ "$mode" = docker ]; then
    set -- docker compose run --rm -T jekyll ruby
  else
    set -- ruby
  fi
  "$@" - <<'RUBY'
require "json"
require "digest"
require "tempfile"

def replace_file(file, original, replacement)
  Tempfile.create(".rawfeed-repair-", File.dirname(file)) do |temp|
    temp.write(replacement)
    temp.chmod(File.stat(file).mode & 0777)
    temp.close
    abort "File changed during repair" unless File.binread(file) == original
    File.rename(temp.path, file)
  end
end

abort "Expected a Jekyll site" unless File.file?("_config.yml") && File.file?("Gemfile")
abort "Expected a regular package.json" unless File.lstat("package.json").file?
source = File.binread("package.json")
package = JSON.parse(source)
abort "Expected RAWFeed Jekyll" unless package["name"] == "rawfeed-jekyll"
if File.file?("rawfeed.gemspec")
  file = "lib/rawfeed/command/update.rb"
  %w[lib lib/rawfeed lib/rawfeed/command].each do |dir|
    abort "Expected a directory" unless File.lstat(dir).directory?
  end
  abort "Expected a regular updater" unless File.lstat(file).file?
  original = File.binread(file)
  corrected = "79e45aeb5e485ba051ae35e24fe4f4ca1c7697e78011e999dbbfbbf9713b9700"
  exit if Digest::SHA256.hexdigest(original) == corrected
  abort "Unsupported or customized updater" unless Digest::SHA256.hexdigest(original) ==
    "2835170c4693cc12b664f21a49a5422bf1266285e16f799e3a45d64c417ec347"
  patched = original.sub(" Rakefile assets/style.scss", " assets/style.scss").sub("vendors docs spec]", "vendors]")
  abort "Updater verification failed" unless Digest::SHA256.hexdigest(patched) == corrected
  replace_file(file, original, patched)
else
  scripts = package.fetch("scripts")
  if scripts.key?("update")
    puts "An update script already exists."
    exit
  end
  lock = File.read("Gemfile.lock")
  version = lock[/^    rawfeed \((\d+\.\d+\.\d+)\)$/, 1]
  abort "Requires the rawfeed gem 2.0.1 or newer" unless version && Gem::Version.new(version) >= Gem::Version.new("2.0.1")
  scripts["update"] = "bundle exec rawfeed update"
  replace_file("package.json", source, JSON.pretty_generate(package) + "\n")
end
puts "RAWFeed Jekyll updater repaired."
RUBY
  exit 0
fi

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

version=${tag#v}
# The gem exposes the update command starting with 2.0.1.
case $version in
  0.*|1.*|2.0.0) fail 'Choose RAWFeed Jekyll 2.0.1 or newer.' ;;
esac
printf 'Downloading RAWFeed Jekyll %s into %s\n' "$tag" "$destination"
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
curl -fsSL -o "$archive" "https://github.com/rawfeed/rawfeed-jekyll-starter/archive/$starter.tar.gz" ||
  fail 'Could not download the Jekyll starter.'
mkdir -p "${destination%/*}/" || fail 'Could not create the destination parent directory.'
mkdir "$destination" || fail "Could not create destination: $destination"
incomplete_destination=$destination
tar -xzf "$archive" --strip-components=1 -C "$destination" || fail 'Could not extract the GitHub archive.'
cd "$destination"

# Pin the gem before Bundler runs locally or during the Docker build.
sed 's/gem "rawfeed", "~> 2.0"/gem "rawfeed", "'"$version"'"/' Gemfile > Gemfile.new
grep -Fq "gem \"rawfeed\", \"$version\"" Gemfile.new || fail 'Could not select the theme version.'
mv Gemfile.new Gemfile
sed '/"backup":/i\
    "update": "bundle exec rawfeed update",
' package.json > package.json.new
mv package.json.new package.json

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
