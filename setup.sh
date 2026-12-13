#!/usr/bin/env bash
set -Eeuo pipefail

readonly minimum_node=22.23.4
readonly official_url=https://github.com/rawfeed/rawfeed-astro.git

cyan='' green='' yellow='' red='' bold='' reset=''
if [[ -t 1 && ! -v NO_COLOR && "${TERM-}" != dumb ]]; then
  cyan=$'\e[36m' green=$'\e[32m' yellow=$'\e[33m' red=$'\e[31m' bold=$'\e[1m' reset=$'\e[0m'
fi

section() { printf '%s%s==> %s%s\n' "$bold" "$cyan" "$*" "$reset"; }
fail() {
  printf '%sErro: %s%s\n' "$red" "$*" "$reset" >&2
  exit 1
}
usage() { printf 'Uso: %s [--github] [--] [diretório]\n' "$0"; }

phase='verificar argumentos'
reserved=
trap 'fail "Não foi possível $phase (código $?)."' ERR
trap 'if [[ -n "$reserved" ]]; then rmdir -- "$reserved" 2>/dev/null || :; fi' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

use_github=false
case "${1-}" in
  --help|-h) usage; exit 0 ;;
  --github) use_github=true; shift ;;
esac
case "${1-}" in
  --) shift ;;
  -*) usage >&2; fail "Opção desconhecida: $1" ;;
esac
(( $# <= 1 )) || { usage >&2; fail 'Informe apenas um diretório de instalação.'; }
requested="${1-./rawfeed-astro}"
[[ -n "$requested" ]] || fail 'O diretório de instalação está vazio.'

section 'Instalando RAWFeed Astro...'
section 'Verificando dependências...'
phase='verificar as versões instaladas'
command -v git >/dev/null || fail 'Git é necessário. Instale-o e tente novamente.'
command -v node >/dev/null || fail "Node.js $minimum_node ou superior é necessário. Instale-o e tente novamente."
command -v npm >/dev/null || fail 'npm é necessário. Instale-o e tente novamente.'
git_version=$(git --version)
node_version=$(node --version)
npm_version=$(npm --version)
printf '  %s\n  Node.js %s\n  npm %s\n' "$git_version" "$node_version" "$npm_version"
if ! node -e '
  const required = process.argv[1].split(".").map(Number);
  const match = /^v(\d+)\.(\d+)\.(\d+)(-[^+]+)?(?:\+.*)?$/.exec(process.argv[2]);
  if (!match) process.exit(1);
  for (const [index, minimum] of required.entries()) {
    const current = Number(match[index + 1]);
    if (current !== minimum) process.exit(current > minimum ? 0 : 1);
  }
  process.exit(match[4] ? 1 : 0);
' "$minimum_node" "$node_version"; then
  fail "Node.js $minimum_node ou superior é necessário. Versão encontrada: $node_version."
fi

phase='resolver os diretórios'
script_dir=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
local_source="$(dirname -- "$script_dir")/rawfeed-astro"
destination=$(realpath -m -- "$requested")

origin_matches() {
  case "${1%.git}" in
    https://github.com/rawfeed/rawfeed-astro|git@github.com:rawfeed/rawfeed-astro|git@github:rawfeed/rawfeed-astro|ssh://git@github.com/rawfeed/rawfeed-astro)
      return 0 ;;
    /*) [[ $(realpath -m -- "$1") == "$local_source" ]] ;;
    *) return 1 ;;
  esac
}

astro_checkout() {
  local directory=$1 root origin
  root=$(git -C "$directory" rev-parse --show-toplevel 2>/dev/null) || return 1
  [[ "$root" == "$directory" && -f "$directory/package.json" ]] || return 1
  origin=$(git -C "$directory" config --get remote.origin.url) || return 1
  origin_matches "$origin" &&
    node -e 'const p = require(process.argv[1]); process.exit(p.name === "rawfeed-astro" ? 0 : 1)' "$directory/package.json"
}

[[ ! -L "${requested%/}" ]] || fail "O destino é um link simbólico: $requested"
if [[ -e "$destination" ]]; then
  astro_checkout "$destination" || fail "O destino já existe e não é um checkout RAWFeed Astro reconhecido: $destination"
  printf '%s==> O projeto já está presente. Reutilizando o checkout local.%s\n' "$yellow" "$reset"
else
  source=$official_url
  if ! "$use_github" && [[ -e "$local_source" || -L "$local_source" ]]; then
    local_source=$(realpath -e -- "$local_source")
    astro_checkout "$local_source" || fail "O checkout de origem é inválido: $local_source"
    source=$local_source
  fi
  phase='preparar o destino'
  mkdir -p -- "$(dirname -- "$destination")"
  mkdir -- "$destination"
  reserved=$destination
  section 'Clonando repositório...'
  printf '  Origem: %s\n' "$source"
  phase='clonar o repositório'
  git clone --no-local -- "$source" "$destination"
  reserved=
  astro_checkout "$destination" || fail "O clone não contém um checkout RAWFeed Astro válido: $destination"
fi

cd -- "$destination"
[[ -f package-lock.json ]] || fail 'package-lock.json é necessário para instalar com npm ci.'
section 'Instalando dependências npm...'
phase='instalar as dependências com npm ci'
npm ci

printf '%s%s==> Instalação concluída com sucesso!%s\n' "$bold" "$green" "$reset"
printf '  Diretório: %s\n  Node.js: %s\n  npm: %s\n  Status: pronto\n' "$destination" "$node_version" "$npm_version"
printf '\n  cd %q\n  npm run serve\n\nServidor de desenvolvimento: http://localhost:4321\n' "$destination"
