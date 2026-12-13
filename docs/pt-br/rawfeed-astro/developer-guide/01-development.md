# Ambiente de desenvolvimento

Instale Node.js 22.23.4 ou superior e execute `npm ci`. Use `npm run serve` para iniciar o servidor de desenvolvimento na porta 4321 e `npm run build` para gerar o site de produção.

## Scripts npm

O `package.json` define estes scripts:

- `rawfeed`: executa a CLI em `scripts/rawfeed.mjs` (`npm run rawfeed -- <command>`).
- `serve`: inicia o servidor de desenvolvimento na porta 4321 com Astro `dev`.
- `build`: compila o site e minifica o resultado.
- `preview`: executa `astro preview`.
- `astro`: executa Astro com os argumentos fornecidos. `npm run astro stop` interrompe os servidores Astro deste projeto, inclusive `astro dev` e `astro preview` em primeiro plano.
- `test`: executa `npm run build` e depois `node --test`.

## Estrutura do projeto

- `src/site.mjs` carrega as configurações do rawfeed-astro e renderiza o Markdown, incluindo os atalhos Liquid.
- `src/pages/` define as rotas de conteúdo, feeds, assets, sitemap e robots.
- `src/layouts/` e `src/components/` renderizam as páginas. `src/components/SitePage.astro` associa o `layout` ao componente correspondente em `src/components/layouts/`. Um layout desconhecido interrompe o build.
- `src/includes/` guarda os includes Liquid (`markdown/`, `feed/`, `assigned` e `contact/google-apps-script.gs`). Os estilos Sass ficam em `src/styles/` e `src/styles/main.scss`.
- `src/view.mjs` fornece idioma, rotas, textos e configurações aos componentes. `src/integrations.mjs` resolve as configurações de CAPTCHA e analytics.
- O conteúdo Liquid aparece em posts e páginas (`{% include markdown/... %}` e `{% highlight %}`), nos atalhos em `src/includes/markdown/`, nos scripts de `assets/js/` e nos feeds em `src/includes/feed/`.
- `_config/` contém as [configurações](../user-guide/04-configuration.md). `astro.config.mjs` as passa para o Astro, e a CLI as importa diretamente. Use TypeScript que possa ser convertido removendo apenas os tipos, sem `enum` ou `namespace`, com extensão `.ts` nos imports.
- `_config/screen/` contém os textos da interface, carregados por `src/site.mjs`. Como a CLI lê os arquivos sem executá-los, use apenas dados literais.
- Edite o conteúdo em `_posts/`, `_pages/`, `_pixels/` e `_drafts/`. Os diretórios `assets/`, `blog/`, `pixels/` e `pub/` ficam na raiz.
- `scripts/` contém a CLI e as ferramentas de manutenção.
- `tests/` verifica as rotas, os assets e os comandos. `build.test.mjs` cobre o site compilado, e `commands.test.mjs` cobre a CLI.

O Astro gera arquivos estáticos. Use os arquivos de configuração e conteúdo existentes para que a CLI, o servidor de desenvolvimento e o build leiam os mesmos dados.

## Organização da CLI

`scripts/` reúne os comandos. A renderização fica em `src/`.

- `rawfeed.mjs`: ponto de entrada de `npm run rawfeed`. Define comandos, opções e exemplos com Commander. Com exceção de `ai` e `version`, exige `_config/index.ts` e `_config/state.json`.
- `lib/ui.mjs`: mensagens, perguntas (`ask`, `confirm`), erros esperados (`Fail`) e gravações por arquivo temporário.
- `lib/project.mjs`: verificações do projeto, idiomas, códigos de idioma e edição de YAML com preservação dos comentários.
- `lib/content.mjs`: `create:*`, `restore:*`, `post:list` e `post:draft`.
- `lib/sections.mjs`: `home:*` e os controles de `blog:*` e `pixels:*`.
- `lib/languages.mjs`: `lang:add` e `lang:rm`.
- `lib/literal.mjs`: leitura de dados literais em `_config/screen/`, sem executá-los. Usado por `translate.mjs` e `maintenance.mjs`.
- `lib/site.mjs`: `serve`, `build`, `preview`, `install`, `clean`, `backup` e `new`.
- `translate.mjs`: encontra traduções ausentes ou desatualizadas, monta as solicitações, valida as respostas e grava os arquivos.
- `agents.mjs`: executa Claude Code, Codex ou OpenCode sem interação e informa os modelos e o status.
- `maintenance.mjs`: `doctor`, `headers` e `minify`.
- `templates/`: exemplos usados por `restore:*` (`contact.md`, `donate.md`, `licenses.md`, `resume.md`) e o `SKILL.md` instalado por `translate --install-skill`.

Para adicionar um comando, declare-o em `scripts/rawfeed.mjs` e implemente-o no módulo do grupo correspondente. `npm test` executa os comandos em um site temporário.
