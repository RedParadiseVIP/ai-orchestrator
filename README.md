# AI Orchestration Framework

## Claude (Leader) → Codex (Executor) → Gemini (Auditor)

> Memoria compartida en repo. Handoffs formales. Auditoría antes de merge.
> Funciona en **cualquier proyecto** y se instala con un solo comando.

---

## ¿Qué es esto?

Un framework portable que permite a **tres IAs trabajar en conjunto** sin perder
coherencia entre sesiones:

| IA              | Rol                 | Zona de escritura                             |
| --------------- | ------------------- | --------------------------------------------- |
| **Claude Code** | Líder / Orquestador | `docs/ai-memory/` (memoria principal)         |
| **Codex**       | Ejecutor            | `docs/ai-memory/_inbox/codex/` (solo results) |
| **Gemini**      | Auditor             | `docs/ai-memory/_inbox/gemini/` (solo audits) |

La "memoria compartida" vive en Git — no en chats. Cada sesión nueva de Claude
arranca con contexto fresco desde los archivos versionados.

---

## Instalación en un proyecto nuevo

### Windows (PowerShell)

```powershell
# En el directorio raíz del proyecto:
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\path\to\ai-framework\install.ps1 -TargetDir .
```

### Linux / Mac (bash)

```bash
# En el directorio raíz del proyecto:
bash /path/to/ai-framework/install.sh .
```

El installer copia:

- `CLAUDE.md`, `AGENTS.md`
- `.gemini/GEMINI.md`
- `.claude/skills/` (4 skills)
- `.claude/hooks.json`
- `docs/ai-memory/` (estructura completa)
- `scripts/ai/` (8 scripts)
- `.github/workflows/ai-guardrails.yml`

**No sobreescribe** archivos que ya existen (modo seguro por defecto).

### Post-instalación

1. **Inicializar git** (si no existe):
   `git init && git add . && git commit -m "chore: init AI orchestration framework"`
2. **Configurar Gemini Gem**: crea un Gem en gemini.google.com con el contenido
   de `.gemini/GEMINI.md`
3. **Opcional**: agregar `GEMINI_API_KEY` a los secrets de GitHub para CI
   automático

---

## Uso día a día

### Flujo estándar por tarea

```
1. INIT       → bash scripts/ai/init_task.sh <slug> [PREFIX]
2. PLAN       → Claude llena active-task.md (Objective, Scope, Criteria, Plan)
3. HANDOFF    → /handoff-codex  (skill en Claude Code)
4. EXECUTE    → Codex trabaja en la rama, escribe result en _inbox/codex/
5. AUDIT      → /audit-gemini  (skill en Claude Code)
6. GEMINI     → Gemini audita, deposita reporte en _inbox/gemini/
7. INCORPORATE → /incorporate-audit  (skill en Claude Code)
8. DECIDE     → proceed → PR + merge | revise → nuevo ciclo Codex
```

### Skills de Claude Code (escribir en Claude Code como mensaje)

| Skill                | Qué hace                                           |
| -------------------- | -------------------------------------------------- |
| `/handoff-codex`     | Genera paquete Claude→Codex, actualiza LOCK.json   |
| `/audit-gemini`      | Genera diff.patch + audit_packet.md para Gemini    |
| `/update-memory`     | Protocolo correcto para editar archivos de memoria |
| `/incorporate-audit` | Lee auditoría Gemini, decide próxima acción        |

### Scripts de validación

```bash
# Iniciar tarea
bash scripts/ai/init_task.sh add-authentication CAMS

# Validar antes de cada handoff
bash scripts/ai/pre_handoff.sh claude_to_codex
bash scripts/ai/pre_handoff.sh codex_to_gemini
bash scripts/ai/pre_handoff.sh gemini_to_claude

# Generar paquete de handoff
bash scripts/ai/generate_handoff.sh

# Obtener Task ID actual
python3 scripts/ai/task_id.py
```

---

## Estructura de archivos

