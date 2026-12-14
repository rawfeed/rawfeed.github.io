# Configuração

As configurações do site ficam em `_config/`. Edite manualmente os arquivos `.ts`. `_config/state.json` contém os valores gravados pelos comandos: a lista de idiomas e as opções do blog e dos pixels. Alterar `url` ou `base` exige reiniciar o servidor de desenvolvimento.

| Arquivo | Configurações |
| --- | --- |
| `_config/generic/site.ts` (`siteConfig`) | `url`, `base`, `title`, `author`, `seo.image`, `feeds`, `permalinks`, `tags`, `pixels.output`, `pagination` |
| `_config/generic/i18n.ts` | `language.default` e a opção `i18n` do Astro |
| `_config/generic/theme.ts` | `theme.default`, `colors.accent`, `default` (separador, largura, fonte e outros), `sass` |
| `_config/generic/markdown.ts` | `github_alerts`, `heading_anchors` |
| `_config/integrations.ts` | `integrations` (integrações do Astro) e `services` (CSP, Google, Plausible, Umami, GoatCounter, CAPTCHA) |
| `_config/state.json` | `languages`, `blog.published`, `blog.pagination`, `pixels.published` |

`_config/vite.ts`, `_config/types.ts` e `_config/index.ts` contêm o plugin do servidor de desenvolvimento, os tipos e as reexportações. Não é necessário editá-los.

## URL e idiomas

Em `_config/generic/site.ts`, defina `url` como a origem do site, por exemplo, `https://example.com`, e `base` como um subcaminho, como `/blog`, quando necessário. Essas configurações afetam os caminhos dos recursos, as URLs canônicas, os feeds e o mapa do site.

Em `_config/generic/i18n.ts`, `language.default` define o idioma usado pelos arquivos na raiz. Os outros idiomas são listados em `languages` em `_config/state.json`, e cada um recebe suas próprias pastas e prefixo de URL. Adicione ou remova um idioma com `lang:add` e `lang:rm`. Os textos da interface ficam em `_config/screen/*.ts`, com substituições por idioma em `_config/screen/<code>/`.

## Aparência e integrações

`theme.default` em `_config/generic/theme.ts` define o tema para visitantes que ainda não escolheram um usando o botão de tema: `auto` (o padrão) segue a preferência do sistema do visitante; `light` ou `dark` sempre inicia com esse tema. A escolha do visitante é mantida no navegador e prevalece sobre essa configuração.

Em `_config/generic/theme.ts`, `colors.accent.light` e `colors.accent.dark` definem a cor de destaque de cada tema (valores hexadecimais): links, botões, contorno de foco e destaque dos cartões ao passar o cursor. Defina cores hexadecimais opcionais para `background`, `text`, `muted` e `border` em `colors.palette.light` ou `colors.palette.dark`. Cada valor omitido usa a cor incluída no tema. As fontes, a largura, o arredondamento e o separador ficam em `default`, no mesmo arquivo.

Em `_config/screen/blog.ts`, `blog.list.description` e `blog.list.tags` exibem o `description` e as etiquetas de cada publicação abaixo do título nas listas de publicações: o blog, as páginas de etiquetas, o arquivo e as categorias. Defina qualquer um deles como `false` para ocultá-lo.

A página de etiquetas e a página de categorias (`_pages/categories.md`) listam cada termo com a quantidade de publicações; cada termo tem sua própria página com as respectivas publicações, como `/blog/categories/<name>/`. A página de arquivo (`_pages/archive.md`) lista os anos na parte superior e as publicações de cada ano abaixo.

A navegação fica em `_config/screen/navbar.ts`. O Sass fica em `src/styles/`, e o comportamento do navegador fica em `src/scripts/`.

Em `_config/screen/navbar.ts`, defina `navbar.avatar.shape` como `square` ou `hexagon`. O padrão é `square`, que preserva a aparência atual e segue `default.rounding` de `_config/generic/theme.ts`. `hexagon` usa um hexágono mais completo e arredondado, com a ponta voltada para cima, no avatar do cabeçalho e na imagem ampliada do modal; o formato hexagonal tem prioridade sobre `default.rounding`.

Em `_config/screen/blog.ts`, use `blog.search.loading`, `blog.search.load_error` e `blog.search.retry` para personalizar a mensagem de carregamento, a mensagem de erro e o botão de tentar novamente. O índice é carregado quando a busca é aberta. Tentar novamente mantém a consulta atual. Use `blog.search.no_results` para uma busca bem-sucedida sem resultados.

Os comentários ficam desativados por padrão. Para ativá-los, defina `blog.post.comments.provider` em `_config/screen/blog.ts` como `giscus` ou `disqus` e preencha os campos desse provedor. Para o Giscus, defina `repo`, `repo_id` e `category_id`. Configure o consentimento de cookies em `_config/screen/footer.ts`. O formulário de contato, o CAPTCHA, as ferramentas de análise e o CSP ficam em `services` em `_config/integrations.ts`: `services.captcha`, `services.google`, `services.plausible`, `services.umami`, `services.goatcounter` e `services.csp`. Preencha as credenciais de cada integração antes de publicar. `npm run rawfeed -- doctor` informa quando há configurações incompletas.

Os alertas do Markdown e as âncoras dos títulos ficam em `_config/generic/markdown.ts`.

## Rotas e saída

