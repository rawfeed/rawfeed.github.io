# Instalação

## Requisitos

- Git
- Node.js 22.23.4 ou superior
- npm

## Criar um site

Clone o repositório e instale as dependências:

```sh
git clone https://github.com/rawfeed/rawfeed-11ty.git my-site
cd my-site
npm install
npm run serve
```

O site de desenvolvimento é servido em `http://localhost:4321`. Use `npm run build` para criar o site de produção em `_site/`.

Para desenvolver o próprio tema, clone o repositório e consulte o [guia do desenvolvedor](../developer-guide/01-development.md).

## Visualizar uma compilação

```sh
npm run build
npm run preview
```

`preview` serve a saída existente em `_site/`. Execute uma compilação antes se ainda não houver saída ou depois de alterar conteúdo ou configurações.
