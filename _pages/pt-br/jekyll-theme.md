---
layout: page
category: product
title: rawfeed-jekyll
repo_name: "`rawfeed-jekyll`"
description: Um tema Jekyll puro para minimalistas
src_url: https://github.com/rawfeed/rawfeed-jekyll
badge:
  url: https://badge.fury.io/rb/rawfeed
  img-src: https://badge.fury.io/rb/rawfeed.svg?icon=si%3Arubygems
  alt: Gem Version
  height: 18
btn:
  docs:
    title: Documentação
    url: "/rawfeed-jekyll/docs/"
permalink: "/pt-br/rawfeed-jekyll/"
lang: pt-BR
---

# Início rápido

## Instalação em uma linha (recomendada)

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-jekyll.sh)"
```

<small>Você pode ver o script de instalação [AQUI](https://raw.githubusercontent.com/rawfeed/rawfeed.github.io/refs/heads/main/install/rawfeed-jekyll.sh)</small>

O script pergunta se você quer executar o site localmente ou com Docker, e qual será o nome da pasta do site. Ele verifica os pré-requisitos, cria o site e instala as dependências.

Depois, abra [http://localhost:4000](http://localhost:4000) no navegador.

Para conferir os requisitos, a instalação manual (local ou com Docker) e as outras opções, leia o
[guia de instalação](/rawfeed-jekyll/docs/user-guide/installation/).

# Documentação

A documentação completa está na pasta [`docs/`](https://github.com/rawfeed/rawfeed-jekyll/tree/main/docs) do
repositório. Ela está publicada aqui, para que você possa consultá-la sem sair do site:

- [Instalação](/rawfeed-jekyll/docs/user-guide/installation/): requisitos, instaladores e primeira execução
- [Linha de comando (CLI)](/rawfeed-jekyll/docs/user-guide/cli/): todos os comandos `rawfeed` e `npm run`
- [Configuração](/rawfeed-jekyll/docs/user-guide/configuration/): `_config.yml` e `_data/`
- [Como escrever conteúdo](/rawfeed-jekyll/docs/user-guide/writing-content/): posts, rascunhos, páginas e pixels
- [Blog](/rawfeed-jekyll/docs/user-guide/blog/), [Aparência](/rawfeed-jekyll/docs/user-guide/appearance/),
  [Formulário de contato](/rawfeed-jekyll/docs/user-guide/contact-form/), [Currículo e doações](/rawfeed-jekyll/docs/user-guide/resume-and-donate/)
- [Publicação](/rawfeed-jekyll/docs/user-guide/deployment/) e [Solução de problemas](/rawfeed-jekyll/docs/user-guide/troubleshooting/)
- Para quem contribui: o [guia do desenvolvedor](/rawfeed-jekyll/docs/developer-guide/), que aborda o ambiente,
  a execução do tema a partir do próprio repositório e os testes

# Recursos

- Instalação com um comando via gem do Ruby;
- Um emulador de terminal na página inicial, com comandos interativos;
- CLI completo (`rawfeed`) para gerenciar posts, páginas, pixels e configurações do site;
- Sumário flutuante inteligente nos posts;
- Mudança de tema: claro/escuro;
- Gráficos nos posts com Chart.js;
- Markdown estilizado;
- Avatar com animação de giro e prévia em modal para cada tema (claro/escuro);
- Ative ou desative o weblog com um comando;
- Página inicial com seção sobre ou blog — você decide com um comando;
- Busca rápida no weblog por palavra-chave (com Fuse.js);
- Paginação do weblog (com `jekyll-paginate-v2`);
- Incorporação de vídeos do YouTube nos posts;
- Links para redes sociais na página inicial ou via comando de terminal;
- Feed no weblog;
- Site otimizado para SEO;
- Site inteiro minificado durante a compilação: HTML, imagens, CSS e JavaScript;
- Página de manutenção;
- Comentários em posts do blog com Giscus ou Disqus (somente no modo de produção);
- Google Analytics (somente no modo de produção);
- Página de pixels (galeria de imagens);
- Página de currículo com suporte à impressão;
- Página de doações com códigos QR;
- Página de contato com Google Apps Script e proteção contra spam (Google Cloud Fraud Defense ou Cloudflare Turnstile);
- Faça backup de todo o site com um comando;
- e muito mais [aqui](#vendors)

# Fornecedores

[ Tecnologias e serviços utilizados ]

Este tema [Jekyll](https://jekyllrb.com){:target="_blank"} foi desenvolvido com os serviços e as tecnologias a seguir, a quem agradecemos pelo trabalho e pela disponibilidade:

| Fornecedor | Link | Uso no tema |
| -------- | ------- | ------- |
| **Bootstrap 5** | [https://getbootstrap.com](https://getbootstrap.com/){:target="_blank"} | Framework para design responsivo e componentes básicos |
| **Font Awesome** | [https://fontawesome.com](https://fontawesome.com/){:target="_blank"} | Fornecimento de ícones vetoriais |
| **Google Fonts** | [https://fonts.google.com](https://fonts.google.com/){:target="_blank"} | Estilo e aparência dos textos (fontes personalizadas) |
| **Google Apps Script** | [https://developers.google.com/apps-script](https://developers.google.com/apps-script){:target="_blank"} | Envio de e-mails e processamento do formulário (página de contato). |
| **Google Cloud Fraud Defense** | [https://cloud.google.com/security/products/recaptcha](https://cloud.google.com/security/products/recaptcha){:target="_blank"} | Proteção do formulário contra spam (página de contato, opcional). |
| **Cloudflare Turnstile** | [https://www.cloudflare.com/products/turnstile/](https://www.cloudflare.com/products/turnstile/){:target="_blank"} | Proteção do formulário contra spam (página de contato, opcional). |
| **Giscus** | [https://giscus.app](https://giscus.app/){:target="_blank"} | *Opção de sistema de comentários baseado no GitHub Discussions* |
| **Disqus** | [https://disqus.com](https://disqus.com/){:target="_blank"} | *Opção de sistema de comentários* |

## Doações

Clique na imagem abaixo para acessar os formulários de doação:

<div class="donate">
  <a class="not_arrow_blank" href="https://williamcanin.github.io/donate/" target="_blank">
    <img width="160" height="100" src="https://raw.githubusercontent.com/williamcanin/donations/main/svg/donate/donate-hand.svg" alt="Donations"/>
  </a>
</div>

# Registro de alterações

Veja [aqui](/rawfeed-jekyll/changelog/) todas as alterações de versão

# Licença

O tema está disponível como código aberto sob os termos [desta licença](/rawfeed-jekyll/license/).
