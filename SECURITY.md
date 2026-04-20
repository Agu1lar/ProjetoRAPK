Resumo rápido — medidas adicionadas e seguras (nao quebram clientes existentes)

1) Hooks Git: pre-commit script proibindo commits de *.apk / *.aab (scripts em repo root). Execute .\\install-githooks.ps1 para ativar.
2) CI scan: gitleaks workflow (arquivo no repo root). Mover para .github/workflows/ para ativar no GitHub Actions.
3) Não alterar assinatura ou rotacionar chaves autom. Essas ações quebrariam updates.
4) Logs ngrok: start_rapk.ps1 foi melhorado para mostrar informações mais claras do túnel (nome, proto, local_addr).
5) Ferramenta para inspeção local do ngrok (ngrok_log_formatter.py) incluída; pode ser executada sem mudar o app.

A executar localmente (recomendado):
- Run: PowerShell: .\\install-githooks.ps1
- Run: python ngrok_log_formatter.py (requer python requests)
- Run gitleaks locally e analise gitleaks-report.json

Se algum segredo antigo for detectado, rotacionar imediatamente e remover histórico com bfg/git-filter-repo (coordene para evitar downtime de chave).