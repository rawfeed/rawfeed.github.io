# Instalação

## Requisitos

- Node.js 22.23.4 ou superior
- `curl` para executar o instalador
- npm

## Criar um site

Execute o instalador no diretório em que deseja criar o site:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-11ty.sh)"
```

Por padrão, ele cria a pasta `rawfeed-11ty` e instala as dependências de produção. Quando terminar, entre na pasta do projeto e inicie o servidor:

```sh
cd rawfeed-11ty
npm run serve
```

O site de desenvolvimento é servido em `http://localhost:4321`. Use `npm run build` para criar o site de produção em `_site/`.

O instalador baixa um arquivo tarball de uma tag do GitHub com `curl` e o extrai com `tar`. Por padrão, usa `jq` para selecionar a tag estável `x.y.z` numericamente mais alta. Para fixar uma versão e dispensar essa detecção, passe `-v 1.0.1` ou `-v v1.0.1`. O instalador usa a tag canônica `v1.0.1`. Por exemplo:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-11ty.sh)" -- -v 1.0.1
```

Para desenvolver o próprio tema, clone o repositório e consulte o [guia do desenvolvedor](../developer-guide/01-development.md).

## Visualizar uma compilação

```sh
npm run build
npm run preview
```

`preview` serve a saída existente em `_site/`. Execute uma compilação antes se ainda não houver saída ou depois de alterar conteúdo ou configurações.
