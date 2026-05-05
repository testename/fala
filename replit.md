# AionUI — Replit Project

## O que é este projeto

AionUI é uma interface web de chat para agentes de IA. Clonado de https://github.com/testename/vozzzzzzz e implantado no Replit com todos os 4 provedores de IA (OpenAI, Anthropic, Gemini, OpenRouter) e 4 servidores MCP funcionando via Replit AI Integrations (sem API keys próprias).

## Arquitetura

```
aionui/                         # App principal (Bun/Node server)
  dist-server/server.mjs        # Servidor compilado (41MB bundle)
  out/renderer/                 # Frontend React pré-compilado
  bin/aionrs                    # AI agent runner (JavaScript)
  mcp-servers/                  # executor, workflow, multiagent, registry
  start-dev.sh                  # Script de inicialização (porta 3000)
  node_modules/                 # Dependências Bun

artifacts/aionui-app/           # Artifact Replit
  .replit-artifact/artifact.toml  # Config: serve na porta 3000 via /
```

## Stack

- **Runtime:** Bun 1.3 (servidor), Python 3.11 (compilação de nativos), Node.js 20 (tooling)
- **Banco:** SQLite via better-sqlite3 (nativo compilado)
- **AI:** Replit AI Integrations (créditos Replit — sem API keys)
- **MCP Tools:** executor-mcp, workflow-mcp, multiagent-mcp, registry-mcp (15 ferramentas)
- **Porta:** 3000 (mapeada para 80 pelo proxy Replit)

## Como iniciar

O workflow "Start application" roda automaticamente. Comando:
```bash
bash /home/runner/workspace/aionui/start-dev.sh
```

## Variáveis de ambiente (AI Integrations)

Todas configuradas via Replit AI Integrations (setupReplitAIIntegrations):
```
AI_INTEGRATIONS_OPENAI_BASE_URL / AI_INTEGRATIONS_OPENAI_API_KEY
AI_INTEGRATIONS_ANTHROPIC_BASE_URL / AI_INTEGRATIONS_ANTHROPIC_API_KEY
AI_INTEGRATIONS_GEMINI_BASE_URL / AI_INTEGRATIONS_GEMINI_API_KEY
AI_INTEGRATIONS_OPENROUTER_BASE_URL / AI_INTEGRATIONS_OPENROUTER_API_KEY
```

## Bugs conhecidos e soluções

1. **Login API 500 via curl**: O endpoint `/api/auth/login` retorna 500 quando chamado via curl direto. Login funciona normalmente pelo navegador. Não tentar corrigir.

2. **`node` não no PATH após install**: O módulo nodejs-20 não adiciona node ao PATH automaticamente. Sempre criar symlinks manualmente em `~/.local/bin/` antes de qualquer operação que precise de node.

3. **better-sqlite3 requer Python**: Python 3.11 deve estar instalado ANTES de `bun install`. Ordem importa.

## Para re-implantar em sessão nova

Ver skill em `.local/skills/aionui-deploy/SKILL.md`. Contém todos os passos exatos, bugs documentados, e comandos de verificação para uma implantação em uma única tentativa.

## Credenciais de admin

Geradas aleatoriamente a cada primeiro start e impressas nos logs do workflow.
Ver também: `/home/runner/workspace/ADMIN_CREDENTIALS.txt`
