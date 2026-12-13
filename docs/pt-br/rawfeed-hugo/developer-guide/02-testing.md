# Testes e documentação

`npm test` executa `npm run build` e, em seguida, o executor de testes do Node. A suíte inclui testes de integração da saída do build e dos comandos da CLI, além de testes de navegador em `tests/browser/`, que usam Playwright com Chromium. A CI é executada no Ubuntu com Node 24, instala Hugo Extended 0.172.2 e Dart Sass autônomo 1.109.0, instala as dependências do npm e o Chromium com as dependências do sistema e, depois, executa `npm test`.

Os requisitos locais são Hugo Extended 0.172.0 ou mais recente, Dart Sass 1.109.0 disponível como `sass` no `PATH`, Node.js 22.23.4 ou mais recente, dependências do npm e Playwright Chromium para verificações no navegador. Dart Sass é um executável autônomo, não um pacote npm. `npm test` compila o site, portanto grava a saída gerada.

Verificações manuais úteis após alterações em templates ou configurações incluem, conforme o caso, uma página comum, uma publicação do blog, uma página de tag, uma página de pixel, uma rota localizada, a busca, os comentários, o formulário de contato, o currículo e incorporações externas. Confira a saída de produção ao testar URLs canônicas e análises; os scripts de análise são gerados apenas em compilações de produção do Hugo.

## Documentação

A documentação em inglês fica em `docs/`. Mantenha os nomes e padrões dos comandos sincronizados com `scripts/rawfeed.mjs`, `package.json`, `config/_default/`, `data/screen/` e os templates do tema. Documente os recursos incompletos e os pré-requisitos de configuração nos locais em que os usuários se deparam com eles. Os guias do Astro podem ser usados como lista de verificação da cobertura da migração, mas descreva apenas o comportamento implementado no Hugo.
