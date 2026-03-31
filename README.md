# AI Orchestrator — Plugin para Claude Code

> **Claude** lidera · **Codex** ejecuta · **Gemini** audita y construye UI
>
> Un plugin de Claude Code reutilizable en cualquier proyecto. Sin APIs pagas.
> Todo funciona con tus suscripciones actuales.

---

## Qué hace este sistema

Permite que tres IAs trabajen en conjunto sobre cualquier proyecto de código,
sin perder contexto entre sesiones, con roles claramente separados:

| IA | Rol | Herramienta |
|---|---|---|
| **Claude** | Líder, planificador, orquestador | Claude Code (VS Code) |
| **Codex** | Ejecutor — implementa lo que Claude define | Codex CLI (OpenAI) |
| **Gemini** | Auditor de código + especialista UI/frontend | Gemini CLI (cuenta Google) |

La memoria compartida vive en archivos de Git, no en chats. Cada sesión
arranca con contexto fresco leyendo los archivos versionados.

---

## Requisitos

Antes de instalar, verifica que tienes:

```bash
# 1. Claude Code
claude --version          # debe ser >= 1.0.33

# 2. Gemini CLI (tu cuenta Google — sin API key)
gemini --version          # debe estar instalado y autenticado

# 3. Git
git --version

# 4. Python 3
python3 --version         # o python en Windows

# 5. Codex CLI (si vas a usarlo como ejecutor)
codex --version
```

Si Gemini CLI no está instalado:
```bash
npm install -g @google/gemini-cli
gemini auth login         # autenticar con tu cuenta Google
```

---

## Instalación del plugin (una sola vez)

El plugin vive en su propio directorio. Puedes clonarlo donde quieras y
referenciarlo desde cualquier proyecto.

### Opción A: Clonarlo en una carpeta global (recomendado)

```bash
# Windows — elige una carpeta permanente, por ejemplo:
cd C:/Users/TU_USUARIO/tools
git clone https://github.com/RedParadiseVIP/ai-orchestrator.git

# Mac / Linux
cd ~/tools
git clone https://github.com/RedParadiseVIP/ai-orchestrator.git
```

El plugin está en `ai-orchestrator/ai-orchestrator-plugin/`.

### Opción B: Clonarlo dentro del proyecto actual

```bash
# En la raíz de tu proyecto:
git clone https://github.com/RedParadiseVIP/ai-orchestrator.git _orchestrator
# El plugin queda en: _orchestrator/ai-orchestrator-plugin/
```

---

## Agregar a un proyecto nuevo (paso a paso)

Haz esto **una sola vez por proyecto** para inicializar la memoria operativa.

### Paso 1 — Crea la estructura de memoria

```bash
# En la raíz de tu proyecto:
mkdir -p docs/ai-memory/_inbox/gemini
mkdir -p docs/ai-memory/_inbox/codex
mkdir -p docs/ai-memory/_handoffs/TEMPLATE
mkdir -p scripts/ai
```

### Paso 2 — Copia los scripts de orquestación

```bash
# Desde el repo clonado (ajusta la ruta):
PLUGIN_REPO="C:/Users/TU_USUARIO/tools/ai-orchestrator"

cp "$PLUGIN_REPO/scripts/ai/"*.sh  scripts/ai/
cp "$PLUGIN_REPO/scripts/ai/"*.py  scripts/ai/
chmod +x scripts/ai/*.sh
```

### Paso 3 — Copia los archivos de instrucciones para cada IA

```bash
# Claude
cp "$PLUGIN_REPO/CLAUDE.md"   ./CLAUDE.md

# Codex
cp "$PLUGIN_REPO/AGENTS.md"   ./AGENTS.md

# Gemini
mkdir -p .gemini
cp "$PLUGIN_REPO/.gemini/GEMINI.md"  ./.gemini/GEMINI.md
```

### Paso 4 — Inicializa los archivos de memoria

Crea los siguientes archivos en `docs/ai-memory/`:

**`docs/ai-memory/active-task.md`**
```markdown
# Active Task

Task ID: NONE
Branch: main
Status: IDLE
Last updated: (fecha)
```

**`docs/ai-memory/worklog.md`**
```markdown
# Worklog

## Entries

(append-only — las entradas más recientes van arriba)
```

**`docs/ai-memory/decisions.md`**
```markdown
# Decisions (ADR-lite)

## Principles

1. Repo as source of truth
2. Single writer for memory: only Claude
3. Scope before execution

## Active Decisions

(agregar ADRs aquí)
```

**`docs/ai-memory/LOCK.json`**
```json
{
  "task_id": "NONE",
  "branch": "main",
  "lock_owner": "none",
  "status": "FREE",
  "scope_paths": []
}
```

### Paso 5 — Agrega `.gitignore` mínimo

```gitignore
*.pyc
__pycache__/
.env
```

### Paso 6 — Commit inicial

