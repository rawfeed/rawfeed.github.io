# Configuração e migração do Astro

As configurações do site são distribuídas entre a configuração do site no Hugo, os parâmetros do tema e os dados de interface em YAML.

| Arquivo | Finalidade |
| --- | --- |
| `config/_default/hugo.yaml` | URL base, título, tema, lista de idiomas, fuso horário, taxonomias, links permanentes, paginação, marcação e modo do tema |
| `config/_default/params.yaml` | Padrões do tema, imagem de SEO, feeds, CSP e integrações de serviços, chaves de seção e ponte de parâmetros do tema |
| `data/screen/*.yaml` | Texto da interface e configurações de apresentação por seção |
| `themes/rawfeed/hugo.yaml` | Padrões do tema e valores do esquema de parâmetros |
| `themes/rawfeed/theme.toml` | Identidade do tema e versão mínima do Hugo |

O Hugo mescla a configuração do projeto com os padrões do tema. Os valores do projeto prevalecem sobre os padrões do tema. Sempre que possível, mantenha as configurações locais em `config/` e `data/`, em vez de editar o tema.

## Configurações de URL e idioma

`baseURL` em `config/_default/hugo.yaml` tem como padrão `/`. Defina-o como a origem canônica completa da implantação, por exemplo, `https://example.com/`. O comportamento de `relativeURLs` não é personalizado por este projeto. Para hospedar o site abaixo de um caminho do domínio, configure a URL base do Hugo e o suporte ao host de forma consistente e, em seguida, verifique as URLs canônicas e os recursos gerados.

`defaultContentLanguage` tem como padrão `en-us`. `languages.en-us` e `languages.pt-br` definem a localidade, o rótulo e o peso. Adicione aqui as entradas de idioma e inclua o conteúdo e os dados de interface correspondentes. O comando de CLI `lang:add` prepara os arquivos e a entrada de idioma na configuração. O texto da interface fica em `data/screen/`, e o tema usa uma tela específica do idioma quando disponível, com os dados padrão como alternativa.

## Opções de tema e conteúdo

Os valores a seguir em `config/_default/params.yaml` controlam os padrões do tema.

| Configuração | Padrão | Efeito |
| --- | --- | --- |
| `default.separator` | `⨟` | Separador de exibição do tema |
| `default.width` | `920` | Largura do layout principal |
| `default.background_focus` | `false` | Chave de estilo do foco do plano de fundo |
| `default.rounding` | `false` | Chave de estilo arredondado |
| `default.user_select` | `text` | Comportamento da seleção de texto |
| `default.font.style` | IBM Plex Mono, DejaVu Sans Mono, Consolas, monospace | Pilha de fontes |
| `default.font.size` | `16px` | Tamanho base da fonte |
| `default.font.spacing` | `normal` | Configuração do espaçamento entre letras |
| `feeds.path` | `/feed.xml` | Caminho do feed Atom |
| `feeds.json` | `false` | Geração de feed JSON adicional |
| `feeds.tags` | `false` | Feeds por tag quando ativados |
| `feeds.languages` | `false` | Feeds por idioma quando ativados |
| `feeds.full_content` | `false` | Inclusão do conteúdo completo nos feeds JSON opcionais e na geração de feeds |
| `feeds.limit` | `20` | Limite de itens do feed |
| `blog_enabled` | `true` | Chave da seção do blog usada pelos templates do tema |
| `pixels_enabled` | `true` | Chave da seção Pixels usada pelos templates do tema |
| `pagination_enabled` | `true` | Chave de paginação |
| `posts_per_page`, `post_sort_field`, `post_sort_reverse`, `post_pagination_limit` | `50`, `date`, `true`, `0` | Paginação e ordenação do blog. Um limite igual a zero deixa o número de páginas sem restrição. |
| `heading_anchors` | `false` | Chave de âncoras nos títulos |
| `github_alerts` | `false` | Chave de renderização de alertas no estilo GitHub |

O destaque claro padrão do tema é `#9D272A`, e o escuro é `#F2A99D`. O modo padrão do tema é `auto`. As traduções por idioma dos rótulos visíveis devem ficar em `data/screen/`.

