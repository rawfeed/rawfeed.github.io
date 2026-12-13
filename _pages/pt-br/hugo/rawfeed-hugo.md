---
layout: page
title: rawfeed-hugo
lang: pt-BR
permalink: /pt-br/rawfeed-hugo/
---
# RAWFeed Hugo

Tema de código aberto e site estático construído com Hugo, com visual inspirado em terminais.

[Documentação]({% assign doc_url = '/rawfeed-hugo/docs/' %}{{ site.data.translations[doc_url] | default: doc_url | relative_url }}) · [Código no GitHub](https://github.com/rawfeed/rawfeed-hugo) · [Baixar instalador]({{ '/install/rawfeed-hugo.sh' | relative_url }})

## Início rápido

Instale Git, curl, Node.js 22.23.4 ou superior, npm, Hugo Extended 0.172.0 ou superior e Dart Sass 1.109.0 ou superior. Execute:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-hugo.sh)"
cd rawfeed-hugo
npm run serve
```

Acesse [http://localhost:4321](http://localhost:4321). Informe um destino após `--` para instalar em outra pasta.
