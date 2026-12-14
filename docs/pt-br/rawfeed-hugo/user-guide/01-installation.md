# Instalação

Instale Git, curl, Node.js 22.23.4 ou superior, npm, Hugo Extended 0.172.0 ou superior e Dart Sass 1.109.0 ou superior. Execute o instalador no diretório em que deseja criar o site:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-hugo.sh)"
```

O instalador cria a pasta `rawfeed-hugo` por padrão. Quando terminar, entre na pasta do projeto e inicie o servidor:

```sh
cd rawfeed-hugo
npm run serve
```

O instalador remove o histórico Git e os arquivos de desenvolvimento e instala as dependências. O servidor abre em `http://localhost:4321`. O diretório de destino não pode existir.

Execute `npm run build` para gerar o site em `public/` e `npm run preview` para visualizá-lo.
