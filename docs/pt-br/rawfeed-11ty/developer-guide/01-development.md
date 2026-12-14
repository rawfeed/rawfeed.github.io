# Ambiente e estrutura de desenvolvimento

Instale Node.js 22.23.4 ou superior e npm. Instale as dependências com `npm ci` e depois execute `npm run serve` para iniciar o servidor de desenvolvimento na porta 4321. Execute `npm run build` para gerar uma compilação de produção.

## Estrutura do projeto

- `.eleventy.js` configura o Eleventy, o processamento de dados YAML, o monitoramento da origem e a geração posterior à compilação de recursos, feeds, `robots.txt` e sitemap.
- `src/` é o diretório de entrada do Eleventy. `_data/` contém configurações YAML/JSON; `_includes/` contém componentes de renderização, visualizações, shortcodes e auxiliares de saída; `_layouts/` contém os layouts dos documentos.
- `src/routes.11ty.js`, `src/site.mjs` e `src/lib/` montam o conteúdo, as rotas, a localização, a renderização e as URLs.
- `src/pages/`, `src/posts/`, `src/drafts/` e `src/photos/` contêm páginas editáveis, publicações, rascunhos e pixels/fotos.
- `src/styles/` contém Sass; `src/scripts/` contém scripts executados no navegador; `src/assets/` contém recursos estáticos.
- `scripts/rawfeed.mjs` define a CLI local. A lógica de suporte fica em `scripts/lib/`, `scripts/commands/` e `scripts/agents/`.
- `tests/` contém arquivos de teste do Node.
- `_site/` é a saída de compilação gerada.

A compilação da CLI de produção usa um diretório temporário, minifica o site gerado e depois copia os arquivos de saída para o destino. A configuração do Eleventy define `src` como entrada e `_site` como saída padrão.

## Scripts npm

- `npm run rawfeed -- <command>` executa a CLI do RAWFeed.
- `npm run serve` inicia o site de desenvolvimento.
- `npm run build` compila e minifica o site de produção.
- `npm run preview` serve a saída existente.
- `npm run eleventy -- <options>` invoca o Eleventy pela CLI.
- `npm test` compila o site e executa a suíte de testes do Node.

Use `npm run rawfeed -- help` para consultar a lista atual de comandos. As convenções de configuração e conteúdo estão no [índice da documentação](../README.md).
