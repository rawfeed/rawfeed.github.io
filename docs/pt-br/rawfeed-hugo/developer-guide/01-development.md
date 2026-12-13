# Desenvolvimento

Os requisitos são Node.js 22.23.4 ou mais recente, Hugo Extended 0.172.0 ou mais recente, Dart Sass standalone 1.109.0 e npm. Sass não é uma dependência do npm: o Hugo executa o binário `sass` encontrado em `PATH`. Instale os pacotes do projeto com `npm ci`. Para testes no navegador, instale o navegador Chromium do Playwright (`npx playwright-core install chromium`). A CI instala o Chromium e suas dependências de sistema.

Use `npm run serve` para desenvolver com Hugo (porta 4321, incluindo rascunhos), `npm run build` para gerar e minificar uma versão de produção e `npm run preview` para servir a saída existente.

## Estrutura do projeto

- `config/_default/` contém a configuração do Hugo e os parâmetros do tema.
- `content/` contém páginas, blog, pixels e publicações.
- `data/screen/` contém os dados YAML literais padrão da interface; `data/locales/<code>/` contém os arquivos YAML de tela traduzidos, gerados por tradução com IA.
- `themes/rawfeed/layouts/` contém layouts do Hugo, parciais, shortcodes, hooks de renderização e modelos de rotas gerados.
- `themes/rawfeed/assets/` contém arquivos Sass e scripts de navegador processados pelo Hugo Pipes.
- `themes/rawfeed/static/` contém recursos de fornecedores e imagens, fontes e ícones estáticos.
- `themes/rawfeed/archetypes/` contém modelos padrão de conteúdo.
- `scripts/rawfeed.mjs` registra os comandos da CLI. `scripts/lib/` contém auxiliares de site, conteúdo, idioma, seção e arquivos. `scripts/commands/` contém comandos de manutenção e tradução; `scripts/agents/` adapta Claude Code, Codex e OpenCode.
- `tests/integration/` testa compilações e comandos. `tests/browser/` verifica páginas renderizadas no Chromium.

## Renderização do Hugo

O layout base combina a estrutura das páginas com parciais do tema. `data/screen/` e os dados localizados fornecem rótulos voltados aos visitantes. Os shortcodes em `_shortcodes/` implementam recursos reutilizáveis do Markdown. Os hooks de renderização tratam imagens, links e citações em bloco. O Hugo Pipes compila estilos e scripts dos recursos do tema. `layouts/_partials/outputs.html` gera os dados de busca e as saídas dos feeds.

Ao alterar um modelo, siga os nomes de chaves de dados existentes no Hugo e confira as rotas padrão e localizadas. Layouts personalizados do projeto podem substituir layouts do tema usando a hierarquia normal de busca do Hugo. Coloque as substituições do usuário fora do tema para que sobrevivam às atualizações.

## Implementação da CLI

`scripts/rawfeed.mjs` declara comandos com Commander. `scripts/lib/project.mjs` gerencia a configuração e a seleção de idiomas. `content.mjs` e `sections.mjs` implementam operações de conteúdo e seção. `languages.mjs` gerencia a criação e remoção de idiomas. `commands/` implementa doctor, headers, backup, clean, minify e tradução. O Hugo é executado como um programa externo e pode ser substituído por `RAWFEED_HUGO`.

A tradução usa os idiomas secundários configurados em `config/_default/hugo.yaml`; os arquivos YAML de tela traduzidos são gravados em `data/locales/<code>/`. As CLIs de agentes devem estar instaladas e autenticadas conforme necessário. A CLI envia as instruções de tradução pelo agente selecionado e grava os arquivos traduzidos validados.

## Limitações atuais

A configuração do Hugo fornecida usa `baseURL: /`; defina os valores de URL/base do site de produção para a implantação. O conteúdo em português e as traduções da interface estão parcialmente implementados. O modelo do currículo e os dados de exemplo estão implementados, mas os dados padrão são um currículo de exemplo e devem ser substituídos. O envio de contato requer um endpoint do Google Apps Script implantado e uma configuração de CAPTCHA correspondente. Analytics, CAPTCHA e comentários são exibidos somente quando configurados corretamente; o comportamento da rede de terceiros depende das configurações do provedor e da política de CSP/host. `doctor` verifica problemas comuns de configuração e saída, mas não verifica todas as configurações de host nem todos os serviços externos.
