# Comandos

Execute os comandos do projeto na pasta do site com `npm run rawfeed -- <command> [options]`, que espelha `bundle exec rawfeed <command>` em rawfeed-jekyll. Os comandos `ai` são a exceção: escreva-os sem `--`, como mostrado em [Traduções com IA](#ai-translations).

Execute `npm run rawfeed` para listar todos os comandos, agrupados e com uma descrição de cada um. Consulte a ajuda de um comando com `npm run rawfeed -- help blog:translate`, `npm run rawfeed -- blog:translate help` ou `npm run rawfeed -- blog:translate --help`. As formas são equivalentes.

Opções desconhecidas e argumentos extras são erros, exceto em `serve`, `build` e `preview`, que passam suas opções para o Astro. `npm run rawfeed -- build --help` mostra as opções do Astro; `npm run rawfeed -- help build` mostra a ajuda do rawfeed-astro para `build`.

## Desenvolvimento e manutenção

| Comando | Finalidade |
| --- | --- |
| `install` | Instala as dependências (`npm install`) |
| `serve` | Inicia o servidor de desenvolvimento na porta 4321 |
| `build`, `preview` | Gera o site para produção, minificando-o, ou exibe uma prévia |
| `test` | Gera o site e executa os testes (igual a `npm test`) |
| `help`, `version` | Exibe a ajuda do comando ou a versão |
| `new [path] [--force]` | Cria uma cópia independente do site (pasta padrão: `my-site`) |
| `clean:cache`, `clean:all` | Remove `.astro`, `node_modules/.vite` e `dist/` |
| `minify` | Minifica HTML, JavaScript e imagens em `dist/` |
| `backup [-d dir] [-a path]` | Cria um backup ZIP |
| `doctor [path]` | Verifica a configuração do site e os links internos |
| `headers [options]` | Gera cabeçalhos de segurança para Netlify, Cloudflare, nginx ou Caddy |

`clean:cache`, `clean:all`, `clean --cache` e `clean --all` removem as mesmas pastas.

`build` e `minify` também reotimizam as imagens JPEG e PNG em `dist/`, criam cópias WebP e AVIF ao lado delas e usam essas cópias em elementos `<picture>` no HTML.

`new` copia o site sem `node_modules`, `dist`, `.git`, `.astro`, `tmp` e `headers`. Execute `npm install` na nova pasta antes de usá-la. Os arquivos no destino que seriam sobrescritos são movidos para uma pasta `rawfeed-backup-<time>` dentro dela. Passe `--force` para usar um destino que não esteja vazio.

`backup` grava em `tmp/`. Com `-d`, grava em outra pasta, que já precisa existir. `-a` adiciona um caminho dentro do projeto e pode ser repetido; caminhos fora do projeto são ignorados. Links simbólicos não são incluídos. O executável `zip` é obrigatório.

`doctor` verifica `url` e `base` em `_config/generic/site.ts`, `robots.txt`, o mapa do site, os links internos, o formulário de contato, os comentários e as ferramentas de análise. Emite um aviso quando `_config.yml` ainda está presente, porque esse arquivo não é mais lido. Os links internos são verificados em `dist/`, então execute `build` primeiro. O comando termina com status 1 quando encontra erros.

### Verificar a saída de produção

Gere o site e execute `npm run rawfeed -- doctor --all` para verificar o `dist/` gerado, além das configurações de implantação existentes e dos links internos. Também é possível executar cada verificação opcional individualmente.

| Opção | Verificações |
| --- | --- |
| `--html` | IDs duplicados e atributos `alt` de imagem ausentes |
| `--assets` | Mapas de origem locais ausentes, referenciados por CSS ou JavaScript |
| `--seo` | URLs canônicas em páginas indexáveis que declaram metadados de robôs |

Problemas no HTML fazem o comando falhar. Problemas com mapas de origem e URLs canônicas são avisos. O comando também informa os avisos habituais sobre configurações de implantação existentes.


### Cabeçalhos

`headers` grava um arquivo para cada host em `headers/<target>/`:

| Opção | Significado |
| --- | --- |
| `-t, --target <targets>` | `netlify`, `cloudflare`, `nginx`, `caddy` ou `all` (padrão). Repita a opção ou separe os nomes com vírgulas |
| `-o, --output <dir>` | Pasta de saída (padrão: `headers`) |
| `--frame-ancestors <sources>` | Valor da `frame-ancestors` da CSP (padrão: `'self'`) |
| `--coep <mode>` | `credentialless` ou `require-corp`. Desativada por padrão: pode bloquear incorporações como YouTube e Giscus, então teste todas as páginas antes de usá-la |
| `--preload` | Adiciona `preload` ao cabeçalho HSTS |
| `-f, --force` | Substitui os arquivos existentes (caso contrário, o comando para) |

Os arquivos definem HSTS, `Cross-Origin-Opener-Policy`, a política `frame-ancestors`, `X-Content-Type-Options`, `Referrer-Policy` e `Permissions-Policy`. Copie `_headers` (Netlify e Cloudflare) para a raiz da pasta publicada. Inclua `rawfeed-headers.conf` no bloco de servidor do nginx e importe `rawfeed-headers.caddy` no bloco do site do Caddy. Confira o resultado com `curl -I https://your-site/`.

## Conteúdo e seções

- `create:draft`, `create:page` e `create:pixel` solicitam um título e criam o arquivo. `--lang <code>` grava na pasta desse idioma (por exemplo, `_drafts/pt-br/`), `--ref <ref>` define o `ref` compartilhado pelas traduções e `-y` substitui um arquivo existente sem perguntar.
- `post:draft` pergunta qual rascunho mover para `_posts/`, ou se deseja mover todos. `--lang` limita a lista a um idioma. Sem essa opção, são listados os rascunhos de todas as pastas de idiomas.
- `post:list` aceita `--tag`, `--date` (um prefixo como `2026-01`) e `--lang`. Sem `--lang`, são listadas as publicações de todas as pastas de idiomas.
- `restore:contact`, `restore:donate`, `restore:licenses` e `restore:resume` gravam uma página de exemplo em `_pages/` (ou `_pages/<code>/` com `--lang`) com `published: false`. Perguntam antes de sobrescrever um arquivo; `-y` ignora a pergunta.
- `home:about` e `home:blog` alteram a página inicial.
- `blog:enable`, `blog:disable`, `pixels:enable` e `pixels:disable` alternam as seções do site. Gravam `blog` e `pixels` em `_config/state.json` e alteram as páginas das seções em `_pages/<lang>/`. A versão anterior de `_config/state.json` é mantida como `_config/state.json.bak`.
- `lang:add CODE` prepara um idioma: copia os dados da interface, as páginas, a página inicial e as páginas das seções para `_config/screen/<code>/` e `_pages/<code>/`, e adiciona o código a `languages` em `_config/state.json`. As cópias existentes são mantidas. Depois, traduza as cópias.
- `lang:rm CODE` lista as pastas e os arquivos que serão excluídos e pergunta antes de removê-los; `-y` ignora a pergunta.

Defina `date=YYYY-MM-DD` antes de um comando de conteúdo para escolher a data, por exemplo, `date=2026-01-02 npm run rawfeed -- create:draft`.

## Traduções com IA

```sh
npm run rawfeed ai status
npm run rawfeed ai -a codex -lm
npm run rawfeed -- blog:translate -a codex --lang pt-br --dry-run
npm run rawfeed -- blog:translate -a codex --lang pt-br
npm run rawfeed -- translate -a claude --only posts,pages --update
npm run rawfeed -- translate --install-skill
```

`ai status` mostra quais agentes (`claude`, `codex`, `opencode`) estão instalados, se estão autenticados e qual é o modelo padrão. `ai -a <agent> -lm` lista os modelos de um agente, para uso com `-m`.

Os comandos de tradução são `translate`, `blog:translate`, `page:translate`, `pixel:translate` e `config:translate`. Eles aceitam:

| Opção | Significado |
| --- | --- |
| `-a, --agent <agent>` | `claude`, `codex` ou `opencode`. Obrigatório, exceto com `--dry-run` |
| `-l, --lang <code>` | Um idioma de destino (padrão: todos os idiomas secundários) |
| `-m, --model <model>` | Modelo do agente (padrão: o modelo padrão do agente, exibido por `ai status`) |
| `-e, --effort <level>` | `low`, `medium` ou `high` (padrão: `medium`). O OpenCode não usa essa opção |
| `-i, --ignore <patterns>` | Caminhos ou nomes de arquivos separados por vírgulas para ignorar |
| `-u, --update` | Traduz novamente os arquivos cuja fonte foi alterada |
| `-n, --dry-run` | Exibe apenas o relatório; nenhum agente é executado |
| `-y, --yes` | Não pergunta antes de traduzir |
| `--only <kinds>` | Somente com `translate`: `posts,pages,pixels,data` |

Os agentes precisam estar instalados e autenticados localmente. Primeiro, os comandos exibem um relatório dos arquivos ausentes, com cópias não traduzidas, desatualizados, atualizados ou traduzidos manualmente (que são mantidos como estão). Arquivos ausentes e cópias não traduzidas são traduzidos; arquivos desatualizados só são traduzidos com `--update`. Em seguida, o comando pergunta antes de traduzir. As traduções são gravadas em `_posts/<code>/`, `_pages/<code>/`, `_pixels/<code>/` e `_config/screen/<code>/`.

Cada tradução registra um hash da fonte: uma chave `rawfeed_source` no front matter ou uma linha de comentário `// rawfeed_source:` no início de cada arquivo `_config/screen/`. Uma alteração na fonte torna a tradução desatualizada. Quando um arquivo de origem não tem `ref`, o comando adiciona esse item ao front matter para que as traduções possam ser vinculadas a ele.

O comando verifica cada resposta antes de gravar o arquivo. A estrutura do front matter, a data, os blocos de código e as tags Liquid precisam corresponder à fonte; um arquivo que não corresponder será ignorado e informado no relatório. Uma resposta `_config/screen/` precisa conter somente dados literais; uma resposta que contenha código é rejeitada e nada é gravado.

`translate --install-skill` copia as instruções de tradução (a skill `rawfeed-translate`) para `.claude/skills/` no Claude Code e no OpenCode, e para `.agents/skills/` no Codex e no OpenCode.

Se a cota de uso do agente se esgotar, o comando para, deixa os arquivos restantes sem tradução e termina com status 2. Execute-o novamente mais tarde para continuar. Um problema de autenticação também interrompe o comando, com status 1. Outros erros fazem o arquivo ser ignorado e o comando terminar com status 1.

## Atualizar o tema

Execute `npm run update` na raiz do site para instalar a versão estável mais recente do GitHub. Para conferir as alterações sem aplicá-las, execute `npm run update -- --dry-run`.

Novas instalações Astro 1.0.0 e 1.0.1 reparam automaticamente o atualizador original. Se um site existente de uma dessas versões ainda tiver esse atualizador, execute o instalador na pasta do site:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)" -- --repair-updater
```

O caminho do site é opcional; se omitido, a pasta atual será usada. O reparo é idempotente. Ele valida a versão do site e o conteúdo do atualizador original, e não altera um atualizador personalizado ou não compatível. Depois do reparo, confira as alterações e aplique a atualização:

```sh
npm run update -- --dry-run
npm run update
```
