---
description: Protocolo para actualizar los archivos de memoria correctamente sin romper la estructura
---

# /ai-orchestrator:update-memory

**Cuándo usar**: Al actualizar `active-task.md`, `worklog.md`, `decisions.md`
o `LOCK.json`.

## Reglas generales

- **No reescribas todo el archivo** — actualiza solo los campos que cambiaron.
- **worklog.md es append-only** — agrega al inicio de `## Entries`, nunca
  edites entradas pasadas.
- **decisions.md** — solo agrega ADRs nuevos. Los supersedidos van a
  `## Superseded`, no se borran.
- **LOCK.json** — siempre actualiza `last_commit` al SHA actual.

## Cuándo actualizar cada archivo

### active-task.md
Actualiza cuando cambia: Status, Handoff status, Allowed paths, Acceptance
criteria completados, Current plan.

### worklog.md — formato de entrada

```markdown
### <ISO-8601> — Task <TASK_ID> — <Claude|Codex|Gemini|Human>

- Summary: (1-2 líneas)
- Commit(s): (si aplica)
- Output: (archivo generado, si aplica)
- Notes: (observaciones relevantes)
```

Agregar entrada cuando: se genera un handoff, se incorpora resultado de Codex,
se incorpora auditoría de Gemini, se toma decisión de proceed/revise/rollback.

### decisions.md — formato ADR

```markdown
### ADR-XXXX: <Título>

**Date:** <ISO-8601>
**Status:** Accepted
**Context:** <por qué se tomó esta decisión>
**Decision:** <qué se decidió>
**Consequences:** <qué implica>
**Links:** PR/commit, docs relacionados
```

### LOCK.json — para liberar

```json
{ "status": "FREE", "lock_owner": "none", "task_id": "<TASK_ID>-DONE" }
```

## Secuencia al final de un ciclo completo

1. Lee `_inbox/gemini/<TASK_ID>-audit.md`
2. Agrega entrada a `worklog.md`
3. Si hay decisión arquitectónica → agrega ADR a `decisions.md`
4. Actualiza `active-task.md` → `READY_TO_MERGE` o crea subtarea si hay must-fix
5. Libera `LOCK.json`
