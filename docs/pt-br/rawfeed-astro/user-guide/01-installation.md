# Instalação

## Requisitos

- Node.js 22.23.4 ou superior
- npm
- `zip` para cópias de segurança
- Claude Code, Codex ou OpenCode instalado localmente para traduzir conteúdo com IA

## Iniciar um site

Clone o repositório, instale as dependências e inicie o Astro:

```sh
git clone https://github.com/rawfeed/rawfeed-astro.git
cd rawfeed-astro
npm ci
npm run serve
```

Use `npm run serve` para iniciar o servidor na porta 4321.

## Criar um site

Crie uma cópia independente com `npm run rawfeed -- new my-site`. Instale as dependências antes de usar o novo site:

```sh
npm run rawfeed -- new my-site
cd my-site
npm install
npm run serve
```

Passe `--force` para usar um destino que já contenha arquivos. Os arquivos que seriam sobrescritos são salvos em uma pasta de backup dentro do destino.

## Compilação

```sh
npm run build
npm run preview
```

O site estático é gerado em `dist/`. Publique essa pasta em um serviço de hospedagem estática. O projeto usa Astro e Node.js, sem uma etapa de build em Ruby.
