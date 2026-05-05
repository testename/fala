# Como Usar os Arquivos de Setup

## Os 2 Arquivos

```
SETUP/
  DEPLOY_GUIDE.md   ← Guia técnico completo (todos os 11 passos, bugs, comandos)
  COMO_USAR.md      ← Este arquivo (como referenciar o guia em sessões novas)
```

---

## CENÁRIO 1 — Nova sessão no MESMO projeto Replit

O projeto já existe, você só abre uma nova conversa com o agente.
O servidor pode ter parado. O que fazer:

**Diga ao agente:**
> "Leia o arquivo `SETUP/DEPLOY_GUIDE.md` e reinicie o servidor AionUI."

O agente vai ler o guia e saber exatamente o que fazer.

---

## CENÁRIO 2 — Começar do ZERO em projeto Replit novo

Você criou um projeto Replit em branco e quer implantar o AionUI.

**Opção A — Clonar o repo que já tem tudo:**
1. No terminal do Replit: `git clone https://github.com/testename/vozzzzzzz .`
2. Diga ao agente: `"Leia o arquivo SETUP/DEPLOY_GUIDE.md e siga todos os passos para fazer o deploy completo do AionUI do zero."`

**Opção B — Passar o guia manualmente:**
1. Copie o conteúdo de `SETUP/DEPLOY_GUIDE.md`
2. Cole na conversa com o agente
3. Diga: `"Siga este guia exatamente para fazer o deploy do AionUI."`

---

## CENÁRIO 3 — Projeto foi deletado ou corrompido

Se o projeto inteiro foi perdido:

1. Crie um novo projeto Replit (tipo: Blank Repl)
2. Clone o repositório: `git clone https://github.com/testename/vozzzzzzz .`
3. Cole esta mensagem ao agente:

```
Leia o arquivo SETUP/DEPLOY_GUIDE.md e execute todos os 11 passos
para implantar o AionUI do zero. Preste atenção especial nos BUGS
listados no início do guia antes de começar.
```

---

## O QUE O AGENTE PRECISA SABER

Quando você mandar o agente ler o `DEPLOY_GUIDE.md`, ele vai ter todas as informações:
- Passos exatos na ordem certa
- Bugs que vão acontecer e como resolver
- Comandos prontos para copiar e executar
- Formas de verificar que cada passo funcionou
- Tempo estimado para cada etapa

---

## VERIFICAÇÃO RÁPIDA (tudo funcionando?)

Quando o AionUI está rodando 100%, os logs do workflow mostram:

```
[Replit AI] Providers ready: Replit AI · OpenAI, Replit AI · Anthropic, Replit AI · Gemini, Replit AI · OpenRouter
[Replit MCP] Servers ready: executor-mcp, workflow-mcp, multiagent-mcp, registry-mcp
🎉 AionUI Web Server Started Successfully!
Username: admin  /  Password: <gerada>
```

E este comando retorna `HTTP:200`:
```bash
curl -s -o /dev/null -w "HTTP:%{http_code}" http://localhost:80/
```
