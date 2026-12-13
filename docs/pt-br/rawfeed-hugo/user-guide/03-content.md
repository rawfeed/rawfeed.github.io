# Conteúdo e hierarquia do Hugo

O Hugo lê Markdown de `content/`. O front matter e os arquétipos de conteúdo definem os metadados das páginas e os valores padrão. Consulte `themes/rawfeed/archetypes/` para ver os arquétipos do tema.

| Conteúdo | Localização |
| --- | --- |
| Página inicial | `content/_index.md` |
| Páginas regulares | `content/<name>.md` |
| Índice da seção do blog | `content/blog/_index.md` |
| Publicações do blog | `content/blog/<slug>.md` |
| Rascunhos do blog | `content/blog/` com `draft: true` ou uma data de publicação futura |
| Índice e entradas da seção de pixels | `content/pixels/` |
| Publicações | `content/pub/` |
| Textos da interface | `data/screen/*.yaml` |
| Layouts e shortcodes do tema | `themes/rawfeed/layouts/` |
| Configuração do projeto | `config/_default/` |

A configuração de idiomas do Hugo fica em `config/_default/hugo.yaml`. O idioma padrão é `en-us`. O conteúdo em inglês fica na raiz. A tradução para `pt-br` usa arquivos com sufixo de idioma, como `content/_index.pt-br.md`, e arquivos correspondentes para as seções. O Hugo gera URLs com prefixo de idioma. Quando pertinente, as referências às traduções podem ser associadas por meio de campos de front matter `translationKey` correspondentes. A opção `--ref` da CLI grava o campo de referência configurado no repositório; por isso, confira o front matter resultante e os templates ao associar variantes de idioma.

## Front matter e rascunhos

Use front matter YAML entre linhas `---`. Em geral, as publicações do blog definem `title`, `date`, `description`, `tags` e `rawfeed_layout: blog/post`. O arquivo do índice do blog e o índice de pesquisa são gerados a partir de páginas com o layout `blog/post`. Um rascunho é excluído da produção, a menos que o Hugo seja instruído a compilar rascunhos. `npm run serve` inclui rascunhos por padrão.

Defina `published: false` somente quando o template ou a lógica de compilação pertinente usar esse campo. O controle padrão de rascunhos do Hugo é o valor `draft` no front matter. Use o arquétipo e o conteúdo de exemplo como referência confiável para o esquema de cada tipo de conteúdo.

## Shortcodes

O tema fornece shortcodes do Hugo em `themes/rawfeed/layouts/_shortcodes/`. Veja um exemplo.

```text
{{< video title="Talk" url="https://youtu.be/AaCMvEXM-HQ" >}}
{{< image src="/assets/images/example.jpg" title="Example" caption="Caption" width="640" >}}
{{< alert type="warning" content="Check this setting." >}}
{{< chart label="Visitors" labels="Jan,Feb" data="3,5" >}}
{{< tabs >}}...{{< /tabs >}}
{{< details summary="More information" >}}...{{< /details >}}
```

O shortcode de vídeo aceita YouTube, Vimeo, Dailymotion, fontes de frame HTTPS configuradas e extensões comuns de arquivos de vídeo. O YouTube usa o domínio com privacidade aprimorada. O host de vídeo precisa ser permitido por `services.csp.frame-src`. Arquivos de vídeo exigem uma política `media-src` adequada. O shortcode de imagem aceita alinhamento, dimensões, opções de carregamento preguiçoso, legenda e estilo de borda. O shortcode de gráfico carrega o runtime do Chart.js incluído localmente. Os shortcodes de abas, detalhes, alertas, imagem, links sociais e vídeo estão implementados.

O Goldmark permite HTML inseguro, e os atributos de bloco e título estão habilitados em `config/_default/hugo.yaml`. Isso permite HTML bruto no Markdown. Tenha cuidado ao aceitar conteúdo não confiável.

## Mapeamento da migração do Astro

Astro e Hugo usam sistemas diferentes de conteúdo e templates. Os diretórios do Astro não funcionam como entrada do Hugo sem conversão.

| Origem no Astro | Destino ou equivalente no Hugo |
| --- | --- |
| `index.md` | `content/_index.md` |
| `_posts/YYYY-MM-DD-slug.md` | `content/blog/slug.md`, mantenha a data no front matter |
| `_drafts/` | `content/blog/` com Hugo `draft: true` |
| `_pages/` | `content/<name>.md` |
| `_pixels/` | `content/pixels/` |
| `_config/state.json` | `config/_default/params.yaml` e configurações de seção/front matter do Hugo |
| `_config/generic/site.ts` | `config/_default/hugo.yaml`, `config/_default/params.yaml` |
| `_config/generic/theme.ts` | `config/_default/params.yaml` mais o Sass do tema |
| `_config/generic/i18n.ts` | Configuração de idioma de `config/_default/hugo.yaml` |
| `_config/integrations.ts` | Valores `config/_default/params.yaml` `services` e configuração de CSP |
| `_config/screen/*.ts` | `data/screen/*.yaml` |
| `_config/screen/<code>/` | Dados de tela específicos do idioma em `data/screen/`, conforme suportado pela busca de dados do Hugo |
| `src/styles/` | `themes/rawfeed/assets/styles/` ou substituições de `assets/` do site |
| `src/scripts/` | `themes/rawfeed/assets/scripts/` ou substituições de assets do site |
| `src/includes/` e componentes Astro | Layouts, parciais, shortcodes e hooks de renderização do Hugo em `themes/rawfeed/layouts/` |
| `dist/` | Saída padrão do Hugo `public/` |

Transfira os valores manualmente e revise cada compilação do Hugo. Componentes, integrações e auxiliares de conteúdo do Astro não têm conversores automáticos. O mesmo princípio se aplica a layouts antigos do Jekyll e includes do Liquid. Converta o uso de includes do Astro em shortcodes ou parciais do Hugo.
