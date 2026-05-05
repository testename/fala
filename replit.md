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

## Credenciais de admin

Salvas em: `/home/runner/workspace/ADMIN_CREDENTIALS.txt`
- Username: `admin`
- Password atual: `1Aj55VxNvvNb` (última atualização: 2026-05-05)

Para resetar a senha:
```bash
cd /home/runner/workspace/aionui && bun dist-server/server.mjs --resetpass admin
```

## Features de Voz (implementadas e testadas)

### Bug corrigido (tela branca no /conversation)
**Causa:** 2 bugs críticos em `AionrsSendBox.tsx`:
1. `import { emitter }` duplicado (linha 34 e 41) — causava crash do módulo
2. `const isBusy = running` declarado depois do `useEffect` que o usava na dependency array → `ReferenceError` TDZ

**Correção aplicada:**
- Removido import duplicado (linha 41)
- `const isBusy = running` movido para linha 176 (antes dos hooks que o referenciam)
- Build refeito: `bun run build:renderer:web` — 69s, 0 erros

### VAD — Voice Activity Detection
- Detecta silêncio automaticamente usando Web Audio API (AnalyserNode)
- Para a gravação após 1,5s de silêncio após fala detectada (RMS < 0,02)
- Ativado em: Settings → Tools → "Voice Activity Detection (VAD)"
- Sem bibliotecas externas — usa infraestrutura já existente no `useSpeechInput.ts`

### Modo Contínuo
- Após o TTS terminar de falar, o microfone reinicia automaticamente
- Ciclo: fala → IA responde → TTS lê resposta → mic liga → fala novamente
- Requer TTS habilitado para funcionar
- Ativado em: Settings → Tools → "Continuous voice mode"
- Implementado via emitter `speech.autostart` em `AionrsSendBox.tsx`

### VoiceStatusBar
- Barra de pills acima do sendbox mostrando o estado de cada feature de voz
- Aparece quando qualquer feature está ativa: TTS | VAD | 🔄 Contínuo | ⚡ Auto-envio
- Clique em qualquer pill para ligar/desligar instantaneamente (sem abrir Settings)

### Controle por chat/voz (linha direta)

| Comando | Ação |
|---------|------|
| `/vad on` / `/vad off` | Liga/desliga VAD |
| `/tts on` / `/tts off` | Liga/desliga TTS |
| `/voice on` / `/voice off` | Liga/desliga Modo Contínuo |
| `/continuo on` / `/continuo off` | Idem em português |
| `/autosend on` / `/autosend off` | Liga/desliga Auto-envio |
| `/listen` / `/escutar` | Ativa o microfone imediatamente |

### Arquivos modificados para features de voz

```
src/common/types/speech.ts                          ← +vadEnabled, +continuousMode
src/renderer/utils/emitter.ts                       ← +speech.autostart event
src/renderer/hooks/system/useSpeechInput.ts         ← VAD logic (AnalyserNode + silêncio)
src/renderer/components/chat/SpeechInputButton.tsx  ← +vadEnabled state + autostart listener
src/renderer/components/settings/.../ToolsModalContent.tsx ← +VAD toggle + Contínuo toggle
src/renderer/pages/conversation/platforms/aionrs/AionrsSendBox.tsx
  ← VoiceStatusBar, continuousMode, handleVoiceFeatureToggle, voice commands
  ← BUGS CRÍTICOS CORRIGIDOS: duplicate import + isBusy TDZ
```

**Rebuild necessário após mudanças no source:**
```bash
cd /home/runner/workspace/aionui && bun run build:renderer:web
```

## Resultados dos testes reais (2026-05-05)

| # | Teste | Resultado |
|---|-------|-----------|
| 1 | Servidor HTTP 200 | ✓ PASSOU |
| 2 | Login admin/senha via API real | ✓ PASSOU |
| 3 | GET /api/auth/user com JWT | ✓ PASSOU |
| 4 | 4 Provedores AI (bridge) | ✓ PASSOU |
| 5 | Source bugs corrigidos (emitter=1, isBusy ordem) | ✓ PASSOU |
| 6 | Bundle AionrsChat 16175 bytes válido | ✓ PASSOU |
| 7 | SpeechToTextConfig com vadEnabled/continuousMode | ✓ PASSOU |
| 8 | emitter 'speech.autostart' registrado | ✓ PASSOU |

## Bugs conhecidos (resumo — detalhes em SETUP/DEPLOY_GUIDE.md)

1. **`node` não no PATH após install** — criar symlinks em `~/.local/bin/` manualmente
2. **better-sqlite3 precisa de Python** — instalar python-3.11 ANTES de bun install
3. **`out/renderer/` não está no repo** — rodar `bun run build:renderer:web` antes de iniciar
4. **Login API 500 via curl sem CSRF** — usar GET /login para obter X-CSRF-Token header, depois POST /login
5. ~~**Tela branca no /conversation**~~ — CORRIGIDO (2026-05-05)
