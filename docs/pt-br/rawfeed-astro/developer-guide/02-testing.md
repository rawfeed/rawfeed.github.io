# Testes e documentação

Execute `npm test` para compilar o site e testar as páginas geradas e os comandos. `tests/build.test.mjs` verifica o site compilado, enquanto `tests/commands.test.mjs` exercita os comandos. Esses testes criam um site temporário para preservar os exemplos do repositório.

Ao alterar a renderização, confira uma página comum, um post, uma página de tag, uma rota localizada e um caminho base configurado. Verifique também os links internos e se as integrações seguem as configurações YAML.

O código fonte da documentação fica em `docs/` neste repositório. O projeto `rawfeed.github.io` publica esse diretório sob `/rawfeed-astro/docs/`. Uma alteração em `docs/` na branch `main` solicita um novo build quando o segredo `SITE_DISPATCH_TOKEN` está configurado. Caso contrário, o build diário incorpora a mudança. Para prévia local, defina `RAWFEED_ASTRO_DOCS=../rawfeed-astro/docs` no checkout do site e execute `npm run serve`.
