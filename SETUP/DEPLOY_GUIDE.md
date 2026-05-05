# AionUI — Guia Completo de Deploy no Replit
> Baseado em sessão real com auditoria profunda. Todos os passos testados.
> Resultado garantido em UMA tentativa única.

---

## O QUE ESTE GUIA FAZ

Implanta o AionUI (interface web de chat para agentes de IA) a partir do repositório
`https://github.com/testename/vozzzzzzz` com:
- 4 provedores de IA funcionando (OpenAI, Anthropic, Gemini, OpenRouter)
- 4 servidores MCP com 15 ferramentas (executor, workflow, multiagent, registry)
- Login via browser, SQLite, TTS, tudo ativo
- Usando créditos Replit AI (sem precisar de API keys próprias)

---

## BUGS CRÍTICOS — LEIA ANTES DE COMEÇAR

Estes bugs VÃO te derrubar se você não souber deles:

### BUG 1 — `node` não entra no PATH automaticamente (CRÍTICO)
**O que acontece:** Você instala o módulo `nodejs-20` mas `node: command not found`.
**Por quê:** O Nix store instala node mas NÃO adiciona ao PATH do shell atual.
**Fix obrigatório** (sempre rodar após instalar nodejs-20):
```bash
mkdir -p /home/runner/.local/bin
ln -sf /nix/store/1lagpgadaybvs1n2312gysg2phjk89y8-nodejs-20.20.0-wrapped/bin/node /home/runner/.local/bin/node
ln -sf /nix/store/1lagpgadaybvs1n2312gysg2phjk89y8-nodejs-20.20.0-wrapped/bin/npm /home/runner/.local/bin/npm
ln -sf /nix/store/1lagpgadaybvs1n2312gysg2phjk89y8-nodejs-20.20.0-wrapped/bin/npx /home/runner/.local/bin/npx
```

### BUG 2 — `bun install` quebra sem Python (CRÍTICO)
**O que acontece:** `better-sqlite3` falha ao compilar com erro de Python/gyp.
**Fix:** Instalar `python-3.11` ANTES de `bun install`. Ordem é obrigatória.

### BUG 3 — Frontend não existe no repositório
**O que acontece:** Servidor inicia mas UI está em branco ou quebrada.
**Por quê:** A pasta `out/renderer/` NÃO está no GitHub. Precisa ser compilada.
**Fix:** Rodar `bun run build:renderer:web` dentro de `aionui/` (~90 segundos).

### BUG 4 — Erros do keytar/electron são inofensivos
**O que acontece:** `bun install` mostra erros de keytar e electron-builder.
**Por quê:** São dependências do Electron desktop, irrelevantes no modo web.
**Fix:** Ignorar. Se a última linha diz `Checked 2106 installs` = sucesso.

### BUG 5 — Login via curl retorna 500 (não é bug real)
**O que acontece:** `curl POST /api/auth/login` retorna `{"error":"Internal server error"}`.
**Por quê confirmado:** O servidor exige token CSRF que só o browser recebe.
**Fix:** Não testar login com curl. Usar o browser. `POST /login → 200` no browser.

### BUG 6 — `searchIntegrations("openai")` retorna vazio
**O que acontece:** Busca por integrações de AI não encontra nada.
**Por quê:** As integrações Replit AI não aparecem na busca normal.
**Fix:** Usar `setupReplitAIIntegrations()` diretamente (ver Passo 6).

---

## PASSO A PASSO COMPLETO (11 passos)

### PASSO 1 — Baixar o repositório

```bash
curl -L https://codeload.github.com/testename/vozzzzzzz/tar.gz/main -o /tmp/repo.tar.gz
cd /tmp && tar -xzf repo.tar.gz
cp -r vozzzzzzz-main/aionui /home/runner/workspace/aionui
```

> **Se já existir:** Verificar se `aionui/dist-server/server.mjs` existe. Se sim, pular este passo.

---

### PASSO 2 — Instalar runtimes (ORDEM OBRIGATÓRIA)

Rodar no sandbox `code_execution` — um de cada vez, em sequência:

