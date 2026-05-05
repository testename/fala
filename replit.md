# AionUI — Replit Project

## O que é este projeto

AionUI é uma interface web de chat para agentes de IA. Clonado de https://github.com/testename/vozzzzzzz e implantado no Replit com todos os 4 provedores de IA (OpenAI, Anthropic, Gemini, OpenRouter) e 4 servidores MCP funcionando via Replit AI Integrations (sem API keys próprias).

## ARQUIVOS DE SETUP (leia primeiro em sessão nova)

```
SETUP/
  DEPLOY_GUIDE.md   ← Guia técnico completo: 11 passos, bugs, comandos prontos
  COMO_USAR.md      ← Como usar o guia em sessões novas ou do zero
```

**Para reiniciar ou reimplantar:** leia `SETUP/DEPLOY_GUIDE.md`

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

SETUP/                          # Guias de setup e deploy
  DEPLOY_GUIDE.md               # Guia completo com todos os passos
  COMO_USAR.md                  # Instruções para sessões novas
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

## Bugs conhecidos (resumo — detalhes em SETUP/DEPLOY_GUIDE.md)

1. **`node` não no PATH após install** — criar symlinks em `~/.local/bin/` manualmente
2. **better-sqlite3 precisa de Python** — instalar python-3.11 ANTES de bun install
3. **`out/renderer/` não está no repo** — rodar `bun run build:renderer:web` antes de iniciar
4. **Login API 500 via curl** — normal, é proteção CSRF; usar browser para login

## Credenciais de admin

Geradas aleatoriamente a cada primeiro start, impressas nos logs do workflow.
Também salvas em: `/home/runner/workspace/ADMIN_CREDENTIALS.txt`