## Dados de tela e localização

`data/screen/navbar.yaml`, `home.yaml`, `blog.yaml`, `contact.yaml`, `footer.yaml`, `donate.yaml`, `maintenance.yaml`, `page.yaml`, `pixels.yaml`, `pub.yaml`, `resume.yaml` e `socials.yaml` contêm dados YAML literais. Os textos de tela incluídos no repositório estão principalmente em inglês. Um idioma traduzido pode fornecer seus próprios dados YAML correspondentes. Traduza os valores e preserve as chaves e os tipos, pois os templates acessam essas chaves diretamente.

O conteúdo `pt-br` incluído no repositório contém índices traduzidos para as seções inicial, blog e Pixels. Várias páginas comuns e arquivos de dados de tela ainda estão em inglês. Quando falta texto localizado, os dados de tela padrão podem ser usados como alternativa. A localização para português é parcial.

## Integrações opcionais

Por padrão, todas as integrações estão desativadas ou vazias. Configure apenas as integrações usadas pelo site.

- `services.google.site_verification` define o valor de verificação da pesquisa.
- `services.google.analytics.enable` tem como padrão `false`. Defina `id` ao ativar a análise de dados.
- `services.google.apps_script.url` fornece o endpoint do formulário de contato.
- `services.google.recaptcha.pubkey` está disponível para a integração de CAPTCHA configurada.
- `services.plausible`, `services.umami` e `services.goatcounter` ficam desativados por padrão e aceitam identificadores e hosts específicos do provedor.
- `services.captcha.provider` tem como padrão um valor vazio. `fraud_defense.site_key` e `turnstile.site_key` também têm como padrão um valor vazio. O envio de contatos exige uma configuração compatível do provedor e uma URL do Apps Script.
- `data/screen/blog.yaml` define `blog.post.comments.provider` como `giscus` ou `disqus`. O Giscus precisa dos identificadores do repositório e da categoria. O Disqus precisa de um nome curto.

As listas de origens CSP ficam em `services.csp`. Os padrões do tema permitem os hosts usados pelos seus embeds e pelas integrações selecionadas. Adicione os hosts de provedores personalizados à lista relevante: `frame-src`, `connect-src`, `img-src`, `script-src`, `style-src`, `font-src` ou `media-src`. Execute `npm run rawfeed -- doctor` para encontrar algumas configurações ausentes comuns.

## Mapa de migração do Astro

A documentação do Astro usa arquivos TypeScript em `_config/` e diretórios de conteúdo como `_posts/`. O Hugo usa YAML, `content/`, `data/` e layouts do Hugo. Converta os valores manualmente.

| Astro | Hugo |
| --- | --- |
| `siteConfig.url`, `siteConfig.base` | `baseURL` em `config/_default/hugo.yaml` |
| `siteConfig.title`, `siteConfig.author` | `title` e `author` na configuração do Hugo ou nos parâmetros do tema |
| `siteConfig.feeds` | `feeds` em `config/_default/params.yaml` |
| `siteConfig.permalinks`, `tags`, `pagination` | `permalinks`, `taxonomies` e `pagination` em `hugo.yaml` |
| `language.default` e `i18n` do Astro | `defaultContentLanguage` e `languages` em `hugo.yaml` |
| `theme.default`, `colors`, `default`, Sass | `theme`, `colors`, `default` nos parâmetros do tema e nos recursos Sass do tema |
| Configurações de alertas Markdown e âncoras | `github_alerts` e `heading_anchors` nos parâmetros do tema |
| `services` em `_config/integrations.ts` | `services` em `params.yaml` |
| `_config/state.json` de seções | `blog_enabled`, `pixels_enabled`, `pagination_enabled` nos parâmetros do tema |
| `_config/screen/*.ts` | `data/screen/*.yaml` |
| Layouts e componentes do Astro | Layouts, parciais, shortcodes e hooks de renderização do Hugo |
| `dist/` | `public/` |

As integrações e os componentes do Astro não são executados pelo Hugo. Recrie o comportamento necessário usando templates e shortcodes do Hugo. Não há um comando automático de migração do Astro para o Hugo.
