---
layout: post
title: "Conheça o RAWFeed Hugo"
description: "Site Hugo com visual de terminal, publicação Markdown e CLI."
date: 2026-12-13
tags: [hugo, releases]
lang: pt-BR
permalink: /pt-br/blog/rawfeed-hugo/
---

O RAWFeed Hugo leva a identidade visual RAWFeed ao Hugo para blogs, sites pessoais e portfólios. Ele inclui página inicial com visual de terminal, blog com busca, tags e feeds, além da galeria Pixels.

Escreva conteúdo em `content/` e configure o site em `config/_default/`. A CLI ajuda a criar conteúdo, traduzir e realizar tarefas de manutenção. O build gera arquivos estáticos em `public/` e otimiza imagens.

Instale Git, curl, Node.js 22.23.4 ou superior, npm, Hugo Extended 0.172.0 ou superior e Dart Sass 1.109.0 ou superior. Execute:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-hugo.sh)"
cd rawfeed-hugo
npm run serve
```

Acesse [localhost:4321](http://localhost:4321), consulte a [documentação]({% assign doc_url = '/rawfeed-hugo/docs/' %}{{ site.data.translations[doc_url] | default: doc_url | relative_url }}) ou o [código-fonte](https://github.com/rawfeed/rawfeed-hugo).