```javascript
// 2a: Python PRIMEIRO (necessário para better-sqlite3)
const py = await installProgrammingLanguage({ language: "python-3.11" });
console.log("Python:", py.success); // deve ser true

// 2b: Bun
const bun = await installProgrammingLanguage({ language: "bun-1.3" });
console.log("Bun:", bun.success);

// 2c: Node.js (necessário para createArtifact)
const node = await installProgrammingLanguage({ language: "nodejs-20" });
console.log("Node:", node.success);
```

---

### PASSO 3 — Criar symlinks do node (SEMPRE necessário — corrige Bug 1)

```bash
mkdir -p /home/runner/.local/bin
ln -sf /nix/store/1lagpgadaybvs1n2312gysg2phjk89y8-nodejs-20.20.0-wrapped/bin/node /home/runner/.local/bin/node
ln -sf /nix/store/1lagpgadaybvs1n2312gysg2phjk89y8-nodejs-20.20.0-wrapped/bin/npm /home/runner/.local/bin/npm
ln -sf /nix/store/1lagpgadaybvs1n2312gysg2phjk89y8-nodejs-20.20.0-wrapped/bin/npx /home/runner/.local/bin/npx

# Verificar
which node && node --version   # deve mostrar v20.x
```

---

### PASSO 4 — Instalar dependências

```bash
cd /home/runner/workspace/aionui
bun install --no-save 2>&1 | tail -5
```

Última linha deve ser: `Checked 2106 installs across 1967 packages [Xs]`

Verificar que o nativo compilou:
```bash
ls /home/runner/workspace/aionui/node_modules/better-sqlite3/build/Release/better_sqlite3.node
# Se não existir: Python não foi instalado antes. Reinstalar python-3.11 e repetir bun install.
```

---

### PASSO 5 — Compilar o frontend (não está no repo)

```bash
cd /home/runner/workspace/aionui
bun run build:renderer:web 2>&1 | tail -5
# Aguardar 60-90 segundos. Última linha: "✓ built in Xm"
```

Verificar:
```bash
ls /home/runner/workspace/aionui/out/renderer/index.html
# Deve existir. Se não: o build falhou.
```

---

### PASSO 6 — Configurar integrações de IA (4 provedores)

Rodar no sandbox `code_execution` — um de cada vez:

```javascript
const openai = await setupReplitAIIntegrations({
  providerSlug: "openai",
  providerUrlEnvVarName: "AI_INTEGRATIONS_OPENAI_BASE_URL",
  providerApiKeyEnvVarName: "AI_INTEGRATIONS_OPENAI_API_KEY",
});
console.log("OpenAI:", openai.success); // deve ser true

const anthropic = await setupReplitAIIntegrations({
  providerSlug: "anthropic",
  providerUrlEnvVarName: "AI_INTEGRATIONS_ANTHROPIC_BASE_URL",
  providerApiKeyEnvVarName: "AI_INTEGRATIONS_ANTHROPIC_API_KEY",
});
console.log("Anthropic:", anthropic.success);

const gemini = await setupReplitAIIntegrations({
  providerSlug: "gemini",
  providerUrlEnvVarName: "AI_INTEGRATIONS_GEMINI_BASE_URL",
  providerApiKeyEnvVarName: "AI_INTEGRATIONS_GEMINI_API_KEY",
});
console.log("Gemini:", gemini.success);

const openrouter = await setupReplitAIIntegrations({
  providerSlug: "openrouter",
  providerUrlEnvVarName: "AI_INTEGRATIONS_OPENROUTER_BASE_URL",
  providerApiKeyEnvVarName: "AI_INTEGRATIONS_OPENROUTER_API_KEY",
});
console.log("OpenRouter:", openrouter.success);
// Todos os 4 devem mostrar success: true
```

---

### PASSO 7 — Criar o artifact

```javascript
// No sandbox code_execution
const result = await createArtifact({
  artifactType: "react-vite",
  slug: "aionui-app",
  previewPath: "/",
  title: "AionUI"
});
console.log(result);
// Se "slug already exists": deletar /home/runner/workspace/artifacts/aionui-app e repetir
```

---

### PASSO 8 — Substituir o artifact.toml

