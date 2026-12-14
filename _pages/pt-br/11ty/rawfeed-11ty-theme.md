---
layout: page
category: product
title: rawfeed-11ty
description: Um site RAWFeed minimalista criado com Eleventy
src_url: https://github.com/rawfeed/rawfeed-11ty
btn:
  docs:
    title: Documentação
    url: "/rawfeed-11ty/docs/"
permalink: "/pt-br/rawfeed-11ty/"
lang: pt-BR
---

<a href="https://www.11ty.dev/"><img src="https://img.shields.io/badge/Eleventy-1.0.0-222222" alt="RAWFeed 11ty 1.0.0"></a>
<a href="https://nodejs.org/"><img src="https://img.shields.io/badge/Node.js-22.23.4%2B-339933" alt="Node.js 22.23.4 ou mais recente"></a>
<a href="https://github.com/rawfeed/rawfeed-11ty/blob/main/LICENSE-RAWFEED-ASTRO"><img src="https://img.shields.io/badge/License-CC%20BY%204.0-blue" alt="CC BY 4.0"></a>

Um site estático personalizável para blogs, páginas pessoais e portfólios, com o design do RAWFeed inspirado em terminais.

## Início rápido

Com curl, tar, jq, npm e Node.js 22.23.4 ou mais recentes instalados, execute:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-11ty.sh)"
```

<small>Você pode ver o script de instalação [HERE](https://raw.githubusercontent.com/rawfeed/rawfeed.github.io/refs/heads/main/install/rawfeed-11ty.sh)</small>

Abra [http://localhost:4321](http://localhost:4321). Passe um destino após `--` para instalar em outro local.

# Documentação

{% if site.data.remote_docs.rawfeed-11ty %}
Explore os [guias do usuário e a referência de comandos]({{ '/rawfeed-11ty/docs/' | relative_url }}).
{% else %}
Explore a [documentação no repositório](https://github.com/rawfeed/rawfeed-11ty/tree/main/docs).
{% endif %}
Os guias abordam instalação, conteúdo, configuração, implantação e desenvolvimento.

# Funcionalidades

- Página inicial em estilo de terminal, blog e páginas independentes;
- Conteúdo multilíngue, feeds e seção de fotos;
- CLI RAWFeed para manutenção do site e fluxos de trabalho de conteúdo;
- Saída estática gerada com Eleventy.

# Tecnologias

Criado com [Eleventy](https://www.11ty.dev/) e [Node.js](https://nodejs.org/). Consulte o [repositório do código-fonte](https://github.com/rawfeed/rawfeed-11ty) para saber mais.

# Histórico de alterações

Consulte o [histórico de versões](https://github.com/rawfeed/rawfeed-11ty/commits/main/).

# Licença

A adaptação está disponível sob a [licença Creative Commons Atribuição 4.0 Internacional](https://github.com/rawfeed/rawfeed-11ty/blob/main/LICENSE-RAWFEED-ASTRO). O material histórico mantido do projeto anterior em Eleventy permanece sob a [Licença MIT](https://github.com/rawfeed/rawfeed-11ty/blob/main/LICENSE.txt).