Em `_config/generic/site.ts`, `feeds` define o caminho do feed Atom e os feeds adicionais (JSON, por idioma e por etiqueta), `permalinks` define os endereços das publicações e dos pixels, `tags` define as páginas de etiquetas e `pagination` define a paginação. A exibição do blog e dos pixels é controlada por `blog:enable`, `blog:disable`, `pixels:enable` e `pixels:disable`, que gravam `_config/state.json`. Execute `npm run rawfeed -- build --destination output` para escolher outro diretório de saída.

## Atualização a partir do diretório `config/`

Mova as configurações existentes do site, `state.json` e quaisquer arquivos `screen/` traduzidos de `config/` para os caminhos correspondentes em `_config/`. Se a atualização já tiver criado `_config/`, incorpore nele suas alterações locais para manter os arquivos atualizados do projeto.

## Atualização a partir de `_config.yml` e `_data/`

`_config.yml` e a pasta `_data/` (`_data/generic.yml`, `_data/screen/*.yml` e suas pastas por idioma) não são mais lidos, e não há migração automática. Mova os valores manualmente para `_config/`. `npm run rawfeed -- doctor` exibe um aviso enquanto `_config.yml` estiver presente. Um site com sua própria pasta `_sass/` ou `_includes/` move essas pastas para `src/styles/` e `src/includes/` e define `sass.sass_dir` em `_config/generic/theme.ts`.

| Chave antiga | Chave nova |
| --- | --- |
| `_config.yml` `url` | `url` em `_config/generic/site.ts` |
| `_config.yml` `baseurl` | `base` em `_config/generic/site.ts` |
| `_config.yml` `feed.path` | `feeds.path` em `_config/generic/site.ts` |
| `_config.yml` `permalink` | `permalinks.posts` em `_config/generic/site.ts` |
| `_config.yml` `collections.pixels.permalink`, `collections.pixels.output` | `permalinks.pixels` e `pixels.output` em `_config/generic/site.ts` |
| `_config.yml` `jekyll-archives` | `tags` (`enabled`, `layout`, `permalink`) em `_config/generic/site.ts` |
| `_config.yml` `pagination` | `pagination` em `_config/generic/site.ts` |
| `_config.yml` `defaults` (`published` de publicações e pixels) | `blog.published` e `pixels.published` em `_config/state.json` (use `blog:disable`, `pixels:disable`) |
| `_config.yml` `sass` | `sass` em `_config/generic/theme.ts` |
| `_config.yml` `markdown`, `kramdown`, `include`, `exclude` | Não são mais usados |
| `_data/generic.yml` `default` | `default` em `_config/generic/theme.ts` |
| `_data/generic.yml` `title`, `author`, `seo`, `feeds` | Mesmos nomes em `_config/generic/site.ts` |
| `_data/generic.yml` `layout.language.default` | `language.default` em `_config/generic/i18n.ts` |
| `_data/generic.yml` `layout.language.available` | `languages` em `_config/state.json` (use `lang:add` e `lang:rm`) |
| `_data/generic.yml` `layout.colors.accent` | `colors.accent.light` e `colors.accent.dark` em `_config/generic/theme.ts` |
| `_data/generic.yml` `theme.default` | `theme.default` em `_config/generic/theme.ts` |
| `_data/generic.yml` `content.github_alerts`, `content.heading_anchors` | `github_alerts` e `heading_anchors` em `_config/generic/markdown.ts` |
| `_data/screen/head.yml` `head` | `services` em `_config/integrations.ts` (`csp`, `google`, `plausible`, `umami`, `goatcounter`, `captcha` mantêm os mesmos nomes) |
| `_data/screen/<name>.yml` | `_config/screen/<name>.ts` (as mesmas chaves, como `export default { ... };`) |
| `_data/screen/<code>/` | `_config/screen/<code>/` |
| `_sass/` | `src/styles/` (defina `sass.sass_dir`) |
| `_includes/` | `src/includes/` |

Um idioma ainda pode substituir essas configurações com `_config/screen/<code>/generic.ts` ou `_config/screen/<code>/head.ts`, usando os formatos de chave dos arquivos antigos, como exportações padrão.

## Ícones sociais

Edite `_config/screen/socials.ts` para exibir links sociais como ícones. Defina `socials.enable` e `socials.icons.enable` como `true`. Defina `socials.icons.position` como `navbar`, `footer` ou `home`. A posição padrão é `navbar`, e apenas uma posição é exibida por vez. Defina `socials.icons.enable` como `false` para ocultar os ícones e manter disponíveis os links de texto configurados.

| Posição | Localização |
| --- | --- |
| `navbar` (padrão) | Ao lado do nome e da descrição do site, ou abaixo deles em telas estreitas |
| `footer` | Acima dos créditos do rodapé |
| `home` | Após o conteúdo da página inicial, incluindo os atalhos do terminal, quando presentes |

Adicione uma propriedade `icon` opcional a cada link que queira exibir visualmente. O valor usa duas classes do Font Awesome Free: a família e o nome do ícone. Por exemplo, `fa-brands fa-github`, `fa-brands fa-instagram` e `fa-solid fa-envelope`. Encontre os ícones disponíveis no [catálogo do Font Awesome Free](https://fontawesome.com/search?ic=free) e use os nomes de classe exibidos para o ícone. O projeto inclui localmente os conjuntos gratuitos de ícones de marcas e sólidos. Links sem `icon` permanecem no terminal e nas listas de texto em Markdown, mas não aparecem na linha de ícones. Se uma classe de ícone não puder ser resolvida, o processo de compilação registra um aviso e ignora esse ícone. Cada ícone exibido usa `title` do link como dica de ferramenta e nome acessível.