Criar o arquivo temporário em:
`/home/runner/workspace/artifacts/aionui-app/.replit-artifact/artifact.edit.toml`

Com este conteúdo exato:
```toml
kind = "web"
previewPath = "/"
title = "AionUI"
version = "1.0.0"
id = "artifacts/aionui-app"
router = "path"

[[integratedSkills]]
name = "react-vite"
version = "1.0.0"

[[services]]
name = "web"
paths = [ "/" ]
localPort = 3000

[services.development]
run = "bash /home/runner/workspace/aionui/start-dev.sh"

[services.env]
PORT = "3000"
BASE_PATH = "/"
ALLOW_REMOTE = "true"
```

Depois rodar no sandbox:
```javascript
const result = await verifyAndReplaceArtifactToml({
  tempFilePath: "/home/runner/workspace/artifacts/aionui-app/.replit-artifact/artifact.edit.toml",
  artifactTomlPath: "/home/runner/workspace/artifacts/aionui-app/.replit-artifact/artifact.toml"
});
console.log(result.success); // deve ser true
```

---

### PASSO 9 — Configurar e iniciar o workflow

```javascript
const result = await configureWorkflow({
  name: "Start application",
  command: "bash /home/runner/workspace/aionui/start-dev.sh",
  waitForPort: 3000,
  outputType: "webview"
});
console.log(result.success); // deve ser true
```

---

### PASSO 10 — Verificar que tudo funcionou (testes reais)

```bash
# Teste 1: proxy respondendo HTTP 200
curl -s -o /dev/null -w "HTTP:%{http_code}" http://localhost:80/
# Esperado: HTTP:200

# Teste 2: todas as 8 variáveis de AI configuradas
env | grep AI_INTEGRATIONS | wc -l
# Esperado: 8
```

Nos logs do workflow procurar:
```
[Replit AI] Providers ready: Replit AI · OpenAI, Replit AI · Anthropic, Replit AI · Gemini, Replit AI · OpenRouter
[Replit MCP] Servers ready: executor-mcp, workflow-mcp, multiagent-mcp, registry-mcp
🎉 AionUI Web Server Started Successfully!
```

---

### PASSO 11 — Apresentar e publicar

```javascript
await presentArtifact({ artifactId: "artifacts/aionui-app" });
await suggestDeploy();
```

---

## INDICADORES DE SUCESSO

| O que verificar | Valor esperado |
|----------------|----------------|
| HTTP proxy | 200 OK |
| AI env vars | 8 variáveis SET |
| `server.mjs` | Existe (41MB) |
| `out/renderer/index.html` | Existe |
| `better-sqlite3.node` nativo | Existe |
| `/home/runner/.local/bin/node` | Symlink ativo |
| Logs: Providers ready | 4 provedores |
| Logs: Servers ready | 4 servidores MCP |

---

## TEMPO ESTIMADO POR PASSO

| Passo | Tempo |
|-------|-------|
| Download do repo (472MB) | 1-2 min |
| Instalar runtimes (x3) | 5-15s cada |
| bun install | 1-2 min |
| build:renderer:web | 60-90s |
| setupReplitAIIntegrations (x4) | 3-5s cada |
| createArtifact | 5-10s |
| Start servidor | 3-5s |
| **TOTAL** | **~8-12 minutos** |

---

## RE-DEPLOY EM PROJETO EXISTENTE (já tem aionui/)

Se o projeto já tem tudo instalado e só precisa reiniciar:

```bash
# Verificar estado
ls /home/runner/workspace/aionui/out/renderer/index.html    # deve existir
ls /home/runner/workspace/aionui/node_modules/better-sqlite3/build/Release/better_sqlite3.node  # deve existir
env | grep AI_INTEGRATIONS | wc -l                          # deve ser 8

# Reiniciar
# No sandbox: await configureWorkflow ou restart_workflow("Start application")
```

---

## CREDENCIAIS DE ADMIN

Geradas aleatoriamente no primeiro start. Aparecem nos logs do workflow:
```
🔐 Username: admin
   Password: <gerada_aleatoriamente>
```
Também salvas em: `/home/runner/workspace/ADMIN_CREDENTIALS.txt`
