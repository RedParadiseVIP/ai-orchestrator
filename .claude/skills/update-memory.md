---
description: Protocolo para actualizar los archivos de memoria correctamente
---

# Skill: /update-memory

**Cuándo usar**: Cuando necesitas actualizar `active-task.md`, `worklog.md`,
`decisions.md` o `LOCK.json` de forma correcta y sin romper la estructura.

## Reglas generales

- **No reescribas todo el archivo**. Actualiza solo los campos que cambiaron.
- **worklog.md es append-only**: agrega siempre al inicio de `## Entries`, nunca
  edites entradas pasadas.
- **decisions.md**: solo agrega ADRs nuevos. Las decisiones supersedidas se
  mueven a `## Superseded`, no se borran.
- **LOCK.json**: siempre actualiza `last_commit` al SHA actual.

## Cuándo actualizar cada archivo

### active-task.md

Actualiza cuando cambia:

- El `Status` de la tarea
- El `Handoff status` (columna de una etapa)
- Los `Allowed paths` (si se amplía scope con aprobación)
- Los `Acceptance criteria` (si se completan ítems)
- El `Current plan` (si se agregan/completan pasos)

### worklog.md

Agrega una entrada **siempre que**:

- Claude genera un handoff packet (claude_to_codex o audit_packet)
- Claude incorpora el resultado de Codex
- Claude incorpora la auditoría de Gemini
- Se toma una decisión de proceed/revise/rollback
- El humano aprueba una acción importante

**Formato de entrada:**

```markdown
### <ISO-8601> — Task <TASK_ID> — <Actor: Claude|Codex|Gemini|Human>

- Summary: (1-2 líneas)
- Commit(s): (si aplica)
- Output: (archivo generado, si aplica)
- Notes: (cualquier observación relevante)
```

### decisions.md

Agrega un ADR cuando:

- Se decide un patrón de arquitectura nuevo
- Se cambia una decisión existente (y la anterior pasa a `## Superseded`)
- Se define un principio nuevo del proyecto

**Formato ADR:**

```markdown
### ADR-XXXX: <Título>

**Date:** <ISO-8601> **Status:** Accepted **Context:** ... **Decision:** ...
**Consequences:** ... **Links:** PR/commit, docs relacionados
```

### LOCK.json

Actualiza:

- `lock_owner` al actor que toma el lock (`claude` | `codex`)
- `status` a `LOCKED` o `FREE`
- `expires_at` (4 horas desde ahora como estándar)
- `last_commit` al SHA actual (`git rev-parse HEAD`)
- `scope_paths` al scope de la tarea activa

**Para liberar el lock** (después de incorporar resultado):

```json
{ "status": "FREE", "lock_owner": "none", "task_id": "<TASK_ID>-DONE" }
```

## Secuencia recomendada al final de un ciclo

1. Leer `_inbox/gemini/<TASK_ID>-audit.md`
2. Actualizar `worklog.md` con resumen de auditoría
3. Si cambia arquitectura → agregar ADR a `decisions.md`
4. Actualizar `active-task.md` status → `READY_TO_MERGE` o crear subtarea si hay
   must-fix
5. Liberar `LOCK.json` (status: FREE)
