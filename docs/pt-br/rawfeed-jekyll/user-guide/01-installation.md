# Instalação

Crie um site RAWFeed Jekyll e execute-o localmente com Ruby e Node.js ou em um contêiner Docker.

## Requisitos

| Ferramenta | Versão | Comando de verificação |
| --- | --- | --- |
| Git | 2 ou superior | `git --version` |
| curl | versão atual | `curl --version` |
| Ruby | 3.0.0 ou superior | `ruby -v` |
| RubyGems | 3.0 ou superior | `gem -v` |
| Bundler | 2.0 ou superior | `bundler -v` |
| Node.js e npm | versão LTS | `node -v` e `npm -v` |
| ImageMagick | versão atual | `identify -version` |
| Docker | versão atual com Compose | `docker --version` |

No modo Docker, você só precisa de Git, Docker e Compose no computador. O contêiner inclui Ruby, Bundler, Node.js e ImageMagick. Na instalação local, ImageMagick é necessário para otimizar imagens de produção com `rawfeed minify`.

## Instalar um site

No diretório em que deseja criar o site, execute o instalador:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-jekyll.sh)"
```

Escolha o modo local ou Docker e informe um destino. O padrão é `my-site`. O instalador verifica os requisitos, cria o site sem o histórico Git do projeto inicial e prepara as dependências. O destino não pode existir.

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
