# Comandos

Execute os comandos a partir da raiz do site. Formato geral: `npm run rawfeed -- <command> [options]`. `npm run rawfeed` ou `npm run rawfeed -- help` exibe a ajuda agrupada; use `npm run rawfeed -- help <command>` ou `<command> --help` para ver detalhes. Os atalhos do pacote são `npm run build`, `npm run serve`, `npm run preview`, `npm test` e `npm run hugo -- <Hugo options>`.

## Desenvolvimento

| Comando | Comportamento |
| --- | --- |
| `serve [Hugo options]` | Executa `hugo server`, usa a porta 4321 por padrão e inclui rascunhos, a menos que isso seja explicitamente substituído. |
| `build [Hugo options]` | Executa `hugo build` e, em seguida, minifica HTML/JavaScript e otimiza PNG/JPEG no destino selecionado (por padrão, `public/`). |
| `preview [options]` | Serve os arquivos já compilados, usando `public/` por padrão. |
| `hugo [Hugo options]` | Executa o Hugo diretamente; `hugo stop` interrompe os servidores Hugo/preview deste projeto. |
| `test` | Executa `npm test`: compilação de produção, testes de integração e testes no navegador Chromium. |
| `install` | Executa `npm install`. |
| `version` | Exibe o nome e a versão do pacote. |

O wrapper mapeia `--outDir` para Hugo `--destination` e `--drafts` para `--buildDrafts`. O executável do Hugo é `hugo` por padrão; defina `RAWFEED_HUGO` para selecionar outro executável.

## Conteúdo

| Comando | Opções | Comportamento |
| --- | --- | --- |
| `create:draft`, `create:page`, `create:pixel` | `--lang <code>`, `--ref <ref>`, `-y, --yes` | Cria conteúdo com base no arquétipo correspondente. `--ref` define um `translationKey` compartilhado. |
| `post:draft` | `--lang <code>` | Move os rascunhos para a área de posts do blog. |
| `post:list` | `--lang <code>`, `--tag <tag>`, `--date <prefix>` | Lista posts, com filtros opcionais por tag ou prefixo de data. |
| `restore:resume`, `restore:donate`, `restore:contact`, `restore:licenses` | `--lang <code>`, `-y, --yes` | Restaura conteúdo de exemplo de `scripts/templates/`. |
| `home:about`, `home:blog` | — | Seleciona a página sobre ou o índice do blog como página inicial. |
| `blog:enable`, `blog:disable`, `pixels:enable`, `pixels:disable` | — | Ativa ou desativa a configuração da seção. |

`--lang` usa o idioma de conteúdo padrão do site quando não é informado. `-y` pula a confirmação quando disponível. Os arquivos de idioma seguem as convenções de sufixos de idioma do Hugo; confira o arquivo criado e a opção `--help` para ver o comportamento específico do comando.

## Idiomas

- `lang:add <code>` adiciona um idioma secundário à configuração do Hugo e prepara arquivos de tela/seção específicos para esse idioma.
- `lang:rm <code> [-y, --yes]` remove o idioma e o conteúdo localizado associado após a confirmação.

Os códigos têm duas ou três letras e podem incluir subtags opcionais (por exemplo, `es` ou `es-mx`). O idioma padrão não pode ser removido como idioma secundário.

## Tradução com IA

Os comandos traduzem posts do blog, páginas, pixels e dados da interface. Eles usam os idiomas secundários configurados; se `--lang` não for informado, todos os idiomas secundários serão selecionados. Configure primeiro os idiomas com `lang:add` ou `config/_default/hugo.yaml`.

| Comando | Arquivos traduzidos |
| --- | --- |
| `translate` | Todos os tipos ou os tipos selecionados com `--only` |
| `blog:translate` | Posts do blog |
| `page:translate` | Páginas e páginas de índice de seção |
| `pixel:translate` | Entradas de pixel |
| `config:translate` | Dados YAML de tela/interface |
| `ai status` | Agente de IA instalado e status de login |
| `ai -a <claude|codex|opencode> -lm` | Lista os modelos disponíveis para o agente selecionado |

Opções de tradução: `-l, --lang <code>` seleciona um idioma secundário; `-a, --agent <agent>` seleciona Claude Code, Codex ou OpenCode; `-m, --model <model>` seleciona um modelo; `-e, --effort <low|medium|high>` define o nível de raciocínio (padrão: `medium`; não é usado pelo OpenCode); `-i, --ignore <patterns>` ignora caminhos de origem separados por vírgulas; `-u, --update` refaz traduções cuja origem foi alterada; `-n, --dry-run` informa o que seria feito sem alterar arquivos; `-y, --yes` pula a confirmação. `translate` também aceita `--only posts,pages,pixels,data` e `--install-skill` para instalar a skill de tradução nos agentes compatíveis. Cada comando especializado seleciona seu próprio tipo. Use `--help` para conferir as opções exatas.

Instale a CLI do agente escolhido e autentique-se antes de traduzir. Se nenhum agente for especificado, a CLI solicitará que você selecione um. As traduções existentes são comparadas com suas fontes; arquivos traduzidos manualmente são mantidos, a menos que a atualização seja solicitada. As traduções de conteúdo usam arquivos Markdown com sufixo de idioma; o YAML de telas traduzido é gravado em `data/locales/<code>/`.

## Manutenção

| Comando | Opções e comportamento |
| --- | --- |
| `doctor [path]` | Verifica URL/base, robots/sitemap, links internos gerados, contato/CAPTCHA, analytics e comentários. `--html` verifica IDs duplicados e imagens sem texto alternativo; `--assets` verifica referências a source maps publicados; `--seo` verifica URLs canônicas; `--all` ativa as três opções. |
| `headers` | Gera trechos de cabeçalhos de segurança; veja as opções abaixo. |
| `minify` | Minifica `public/`, otimiza PNG/JPEG quando o resultado fica menor, cria variantes WebP/AVIF e adiciona as variantes compatíveis aos elementos de imagem gerados. |
| `backup` | Grava um backup ZIP em `tmp/`. `-d, --destination <dir>` seleciona um diretório de destino existente; `-a, --append <path>` inclui um caminho adicional relativo ao projeto e pode ser repetido. |
| `clean --cache`, `clean --all`, `clean:cache`, `clean:all` | Remove caches/trava do Hugo e o `public/` gerado; `--all` também remove o estado adicional gerado pelo projeto, descrito pelo comando. |
| `new [path] [--force]` | Cria uma cópia do site (por padrão, `my-site`). Destinos não vazios exigem `--force`; os arquivos substituídos são mantidos em um diretório de backup com data e hora no nome. |

`doctor` retorna um status de falha quando encontra erros. Primeiro faça a compilação para verificar links gerados e arquivos de saída. Ele não valida todas as configurações nem todos os serviços externos.

### Opções de cabeçalho

`headers` aceita `-t, --target <target>` (`netlify`, `cloudflare`, `nginx`, `caddy` ou `all`; padrão: all; pode ser repetido ou receber valores separados por vírgulas), `-o, --output <dir>` (padrão: `headers/`), `--frame-ancestors <sources>` (padrão: `'self'`), `--coep <credentialless|require-corp>` (omitido por padrão), `--preload` (adiciona o preload de HSTS) e `-f, --force` (sobrescreve arquivos existentes). Netlify/Cloudflare recebem arquivos `_headers`; nginx/Caddy recebem trechos de inclusão. COEP pode impedir o carregamento de incorporações de terceiros.
