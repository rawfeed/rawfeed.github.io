# Criação de conteúdo

O conteúdo fica em `src/`. Os arquivos Markdown usam front matter YAML. O campo `layout` seleciona a visualização da página; os exemplos incluídos em cada pasta mostram os campos e convenções atuais.

| Conteúdo | Localização |
| --- | --- |
| Página inicial | `src/index.md` |
| Índices do blog e de tags | `src/blog/` |
| Publicações | `src/posts/` |
| Rascunhos de publicações | `src/drafts/` |
| Páginas comuns | `src/pages/` |
| Fotos / pixels | `src/photos/` |
| Índice de pixels | `src/pixels/` |
| Arquivos públicos | `src/pub/` |
| Textos da interface | `src/_data/screen/` |

Os nomes de arquivos de publicações, rascunhos e fotos começam com `YYYY-MM-DD-`. Os rascunhos são incluídos ao servir o site de desenvolvimento e excluídos da compilação de produção. Defina `published: false` no front matter para ocultar um item de conteúdo. `create:draft`, `create:page` e `create:pixel` geram arquivos iniciais; `post:draft` move um rascunho selecionado para `src/posts/`.

Uma página comum em `src/pages/` aparece no menu principal do idioma quando `in_menu: true` e a página está publicada. `create:page` define `in_menu: true`, mas inicia com `published: false`; publique a página para exibi-la no menu.

Use `ref` para associar cópias traduzidas. O conteúdo e os dados de tela dos idiomas secundários ficam em subdiretórios com o código do idioma, como `src/posts/pt-br/` e `src/_data/screen/pt-br/`. O idioma padrão e os idiomas secundários disponíveis são configurados, respectivamente, em `src/_data/language.yaml` e `src/_data/state.json`.

## Recursos auxiliares de Markdown

O tema oferece suporte a Liquid no conteúdo Markdown e fornece recursos auxiliares em `src/_includes/markdown/`. Por exemplo:

```liquid
{% include markdown/video title="Video" url="https://youtu.be/AaCMvEXM-HQ" %}
```

Consulte as páginas e publicações de exemplo para ver exemplos de blocos de código, alertas, imagens, gráficos, detalhes, abas, links sociais e incorporações de vídeo. Um reprodutor de vídeo pode exigir o host correspondente nas configurações da Política de Segurança de Conteúdo; consulte [Configuração](04-configuration.md).
