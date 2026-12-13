# Publicação

Execute `npm run build` e publique o conteúdo de `dist/` no GitHub Pages, Netlify, Cloudflare Pages ou em outro serviço de hospedagem estática. Configure `url` e `base` em `_config/generic/site.ts` antes de compilar.

Execute `npm run rawfeed -- doctor` para verificar o sitemap, as regras de robots e os links internos. Os cabeçalhos de resposta, como HSTS, são configurados no serviço de hospedagem. `npm run rawfeed -- headers` gera arquivos de cabeçalhos em `headers/` para Netlify, Cloudflare, nginx e Caddy. Use `-t` para selecionar um serviço. Copie ou inclua o arquivo gerado na configuração de hospedagem. Veja as opções em [Comandos](02-commands.md#headers).

O feed Atom usa o caminho definido por `feeds.path` em `_config/generic/site.ts`. A mesma seção `feeds` oferece feeds JSON, por idioma e por tag (`json`, `languages`, `tags`). O sitemap e o `robots.txt` são gerados no build.
