---
description: Generar paquete de handoff Claude → Codex y preparar LOCK.json
---

# Skill: /handoff-codex

**Cuándo usar**: Cuando Claude tiene la tarea planificada y lista para delegar
ejecución a Codex.

## Pasos que debes seguir

### 1. Verificar estado de memoria

Lee (si no lo has hecho ya):

- `docs/ai-memory/active-task.md` — confirma Task ID, branch, scope, criterios
- `docs/ai-memory/LOCK.json` — confirma que `status` es `FREE`

Si el lock no está `FREE`, DETENTE y alerta al usuario.

### 2. Confirmar que active-task.md está completo

Verifica que estos campos estén rellenos en `active-task.md`:

- `Task ID` (formato: `PROJ-YYYYMMDD-slug`)
- `Branch`
- `Status: EXECUTING`
- `Scope → Allowed paths` (al menos un path concreto)
- `Acceptance criteria` (al menos un criterio)
- `Current plan` (al menos 2 pasos)

Si alguno falta, actualiza `active-task.md` antes de continuar.

### 3. Crear carpeta de handoff

```bash
TASK_ID=$(python3 scripts/ai/task_id.py)
mkdir -p "docs/ai-memory/_handoffs/${TASK_ID}"
```

### 4. Generar claude_to_codex.md

Crea `docs/ai-memory/_handoffs/<TASK_ID>/claude_to_codex.md` con:

- Header completo (Task ID, Branch, timestamp, commit SHA actual)
- Mission (1 párrafo claro)
- Required reading list
- Allowed paths (copiados de active-task.md)
- Forbidden paths (siempre los mismos: memoria + config files)
- Steps to execute (copiados de Current plan en active-task.md)
- Output requirements

Puedes copiar la plantilla de
`docs/ai-memory/_handoffs/TEMPLATE/claude_to_codex.md` como base.

### 5. Actualizar LOCK.json

Actualiza `docs/ai-memory/LOCK.json`:

```json
{
    "task_id": "<TASK_ID>",
    "branch": "<BRANCH_NAME>",
    "lock_owner": "codex",
    "created_at": "<NOW_ISO8601>",
    "expires_at": "<NOW + 4h ISO8601>",
    "scope_paths": [/* copiados de active-task.md allowed paths */],
    "last_commit": "<git rev-parse HEAD>",
    "status": "LOCKED"
}
```

### 6. Actualizar active-task.md

Cambia en `active-task.md`:

```
Status: EXECUTING
Handoff status: Claude → Codex: SENT
```

### 7. Actualizar worklog.md

Agrega una entrada al inicio de la sección `## Entries`:

```markdown
### <ISO-8601> — Task <TASK_ID> — Claude

- Summary: Handoff packet generado para Codex.
- Generated handoff: docs/ai-memory/_handoffs/<TASK_ID>/claude_to_codex.md
- Allowed paths: <lista>
- Notes: <cualquier observación>
```

### 8. Correr validación pre-handoff

```bash
bash scripts/ai/pre_handoff.sh claude_to_codex
```

Si falla, corrige el problema antes de continuar.

### 9. Output final

Informa al usuario:

- ✅ Handoff packet creado en
  `docs/ai-memory/_handoffs/<TASK_ID>/claude_to_codex.md`
- ✅ LOCK actualizado (status: LOCKED, owner: codex)
- ✅ pre_handoff.sh pasó
- 📋 **Próximo paso**: Darle el paquete a Codex para que ejecute.
  - Si usas Codex CLI:
    `codex exec - < docs/ai-memory/_handoffs/<TASK_ID>/claude_to_codex.md`
  - Si usas Codex interactivo: comparte el contenido del handoff packet.
