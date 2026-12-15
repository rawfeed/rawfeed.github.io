# Instalação

## Requisitos

- Node.js 22.23.4 ou superior
- npm
- `curl` para executar o instalador
- `zip` para cópias de segurança
- Claude Code, Codex ou OpenCode instalado localmente para traduzir conteúdo com IA

## Instalar um site

Execute o instalador no diretório em que deseja criar o site:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)"
```

Por padrão, o instalador cria a pasta `rawfeed-astro` e instala as dependências. Ao terminar, entre na pasta do projeto e inicie o servidor de desenvolvimento:

```sh
cd rawfeed-astro
npm run serve
```

O servidor fica disponível em `http://localhost:4321`. O destino não pode existir. Para desenvolver o próprio RAWFeed Astro, clone o [repositório de desenvolvimento](https://github.com/rawfeed/rawfeed-astro) e siga o [guia de desenvolvimento](../developer-guide/01-development.md).

O instalador baixa um arquivo tarball de uma tag do GitHub com `curl` e o extrai com `tar`. Por padrão, usa `jq` para selecionar a tag estável `x.y.z` numericamente mais alta. Para fixar uma versão e dispensar essa detecção, passe `-v 1.0.1` ou `-v v1.0.1`. O instalador usa a tag canônica `v1.0.1`. Por exemplo:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)" -- -v 1.0.1
```

O instalador repara automaticamente o atualizador original em novas instalações Astro 1.0.0 e 1.0.1. Para reparar um site existente, execute este comando na pasta do site:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)" -- --repair-updater
```

É seguro repetir o reparo. Ele só altera o atualizador quando a versão do site e o conteúdo correspondem à versão original. Um atualizador personalizado ou não compatível permanece inalterado e é informado. O caminho do site é opcional; se omitido, a pasta atual será usada.

## Compilação

```sh
npm run build
npm run preview
```

O site estático é gerado em `dist/`. Publique essa pasta em um serviço de hospedagem estática. O projeto usa Astro e Node.js, sem uma etapa de build em Ruby.
