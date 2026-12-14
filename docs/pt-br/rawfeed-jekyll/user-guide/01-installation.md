# Instalação

Crie um site RAWFeed Jekyll e execute-o localmente com Ruby e Node.js ou em um contêiner Docker.

## Requisitos

| Ferramenta | Versão | Comando de verificação |
| --- | --- | --- |
| `curl` e `tar` | versão atual | `curl --version` e `tar --version` |
| `jq` | versão atual (dispensável com `-v`) | `jq --version` |
| curl | versão atual | `curl --version` |
| Ruby | 3.0.0 ou superior | `ruby -v` |
| RubyGems | 3.0 ou superior | `gem -v` |
| Bundler | 2.0 ou superior | `bundler -v` |
| Node.js e npm | versão LTS | `node -v` e `npm -v` |
| ImageMagick | versão atual | `identify -version` |
| Docker | versão atual com Compose | `docker --version` |

No modo Docker, você precisa de Docker com Compose, `curl` e `tar` no computador. `jq` é necessário para detectar a tag mais recente, a menos que você fixe uma versão com `-v`. O contêiner inclui Ruby, Bundler, Node.js e ImageMagick. Na instalação local, ImageMagick é necessário para otimizar imagens de produção com `rawfeed minify`.

## Instalar um site

No diretório em que deseja criar o site, execute o instalador:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-jekyll.sh)" -- --local
```

Escolha o modo local ou Docker e informe um destino. O padrão é `my-site`. O instalador verifica os requisitos, cria o site sem o histórico Git do projeto inicial e prepara as dependências. O destino não pode existir.

O instalador baixa um arquivo tarball de uma tag do repositório `rawfeed-jekyll-starter` com `curl` e o extrai com `tar`. Esse repositório atualmente não tem tags de versão, então a instalação só funcionará depois que uma tag for criada. Quando houver tags, o instalador usará `jq` para selecionar a tag estável `x.y.z` numericamente mais alta. Para fixar uma versão e dispensar essa detecção, passe `-v 1.0.1` ou `-v v1.0.1`. O instalador usa a tag canônica `v1.0.1`. Por exemplo:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-jekyll.sh)" -- --local -v 1.0.1
```

Quando o instalador terminar, entre na pasta do projeto e execute o comando correspondente ao modo escolhido:

```sh
cd my-site
npm run serve
```

No modo Docker, execute `docker compose up` em vez de `npm run serve`. O site fica disponível em `http://localhost:4000`.

### Comandos úteis do Docker

```sh
docker compose run --rm jekyll npm run create:draft
docker compose run --rm jekyll npm run build
docker compose build
docker compose down
```

Use `docker compose down -v` se também quiser remover os volumes do projeto.

## Instalar pela gem

```sh
gem install rawfeed
rawfeed new my-site
cd my-site
bundle install
bundle exec rawfeed serve
```

`rawfeed new <path>` copia a configuração, o conteúdo de exemplo e os assets padrão para o destino. Use `.` para criar o site no diretório atual. O comando aceita `--force` para destinos não vazios.

## Primeira execução

No projeto inicial, execute `npm run serve`. Em um site criado pela gem, execute `bundle exec rawfeed serve`. Abra `http://localhost:4000` para ver a página inicial e o conteúdo de exemplo. O projeto inicial também mostra rascunhos e usa LiveReload. Para interromper o servidor, pressione `Ctrl+C`.

## Próximos passos

- [Linha de comando](02-cli.md)
- [Configuração](03-configuration.md)
- [Como escrever conteúdo](04-writing-content.md)