```bash
git add docs/ai-memory/ scripts/ai/ CLAUDE.md AGENTS.md .gemini/
git commit -m "chore: init AI orchestration framework"
```

---

## Cargar el plugin en Claude Code

Cada vez que abras Claude Code en un proyecto donde quieras usar el plugin,
cárgalo con el flag `--plugin-dir`:

```bash
# Desde la raíz de tu proyecto:
claude --plugin-dir C:/Users/TU_USUARIO/tools/ai-orchestrator/ai-orchestrator-plugin

# O si lo clonaste dentro del proyecto:
claude --plugin-dir ./_orchestrator/ai-orchestrator-plugin
```

Verifica que el plugin cargó — escribe en Claude Code:
```
/help
```
Debes ver los comandos `ai-orchestrator:*` en la lista.

### Cargar automáticamente (VS Code)

Agrega al `settings.json` de tu proyecto (`.vscode/settings.json`):
```json
{
  "claude.pluginDirs": [
    "C:/Users/TU_USUARIO/tools/ai-orchestrator/ai-orchestrator-plugin"
  ]
}
```

---

## Flujo diario — implementación general

Este es el ciclo completo para cualquier tarea de código:

```
┌─────────────────────────────────────────────────────────┐
│  1. INIT     → inicializar tarea                        │
│  2. PLAN     → Claude define scope y criterios          │
│  3. HANDOFF  → Claude delega a Codex                    │
│  4. EXECUTE  → Codex implementa                         │
│  5. AUDIT    → Claude invoca Gemini para revisar        │
│  6. DECIDE   → Claude lee auditoría y decide            │
│  7. MERGE    → PR a main si Gemini aprueba              │
└─────────────────────────────────────────────────────────┘
```

### 1. Iniciar una tarea nueva

```bash
bash scripts/ai/init_task.sh nombre-de-mi-tarea
# Crea: rama feature/PROJ-YYYYMMDD-nombre, actualiza active-task.md
```

### 2. Planificar (Claude en VS Code)

Escribe en Claude Code:
```
Actualiza active-task.md con:
- Objective: [qué quiero lograr]
- Scope → Allowed paths: [qué archivos puede tocar Codex]
- Acceptance criteria: [cómo sé que está hecho]
- Current plan: [los pasos]
```

### 3. Delegar a Codex

Escribe en Claude Code:
```
/ai-orchestrator:handoff-codex
```
Claude genera `docs/ai-memory/_handoffs/<TASK_ID>/claude_to_codex.md`
y actualiza `LOCK.json`.

Luego dale ese archivo a Codex:
```bash
codex exec - < docs/ai-memory/_handoffs/PROJ-YYYYMMDD-slug/claude_to_codex.md
```

### 4. Codex ejecuta

Codex trabaja en la rama y escribe su resultado en:
```
docs/ai-memory/_inbox/codex/PROJ-YYYYMMDD-slug-result.md
```

### 5. Invocar auditoría de Gemini

Escribe en Claude Code:
```
/ai-orchestrator:audit-gemini
```
Este comando:
- Genera `diff.patch` y `audit_packet.md`
- **Llama automáticamente a Gemini CLI** (sin API key — usa tu cuenta Google)
- Guarda el resultado en `docs/ai-memory/_inbox/gemini/<TASK_ID>-audit.md`

También puedes invocar Gemini directamente desde terminal:
```bash
bash scripts/ai/gemini-audit.sh PROJ-YYYYMMDD-slug
```

### 6. Claude incorpora la auditoría

Escribe en Claude Code:
```
/ai-orchestrator:incorporate-audit
```
Claude lee el reporte y te dice: **PROCEED** / **REVISE** / **ROLLBACK**.

- `PROCEED` → abre PR a main
- `REVISE` → Codex corrige los must-fix, nuevo ciclo
- `ROLLBACK` → revertir el branch

### 7. Merge a main

Si la decisión es PROCEED:
```bash
git checkout main
git merge feature/PROJ-YYYYMMDD-slug
git push origin main
```

---

## Flujo especial — tareas de UI / frontend

Cuando la tarea es visual o de experiencia de usuario:

```
┌─────────────────────────────────────────────────────────┐
│  1. PLAN     → Claude define objetivo visual            │
│  2. GEMINI   → Gemini genera/modifica la UI             │
│  3. WIRING   → Codex integra lógica (si aplica)         │
│  4. REVIEW   → Claude revisa (NO Gemini — no audita     │
│                su propio trabajo)                       │
│  5. MERGE    → PR a main                                │
└─────────────────────────────────────────────────────────┘
```

Regla clave: **Gemini no audita lo que Gemini escribió.**
En tareas UI, Claude hace la revisión final.

---

## Comandos disponibles en Claude Code

Una vez cargado el plugin, estos comandos están disponibles:

