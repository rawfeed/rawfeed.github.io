# Comandos

Execute os comandos do projeto no diretório do site. A forma geral é `npm run rawfeed -- <command> [options]`. O comando `ai` aceita argumentos sem `--`; por exemplo, `npm run rawfeed ai status`.

Execute `npm run rawfeed` para exibir a ajuda dos comandos. Use `npm run rawfeed -- help <command>` ou acrescente `--help` a um comando para ver suas opções. `serve`, `build`, `preview` e `eleventy` repassam as opções do Eleventy quando compatível.

## Desenvolvimento e manutenção

| Comando | Finalidade |
| --- | --- |
| `install` | Instala as dependências npm |
| `serve` | Compila e serve o site de desenvolvimento na porta 4321 |
| `build` | Gera e minifica o site de produção |
| `preview` | Serve a saída existente em `_site/` |
| `eleventy [options]` | Executa o Eleventy diretamente; `eleventy stop` interrompe os servidores deste projeto |
| `test` | Compila o site e executa os testes do Node |
| `new [path] [--force]` | Copia o site para um novo diretório (padrão `my-site`) |
| `doctor [path]` | Verifica as configurações do site e os links gerados |
| `headers [options]` | Gera a configuração de cabeçalhos de segurança do host |
| `minify` | Minifica `_site/` e cria variantes de imagem otimizadas |
| `backup [options]` | Cria um backup ZIP |
| `clean --cache`, `clean --all` | Remove a saída gerada e os caches |
| `clean:cache`, `clean:all` | Formas abreviadas das operações de limpeza |
| `version` | Exibe a versão da CLI |

`build` aceita opções de saída do Eleventy; a CLI também oferece suporte a `--destination <dir>`. O diretório de destino padrão é `_site/`.

`new` copia o projeto para outro diretório; instale as dependências nessa cópia antes de usá-la. `backup` requer o executável `zip`. `headers` oferece suporte aos destinos Netlify/Cloudflare, nginx e Caddy; consulte a ajuda do comando para ver as opções disponíveis.

## Conteúdo e seções

| Comando | Finalidade |
| --- | --- |
| `create:draft`, `create:page`, `create:pixel` | Cria conteúdo de forma interativa |
| `post:draft` | Move um rascunho para o diretório de publicações |
| `post:list` | Lista publicações; aceita `--tag`, `--date` e `--lang` |
| `restore:contact`, `restore:donate`, `restore:licenses`, `restore:resume` | Cria uma página de exemplo não publicada |
| `home:about`, `home:blog` | Seleciona a página inicial Sobre ou Blog |
| `blog:enable`, `blog:disable` | Ativa ou desativa o blog |
| `pixels:enable`, `pixels:disable` | Ativa ou desativa a seção de fotos |

Os comandos de criação aceitam `--lang <code>` e `--ref <ref>`; `-y` pula a confirmação de substituição. Defina `date=YYYY-MM-DD` antes de um comando de criação para escolher a data do nome do arquivo.

## Idiomas e tradução

`lang:add <code>` prepara o conteúdo e os dados de interface de um idioma. `lang:rm <code>` o remove após confirmação; passe `-y` para pular a pergunta.

Os comandos de tradução são `translate`, `blog:translate`, `page:translate`, `pixel:translate` e `config:translate`. Eles aceitam `--lang`, `--agent` (`claude`, `codex` ou `opencode`), `--model`, `--effort`, `--ignore`, `--update`, `--dry-run` e `--yes`. `translate` também aceita `--only posts,pages,pixels,data` e `--install-skill`. Use `npm run rawfeed ai status` para consultar os agentes disponíveis localmente. A tradução por IA requer que o agente selecionado esteja instalado e autenticado.

Exemplos:

```sh
npm run rawfeed ai status
npm run rawfeed -- blog:translate --lang pt-br --dry-run
npm run rawfeed -- translate --agent codex --only posts,pages
```
