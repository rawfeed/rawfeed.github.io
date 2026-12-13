---
layout: post
title: "Conheça o RAWFeed Jekyll"
description: "Tema Jekyll com estética de terminal, publicação Markdown e ferramentas práticas."
date: 2025-10-19
tags: [jekyll, releases]
lang: pt-BR
permalink: /pt-br/blog/jekyll-theme/
---
O RAWFeed Jekyll reúne identidade visual inspirada em terminais e um fluxo de publicação prático para blogs, portfólios e sites pessoais.

## Conteúdo em Markdown

O tema oferece página inicial, weblog, tags, arquivo, feed e coleção Pixels para publicações curtas com imagens. Liquid, Sass e YAML cuidam da apresentação e configuração. O projeto inicial inclui exemplos de currículo, contato, doações e licenças.

O pacote Ruby `rawfeed` inclui uma CLI para criar e manter o site. O projeto inicial oferece execução local ou com Docker Compose.

## Comece

```sh
 gem install rawfeed
 rawfeed new meu-site
 cd meu-site
 npm run serve
```

Acesse a [documentação de instalação]({% assign doc_url = '/rawfeed-jekyll/docs/user-guide/installation/' %}{{ site.data.translations[doc_url] | default: doc_url | relative_url }}) para requisitos, opções e implantação. O tema também oferece busca, paginação, sumário flutuante, gráficos e suporte a comentários.
