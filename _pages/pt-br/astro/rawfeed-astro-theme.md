---
layout: page
category: product
title: rawfeed-astro
description: Um site RAWFeed minimalista criado com Astro
src_url: https://github.com/rawfeed/rawfeed-astro
btn:
  docs:
    title: Documentação
    url: "/rawfeed-astro/docs/"
permalink: "/pt-br/rawfeed-astro/"
lang: pt-BR
---

<a href="https://astro.build"><img src="https://img.shields.io/badge/Astro-7.5%2B-BC52EE" alt="Astro 7.5+"></a>
<a href="https://nodejs.org/"><img src="https://img.shields.io/badge/Node.js-22.23.4%2B-339933" alt="Node.js 22.23.4 or newer"></a>
<a href="https://github.com/rawfeed/rawfeed-astro/blob/main/LICENSE"><img src="https://img.shields.io/badge/License-CC%20BY%204.0-blue" alt="CC BY 4.0"></a>

Um site estático personalizável para blogs, páginas pessoais e portfólios, com o design inspirado em terminal do RAWFeed.

## Início rápido

Com curl, tar, jq, npm e Node.js 22.23.4 ou mais recente instalados, execute:

```bash
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)"
```

<small>Você pode ver o script do instalador [HERE](https://raw.githubusercontent.com/rawfeed/rawfeed.github.io/refs/heads/main/install/rawfeed-astro.sh)</small>

Abra [http://localhost:4321](http://localhost:4321). Passe um destino após `--` para instalar em outro local.


# Documentação

{% if site.data.remote_docs.rawfeed-astro %}
Explore os [guias do usuário e a referência de comandos]({{ '/rawfeed-astro/docs/' | relative_url }}).
{% else %}
Explore a [documentação no repositório](https://github.com/rawfeed/rawfeed-astro/tree/main/docs).
{% endif %}
Os guias abordam instalação, conteúdo, configuração, implantação e desenvolvimento.

# Recursos

- Página inicial em estilo terminal com navegação e seleção de tema e idioma;
- Blog com busca, tags, categorias, arquivos e opções de feed Atom e JSON;
- Galeria de pixels e páginas para currículo, contato, doações e licença;
- Temas claro e escuro e conteúdo localizado;
- Recursos auxiliares de conteúdo para alertas, abas, detalhes expansíveis, gráficos, imagens e vídeos;
- Imagens otimizadas e saída estática minificada;
- RAWFeed CLI para gerenciar seu site e conteúdo.

# Tecnologias

Criado com [Astro](https://astro.build/), [Node.js](https://nodejs.org/) e as ferramentas de código aberto usadas pelo projeto. Veja o [repositório do código-fonte](https://github.com/rawfeed/rawfeed-astro) para mais detalhes.

## Doação

Apoie o projeto pela página de doações:

<div class="donate">
  <a class="not_arrow_blank" href="https://williamcanin.github.io/donate/" target="_blank">
    <img width="160" height="100" src="https://raw.githubusercontent.com/williamcanin/donations/main/svg/donate/donate-hand.svg" alt="Donations"/>
  </a>
</div>

# Histórico de alterações

Consulte o [histórico de versões](https://github.com/rawfeed/rawfeed-astro/commits/main/).

# Licença

O projeto está disponível sob a [licença Creative Commons Atribuição 4.0 Internacional](https://github.com/rawfeed/rawfeed-astro/blob/main/LICENSE).
