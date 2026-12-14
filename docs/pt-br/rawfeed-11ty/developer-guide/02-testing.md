# Testes

Execute o comando de teste do projeto na raiz do repositório:

```sh
npm test
```

O script npm compila o site e depois executa o executor de testes do Node em `tests/`. Os testes incluem o site gerado e o comportamento dos comandos. As verificações no navegador usam Playwright Core e podem exigir um executável Chromium ou Chrome instalado; consulte os arquivos de teste para ver a configuração e a cobertura específicas.

Para alterações de renderização, inspecione no `_site/` as páginas geradas relevantes, incluindo rotas localizadas quando forem afetadas. Para alterações na CLI, exercite o comando correspondente em um site temporário ou descartável para evitar mudanças acidentais no conteúdo de exemplo e nas configurações.
