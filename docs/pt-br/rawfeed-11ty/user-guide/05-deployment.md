# Implantação

Execute `npm run build` no diretório do site. O comando compila com Eleventy, minifica o resultado e grava o site de produção em `_site/` por padrão. Passe `--destination <dir>` para escolher outro diretório de saída.

Defina `url` e `base` em `src/_data/site.yaml` antes de compilar. A compilação gera o feed configurado, `robots.txt` e `sitemap.xml`, além dos recursos do site. Publique o conteúdo do diretório de saída escolhido em um host estático, como GitHub Pages ou outro servidor de arquivos estáticos.

Execute `npm run rawfeed -- doctor` para verificar as configurações e os links do site. Use `npm run rawfeed -- headers` para gerar a configuração de cabeçalhos de segurança para os hosts compatíveis. Confira os cabeçalhos gerados e as configurações de integração em relação ao seu host antes da implantação.

`npm run preview` serve localmente a saída existente em `_site/`.