| Comando | Qué hace |
|---|---|
| `/ai-orchestrator:handoff-codex` | Genera paquete Claude → Codex, actualiza LOCK |
| `/ai-orchestrator:audit-gemini` | Genera diff + llama Gemini CLI automáticamente |
| `/ai-orchestrator:incorporate-audit` | Lee auditoría Gemini → PROCEED/REVISE/ROLLBACK |
| `/ai-orchestrator:update-memory` | Protocolo seguro para actualizar memoria |

Escríbelos directamente en la barra de mensaje de Claude Code.

---

## Auditoría con Gemini CLI — cómo funciona

El script `scripts/ai/gemini-audit.sh` hace todo automáticamente:

```bash
bash scripts/ai/gemini-audit.sh PROJ-YYYYMMDD-slug
```

1. Lee `docs/ai-memory/_handoffs/<TASK_ID>/audit_packet.md`
2. Ejecuta `gemini --approval-mode yolo -o text -p "..."` con tu cuenta Google
3. Reintenta hasta 3 veces si hay error de capacidad (429)
4. Guarda el resultado en `docs/ai-memory/_inbox/gemini/<TASK_ID>-audit.md`

**No necesita API key.** Usa Gemini Code Assist, que está incluido en tu
cuenta Google.

El archivo `.gemini/GEMINI.md` define las instrucciones del auditor y se carga
automáticamente cuando Gemini CLI corre desde la raíz del proyecto.

---

## Estructura de archivos de memoria

```
docs/ai-memory/
├── active-task.md          ← tarea activa (solo Claude escribe)
├── worklog.md              ← log operacional append-only
├── decisions.md            ← ADRs y principios del proyecto
├── LOCK.json               ← quién tiene el lock en este momento
├── _handoffs/
│   └── PROJ-YYYYMMDD-slug/
│       ├── claude_to_codex.md  ← instrucciones para Codex
│       ├── diff.patch          ← cambios realizados
│       ├── checks.log          ← output de tests
│       └── audit_packet.md     ← paquete que lee Gemini
└── _inbox/
    ├── codex/
    │   └── PROJ-YYYYMMDD-slug-result.md    ← Codex escribe aquí
    └── gemini/
        └── PROJ-YYYYMMDD-slug-audit.md     ← Gemini escribe aquí
```

---

## Estructura del plugin

```
ai-orchestrator-plugin/
├── .claude-plugin/
│   └── plugin.json           ← manifest (nombre, versión)
├── commands/                 ← slash commands
│   ├── handoff-codex.md
│   ├── audit-gemini.md
│   ├── incorporate-audit.md
│   └── update-memory.md
├── agents/
│   └── gemini-auditor.md     ← subagente con Modo A (audit) y Modo B (UI)
└── hooks/
    └── hooks.json            ← PreToolUse: memory guard
                              ← UserPromptSubmit: muestra tarea activa
```

---

## Reglas del sistema

1. **Solo Claude edita**: `active-task.md`, `worklog.md`, `decisions.md`, `LOCK.json`
2. **Codex y Gemini** solo escriben en `_inbox/` — nunca en memoria principal
3. **Una rama por tarea**: `feature/<TASK_ID>-<slug>`, nunca commits directos a `main`
4. **Scope antes de ejecutar**: `Allowed paths` definidos antes de delegar a Codex
5. **Auditoría antes de mergear**: Gemini debe dar `APPROVE` antes de abrir PR
6. **Sin ediciones simultáneas**: Codex y Gemini nunca tocan los mismos archivos
7. **Sin APIs pagas**: todo usa suscripciones ya contratadas

---

## Actualizar el plugin

Para obtener la última versión del plugin:

```bash
cd C:/Users/TU_USUARIO/tools/ai-orchestrator
git pull origin master
```

Los proyectos que referencian el directorio con `--plugin-dir` se actualizan
automáticamente en la próxima sesión de Claude Code.

---

## Preguntas frecuentes

**¿El plugin funciona en proyectos que no son de este repo?**
Sí. El plugin solo provee comandos, agente y hooks. La memoria vive en el
proyecto donde trabajas. Solo necesitas la carpeta `docs/ai-memory/` y los
scripts en `scripts/ai/`.

**¿Qué pasa si Gemini CLI da error 429 (sin capacidad)?**
El script reintenta 3 veces con 15 segundos de espera entre intentos. Si
persiste, espera unos minutos e intenta de nuevo. No es un problema del
sistema, es saturación del servidor de Gemini en horas pico.

**¿Puedo usar el plugin sin Codex?**
Sí. En ese caso Claude hace tanto el rol de planificador como el de ejecutor.
Gemini sigue siendo el auditor. Solo omite los pasos de handoff-codex.

**¿Los archivos de memoria se versionan en Git?**
Sí, intencionalmente. Eso permite que cualquier sesión futura retome el estado
exacto de la tarea. El historial de `worklog.md` es el registro de decisiones.

**¿Cómo sé si el plugin está cargado?**
Escribe `/help` en Claude Code. Si ves comandos con prefijo `ai-orchestrator:`
en la lista, el plugin está activo.

---

## Licencia

MIT — úsalo, adáptalo, mejóralo.
