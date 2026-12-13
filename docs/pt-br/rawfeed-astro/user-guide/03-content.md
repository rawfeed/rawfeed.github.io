# Como escrever conteúdo

O projeto lê diretamente a estrutura de conteúdo do rawfeed-astro.

| Conteúdo | Arquivo ou diretório |
| --- | --- |
| Página inicial | `index.md` |
| Posts publicados | `_posts/YYYY-MM-DD-slug.md` |
| Rascunhos | `_drafts/` |
| Páginas | `_pages/` |
| Pixels | `_pixels/` |
| Dados da interface | `_config/screen/` |
| Configurações | `_config/` (consulte [Configuração](04-configuration.md)) |

Os arquivos Markdown usam metadados YAML. Os nomes dos posts precisam começar pela data. Use `published: false` para ocultar uma página. Para associar traduções, atribua o mesmo valor de `ref` nos metadados. O conteúdo dos demais idiomas fica em pastas como `_posts/pt-br/`.

O Markdown aceita blocos de código e os recursos adicionais do rawfeed-astro em `src/includes/markdown/`. Encontre exemplos em `_pages/any-page.md` e nos posts de demonstração.

### Vídeos

```liquid
{% include markdown/video title="Video" url="https://youtu.be/AaCMvEXM-HQ" %}
```

`url` aceita o endereço tal como foi copiado:

- O YouTube aceita `watch`, `youtu.be`, `shorts`, `live`, playlists, endereços de incorporação e o instante inicial `t=`. O vídeo usa o player `youtube-nocookie.com`. Vimeo e Dailymotion usam seus próprios players.
- Arquivos de vídeo (`.mp4`, `.webm`, `.ogg`, `.mov` etc.) usam o player do navegador, onde quer que estejam hospedados.
- Outras páginas exibem um player quando o host está em `services.csp['frame-src']` (`_config/integrations.ts`). Informe o endereço de incorporação do serviço. Nos demais casos, será exibido um link.

Em produção, a Content-Security-Policy em `services.csp` deve permitir o host em `frame-src` para players ou em `media-src` para arquivos de vídeo. Em idiomas com um arquivo `_config/screen/<code>/head.ts` próprio, inclua também os hosts do Vimeo e Dailymotion e a lista `media-src`.