```
proyecto/
├── CLAUDE.md                    ← Claude: instrucciones persistentes
├── AGENTS.md                    ← Codex: instrucciones del ejecutor
├── .gemini/
│   └── GEMINI.md                ← Gemini: instrucciones del auditor
├── .claude/
│   ├── hooks.json               ← Pre-tool guards
│   └── skills/
│       ├── handoff-codex.md     ← /handoff-codex
│       ├── audit-gemini.md      ← /audit-gemini
│       ├── update-memory.md     ← /update-memory
│       └── incorporate-audit.md ← /incorporate-audit
├── docs/
│   ├── gemini-audit-prompt.md   ← Prompt template para Gemini web
│   └── ai-memory/
│       ├── active-task.md       ← Tarea activa (Claude escribe)
│       ├── worklog.md           ← Log operacional append-only
│       ├── decisions.md         ← ADR-lite
│       ├── LOCK.json            ← Lock de tarea
│       ├── _handoffs/
│       │   └── <TASK_ID>/
│       │       ├── claude_to_codex.md
│       │       ├── diff.patch
│       │       ├── checks.log
│       │       └── audit_packet.md
│       └── _inbox/
│           ├── codex/
│           │   └── <TASK_ID>-result.md    ← Codex escribe aquí
│           └── gemini/
│               └── <TASK_ID>-audit.md     ← Gemini escribe aquí
└── scripts/
    └── ai/
        ├── init_task.sh
        ├── pre_handoff.sh
        ├── generate_handoff.sh
        ├── check_scope.py
        ├── validate_lock.py
        ├── validate_active_task.py
        ├── task_id.py
        └── guard_memory.py
```

---

## Reglas de la "constitución"

1. **Solo Claude edita**: `active-task.md`, `worklog.md`, `decisions.md`,
   `LOCK.json`
2. **Codex y Gemini**: solo escriben en `_inbox/` (append-only, archivos nuevos
   por tarea)
3. **Una rama por tarea**: `feature/<TASK_ID>-<slug>` — nunca commits directos a
   `main`
4. **Scope antes de ejecutar**: `Allowed paths` definidos en `active-task.md`
   antes de delegar
5. **Auditoría antes de mergear**: Gemini debe dar `APPROVE` antes de abrir PR a
   main
6. **CLAUDE.md conciso**: workflows detallados van en Skills, no en CLAUDE.md

---

## Configurar Gemini (tres variantes)

### Opción 1: Gemini Gem (recomendada, sin CI)

1. Ve a gemini.google.com → Explorar Gems → Nueva Gem
2. Nombre: "[Proyecto] Auditor"
3. Instrucciones: pega el contenido de `.gemini/GEMINI.md`
4. Adjunta: `decisions.md` y `active-task.md` como contexto permanente
5. Para cada auditoría: adjunta
   `docs/ai-memory/_handoffs/<TASK_ID>/audit_packet.md`

### Opción 2: Gemini Code Assist en GitHub PRs

1. Instala "Gemini Code Assist" app en tu repo de GitHub
2. En PRs: comenta `/gemini` para trigger de auditoría bajo demanda
3. Copia el resultado a `docs/ai-memory/_inbox/gemini/<TASK_ID>-audit.md`

### Opción 3: CI automático (Gemini API)

1. Agrega `GEMINI_API_KEY` a tus GitHub Secrets
2. El workflow `.github/workflows/ai-guardrails.yml` enviará el audit_packet y
   guardará el resultado automáticamente

---

## Preguntas frecuentes

**¿Qué pasa cuando Claude llega a su límite de cuota?**

1. Asegúrate que `active-task.md` está actualizado (status + scope)
2. Corre `bash scripts/ai/generate_handoff.sh` para crear el paquete
3. Pasa el handoff a Codex — no copies contexto a mano

**¿Puedo usarlo sin GitHub Actions?** Sí. Los scripts `pre_handoff.sh` y
`generate_handoff.sh` funcionan localmente en cualquier proyecto con Git.

**¿Gemini puede escribir directamente en el repo?** No. La importación de repo
en Gemini web es read-only. Gemini escribe resultado en su Gem/chat, y tú lo
copias al `_inbox/gemini/`.

---

## Licencia

MIT. Úsalo, adáptalo, mejóralo. Si adaptas el framework a un stack específico,
considera actualizar los scripts de test en `ai-guardrails.yml`.
