# Instalação

Instale curl, Node.js 22.23.4 ou superior, npm, Hugo Extended 0.172.0 ou superior, Dart Sass 1.109.0 ou superior e tar. Execute o instalador no diretório em que deseja criar o site:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-hugo.sh)"
```

O instalador cria a pasta `rawfeed-hugo` por padrão. Quando terminar, entre na pasta do projeto e inicie o servidor:

```sh
cd rawfeed-hugo
npm run serve
```

O instalador extrai os arquivos e instala as dependências. O servidor abre em `http://localhost:4321`. O diretório de destino não pode existir.

O instalador baixa um arquivo tarball de uma tag do GitHub com `curl` e o extrai com `tar`. Por padrão, usa `jq` para selecionar a tag estável `x.y.z` numericamente mais alta. Para fixar uma versão e dispensar essa detecção, passe `-v 1.0.1` ou `-v v1.0.1`. O instalador usa a tag canônica `v1.0.1`. Por exemplo:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-hugo.sh)" -- -v 1.0.1
```

Execute `npm run build` para gerar o site em `public/` e `npm run preview` para visualizá-lo.
