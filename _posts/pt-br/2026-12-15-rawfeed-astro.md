---
layout: post
title: "Conheça o RAWFeed Astro"
description: "Tema Astro com layouts de terminal, publicação Markdown, idiomas e CLI."
date: 2026-12-15
tags: [astro, releases]
lang: pt-BR
permalink: /pt-br/blog/rawfeed-astro/
---
O RAWFeed Astro leva a identidade visual e o fluxo de publicação RAWFeed para o Astro, oferecendo uma base para blogs, sites pessoais e portfólios estáticos.

## Publicação baseada em arquivos

Escreva a página inicial em `index.md`, mantenha rascunhos em `_drafts/` e publique artigos em `_posts/`. Páginas e entradas visuais Pixels ficam em coleções próprias. Markdown e YAML guardam conteúdo e metadados; `_config/` organiza aparência, idiomas e integrações.

O weblog inclui tags e paginação. O build pode gerar feeds e sitemap, enquanto a CLI ajuda a preparar idiomas e executar tarefas de manutenção. A compilação de produção minifica os arquivos e cria alternativas WebP e AVIF para imagens compatíveis.

## Comece

Com Node.js 22.23.4 ou superior instalado, execute `sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)"`, entre na pasta do projeto e rode `npm run serve`. O servidor local fica disponível na porta 4321. Consulte a [documentação]({% assign doc_url = '/rawfeed-astro/docs/' %}{{ site.data.translations[doc_url] | default: doc_url | relative_url }}) ou o [repositório no GitHub](https://github.com/rawfeed/rawfeed-astro).
