---
description: Leer la auditoría de Gemini y decidir la siguiente acción (PROCEED / REVISE / ROLLBACK)
---

# /ai-orchestrator:incorporate-audit

**Cuándo usar**: Cuando Gemini depositó su auditoría en
`docs/ai-memory/_inbox/gemini/<TASK_ID>-audit.md`.

## Pasos

### 1. Leer el reporte

```bash
TASK_ID=$(python3 scripts/ai/task_id.py)
cat "docs/ai-memory/_inbox/gemini/${TASK_ID}-audit.md"
```

Lee la recomendación JSON al final: `recommendation` y `must_fix_count`.

### 2. Clasificar y decidir

| Caso | Criterio | Acción |
|------|----------|--------|
| APPROVE sin must-fix | `recommendation: APPROVE` + `must_fix_count: 0` | → PROCEED |
| APPROVE con should-fix | `recommendation: APPROVE` + should-fix items | → PROCEED + subtarea opcional |
| REQUEST_CHANGES | `recommendation: REQUEST_CHANGES` | → REVISE (no mergear) |
| Codex BLOCKED | Result de Codex tiene status BLOCKED | → revisar scope-change |

### 3. Actualizar worklog.md

```markdown
### <ISO-8601> — Task <TASK_ID> — Claude

- Summary: Auditoría Gemini incorporada.
- Recommendation: APPROVE | REQUEST_CHANGES
- Must-fix count: N
- Decision: proceed | revise | rollback
- Notes: <resumen de hallazgos clave>
```

### 4a. Si PROCEED

1. Actualiza `active-task.md`: `Status: READY_TO_MERGE`
2. Libera `LOCK.json`: `{ "status": "FREE", "lock_owner": "none" }`
3. ✅ "Listo para merge. Abrir PR de `<branch>` a `main`."

### 4b. Si REVISE

1. Crea en `active-task.md` la sección `## Must-Fix Items`:
   ```markdown
   ### Must-Fix Items (Task <TASK_ID>)
   - [ ] path/file:línea — descripción
   ```
2. Actualiza `Status: FIXING`
3. Usa `/ai-orchestrator:handoff-codex` para nuevo handoff solo con los must-fix.

### 4c. Si ROLLBACK

1. Agrega ADR a `decisions.md` explicando la razón.
2. Actualiza `active-task.md`: `Status: DONE (ROLLED BACK)`
3. Libera LOCK y coordina con el humano el rollback del branch.
