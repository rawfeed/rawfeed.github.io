# Instalação

## Requisitos

- Node.js 22.23.4 ou superior
- npm
- `curl` para executar o instalador
- `zip` para cópias de segurança
- Claude Code, Codex ou OpenCode instalado localmente para traduzir conteúdo com IA

## Instalar um site

No diretório em que deseja criar o site, execute:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)"
cd rawfeed-astro
npm run serve
```

O instalador pergunta o destino (padrão: `rawfeed-astro`), clona o projeto, remove o histórico Git e os arquivos de desenvolvimento e instala as dependências. São necessários Git, Node.js 22.23.4 ou superior e npm. O servidor fica em `http://localhost:4321`.

Informe o destino após `--` para pular a pergunta:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)" -- my-site
cd my-site
npm run serve
```

O destino não pode existir. Para desenvolver o próprio RAWFeed Astro, clone o [repositório de desenvolvimento](https://github.com/rawfeed/rawfeed-astro) e siga o [guia de desenvolvimento](../developer-guide/01-development.md).

## Compilação

```sh
npm run build
npm run preview
```

O site estático é gerado em `dist/`. Publique essa pasta em um serviço de hospedagem estática. O projeto usa Astro e Node.js, sem uma etapa de build em Ruby.
