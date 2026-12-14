# Configuração

As configurações do site ficam em arquivos YAML em `src/_data/`; `src/_data/state.json` armazena as opções de seções e idiomas. O Eleventy e a CLI do RAWFeed interpretam YAML como dados.

| Arquivo | Finalidade |
| --- | --- |
| `site.yaml` | URL e caminho base do site, título, autor, caminhos de feeds, links permanentes, tags, pixels e paginação |
| `language.yaml` | Idioma padrão |
| `state.json` | Idiomas disponíveis e estado de publicação do blog, da paginação e dos pixels |
| `theme.yaml` | Tema claro/escuro, cores, tipografia, largura e configurações de Sass |
| `markdown.yaml` | Opções de alertas Markdown e âncoras de títulos |
| `integrations.yaml` | Configurações de CSP, Google, análise de dados, formulário de contato e CAPTCHA |
| `screen/*.yaml` | Textos localizados da interface |

`state.json` contém `languages`, `blog.published`, `blog.pagination` e `pixels.published`. Use `lang:add` e `lang:rm` para gerenciar idiomas adicionais. Use `blog:enable`, `blog:disable`, `pixels:enable` e `pixels:disable` para alterar a publicação das seções. Esses comandos também atualizam o front matter das páginas de seção, além do estado.

Defina `url` como a origem do site e `base` como um caminho secundário se o site estiver hospedado abaixo da raiz do domínio. `permalinks.posts` e `permalinks.pixels` aceitam tokens como `:title`, `:slug`, `:year`, `:month` e `:day`. Feeds, rotas de tags, paginação e a opção de saída de pixels também são configurados em `site.yaml`.

Os padrões de aparência e as cores de destaque ficam em `theme.yaml`; os textos específicos da interface ficam no arquivo YAML relacionado em `screen`. As integrações vêm desativadas ou vazias por padrão e devem ser configuradas antes do uso. O comando `doctor` informa problemas de configuração relevantes para a implantação.

## Migração do tema rawfeed-11ty anterior

Este guia descreve a migração da versão anterior 0.1.x do Eleventy. Essa versão usava layouts de conteúdo em `src/_pages/`, `src/_posts/` e `src/_pixels/`; a implementação atual lê `src/pages/`, `src/posts/` e `src/photos/`.

1. Faça backup do site antigo e depois mova os arquivos de conteúdo, preservando o Markdown e o front matter:
   - `src/_posts/` para `src/posts/`.
   - `src/_pixels/` para `src/photos/`.
   - `src/_pages/post/` para `src/pages/blog/post/`.
   - `src/_pages/blog/` para `src/pages/blog/index/`.
   - `src/_pages/pixels/` para `src/pages/pixels/index/`.
   - `src/_pages/base/` para `src/pages/default/page/`.
   - Mova os demais arquivos de página de `src/_pages/` para `src/pages/`. Conforme apropriado, mova o corpo/front matter de `src/_pages/about.md` para `src/index.md`. A página inicial atual escolhe uma visualização por meio do front matter `layout`; `home:about` e `home:blog` podem alterná-la.
2. Ajuste os metadados de página e layout aos exemplos atuais. Os links permanentes antigos geravam `/blog/<slug>/` para publicações, `/pixels/<slug>/` para pixels e `/<slug>/` para páginas. Os padrões atuais são configuráveis em `src/_data/site.yaml`; confira os valores explícitos de `permalink` e os links internos após mover o conteúdo.
3. Substitua as configurações antigas de `_data/options.yaml` pelos arquivos atuais em `src/_data/`: valores gerais do site em `site.yaml`; idioma em `language.yaml` e lista de idiomas em `state.json`; aparência em `theme.yaml`; comportamento Markdown em `markdown.yaml`; integrações em `integrations.yaml`; textos de interface em `screen/*.yaml`. Os antigos valores `url`/`baseurl` correspondem a `url`/`base`, e os valores `header` são representados em `screen/navbar.yaml`.
4. Transfira os layouts e includes Liquid personalizados de `src/_layouts/` e `src/_includes/` para a estrutura atual de componentes, visualizações e layouts em `src/_includes/` e `src/_layouts/`. Compare cada modelo com a implementação atual; os nomes dos arquivos e suas responsabilidades mudaram.
5. Mova as personalizações Sass de `src/assets/scss/style.scss` para a estrutura atual em `src/styles/` e atualize a configuração Sass do tema. Revise separadamente os arquivos CSS gerados ou substituições em `src/assets/css/`; não copie CSS gerado sobre os estilos atuais do tema.
6. Substitua o uso antigo dos comandos npm: use `npm run rawfeed -- create:draft` em vez de `create:post` e publique um rascunho com `npm run rawfeed -- post:draft`. Substitua chamadas antigas a `clean:*` por `npm run rawfeed -- clean:cache` ou `npm run rawfeed -- clean:all`. As tarefas específicas do Sass antigo são tratadas pelos comandos atuais `build` e `serve`. Compare os utilitários personalizados que ficavam em `tools/scripts/` com a CLI e os módulos atuais em `scripts/`; não substitua `scripts/rawfeed.mjs` nem a configuração do projeto pelas versões antigas.

O `.eleventy.js` anterior declarava coleções a partir das pastas com prefixo de sublinhado e fornecia filtros antigos. O `.eleventy.js` atual configura dados YAML, monitora `src/`, usa `src/routes.11ty.js` para rotas geradas e grava recursos, feeds, `robots.txt` e sitemap após uma compilação bem-sucedida no sistema de arquivos. Confira novamente os caminhos e o comportamento no código-fonte atual; não presuma que os nomes antigos de coleções ou filtros ainda estão disponíveis.
