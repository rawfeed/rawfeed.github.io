# Implantação e hospedagem

Gere o site estático e publique o diretório de saída do Hugo. O padrão é `public/`.

```sh
npm ci
npm run rawfeed -- doctor
npm run build
```

Defina o `baseURL` de produção em `config/_default/hugo.yaml` antes de gerar o site. `doctor` verifica a URL e a base configuradas, `robots.txt`, a disponibilidade do sitemap, links locais quebrados no site gerado, valores de integração do formulário de contato, analytics e comentários. Execute-o após a geração do site para verificar os links gerados. As verificações opcionais são `--html`, `--assets`, `--seo` ou `--all`.

A geração produz um site estático, sem serviço Node em tempo de execução. Configure a hospedagem para servir `public/` na URL desejada. GitHub Pages, Netlify, Cloudflare Pages, nginx, Caddy e outras configurações de hospedagem estática podem servir a saída. Defina o comando Hugo correto e as dependências do Node no ambiente de build da hospedagem. Instale uma versão do Hugo igual ou superior a 0.172.0.

## Feeds e indexação

`robots.txt` está habilitado. O Hugo gera o sitemap. O RSS está desabilitado em `hugo.yaml`. O tema gera um feed Atom em `params.feeds.path`, cujo padrão é `/feed.xml`. As variantes opcionais de JSON, tags, idioma e conteúdo completo são controladas por `feeds.json`, `feeds.tags`, `feeds.languages` e `feeds.full_content` em `config/_default/params.yaml`.

## Cabeçalhos de resposta

Execute `npm run rawfeed -- headers` para gerar trechos em `headers/`. Netlify e Cloudflare usam `_headers`, que deve ser copiado para a raiz do diretório publicado. As saídas para nginx e Caddy devem ser incluídas na configuração do servidor ou do site. Configure os cabeçalhos na hospedagem antes de depender deles. Confira o resultado com `curl -I https://example.com/`.

O gerador define os cabeçalhos HSTS, COOP, CSP `frame-ancestors`, tipo de conteúdo, referência e permissões. O COEP não é incluído por padrão, pois pode bloquear incorporações. Após alterar os cabeçalhos de segurança, teste as integrações de vídeo de terceiros e de comentários. A CSP gerada define `frame-ancestors`. O build de produção também emite uma meta tag CSP a partir das listas de hosts do tema. Quando necessário, configure uma política CSP completa como cabeçalho de resposta na hospedagem.

## Verificações incompletas de implantação

O comando `doctor` verifica falhas comuns de configuração e saída, mas não valida as configurações de todas as hospedagens, integrações de rede nem todos os links externos. Verifique as páginas implantadas, URLs canônicas, feeds, formulários, incorporações e o console do navegador na hospedagem de destino. Não há documentação de fluxo de trabalho de implantação em CI como parte das ferramentas Hugo implementadas.
