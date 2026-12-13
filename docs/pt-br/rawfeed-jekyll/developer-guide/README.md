# Guia de desenvolvimento

Este guia é para quem modifica o rawfeed-jekyll: o tema (layouts, includes, Sass, JavaScript e arquivos de dados), a gem `rawfeed` (a CLI e os plugins Jekyll) ou esta documentação. Se você quer criar um site, comece pelo [guia do usuário](../user-guide/README.md).

## Páginas

- [Ambiente de desenvolvimento](01-environment.md): Ruby, Bundler, `RAWFEED_DEV_PATH`, Docker e Dev Containers.
- [Executar o tema localmente](02-running-the-theme.md): rode o repositório como um site e teste com o starter.
- [Testes](03-testing.md): RSpec, efeitos conhecidos da suíte e como reproduzir o CI localmente.
- [Estrutura do projeto](04-project-structure.md): código Ruby, modelos, assets e empacotamento da gem.
- [Como escrever a documentação](05-documentation.md): convenções e publicação.
- [Lançamentos](06-release.md): versões, changelog e o job de release no CI.

## Início rápido

Clone o repositório, aponte o Bundler para a cópia local e execute o site e os testes:

```sh
git clone https://github.com/rawfeed/rawfeed-jekyll.git
cd rawfeed-jekyll
export RAWFEED_DEV_PATH="$PWD"
bundle install
bundle exec rawfeed serve
bundle exec rspec
```

`RAWFEED_DEV_PATH` faz o `Gemfile` carregar a gem `rawfeed` da sua cópia local. Defina a variável em cada terminal onde executar o `bundle` ou use direnv conforme o [guia de ambiente](01-environment.md#direnv).

`bundle exec rspec` pode alterar `_config.yml` e `Gemfile.lock`. Verifique `git status` depois dos testes. Veja os [efeitos conhecidos](03-testing.md#known-side-effects).
