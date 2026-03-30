---
description: Leer la auditoría de Gemini y decidir la siguiente acción
---

# Skill: /incorporate-audit

**Cuándo usar**: Cuando Gemini ha depositado su auditoría en
`docs/ai-memory/_inbox/gemini/<TASK_ID>-audit.md`.

## Pasos que debes seguir

### 1. Verificar que el reporte existe

```bash
TASK_ID=$(python3 scripts/ai/task_id.py)
cat "docs/ai-memory/_inbox/gemini/${TASK_ID}-audit.md"
```

Si no existe: corre `bash scripts/ai/pre_handoff.sh gemini_to_claude` — fallará
indicando el problema.

### 2. Correr validación pre-handoff

```bash
bash scripts/ai/pre_handoff.sh gemini_to_claude
```

### 3. Leer y analizar el reporte

Lee:

1. `docs/ai-memory/_inbox/gemini/<TASK_ID>-audit.md`
2. La recomendación JSON al final (`recommendation`, `must_fix_count`)

Clasifica la situación:

| Caso                           | Criterio                                        | Acción                                          |
| ------------------------------ | ----------------------------------------------- | ----------------------------------------------- |
| **APPROVE sin must-fix**       | `recommendation: APPROVE` + `must_fix_count: 0` | → proceed to merge                              |
| **APPROVE con should-fix**     | `recommendation: APPROVE` + should-fix items    | → merge, crear subtarea opcional de cleanup     |
| **REQUEST_CHANGES + must-fix** | `recommendation: REQUEST_CHANGES`               | → NO MERGE. Crear subtarea de fixes             |
| **BLOCKED (de Codex)**         | Result de Codex tiene status BLOCKED            | → revisar scope-change request de Codex primero |

### 4. Actualizar worklog.md

Agrega entrada con:

```markdown
### <ISO-8601> — Task <TASK_ID> — Claude

- Summary: Auditoría Gemini incorporada.
- Recommendation: APPROVE | REQUEST_CHANGES
- Must-fix count: N
- Decision: proceed | revise | rollback
- Notes: <resumen de hallazgos clave>
```

### 5a. Si APPROVE → Proceed

1. Actualiza `active-task.md`:
   - `Status: READY_TO_MERGE`
   - `Handoff status: Gemini → Claude: DONE`
2. Libera `LOCK.json` (`status: FREE`, `lock_owner: none`)
3. ✅ Informa al usuario: "Listo para merge. Abrir PR de `<branch>` a `main`."

### 5b. Si REQUEST_CHANGES → Revise

1. Crea subtarea en `active-task.md` bajo
   `## Must-Fix Items (from Gemini Audit)`:
   ```markdown
   ### Must-Fix Items (Task <TASK_ID> — Gemini Audit)

   - [ ] path/to/file.ts:42 — descripción
   - [ ] path/to/file.ts:100 — descripción
   ```
2. Actualiza:
   - `Status: FIXING`
   - `Handoff status: Gemini → Claude: DONE; returning to Codex`
3. Mantén LOCK con `lock_owner: codex` para el ciclo de fixes.
4. Usa `/handoff-codex` para el nuevo handoff con scope limitado a los must-fix.

### 5c. Si decisión es Rollback

1. Agrega ADR a `decisions.md` explicando por qué se revierte.
2. Actualiza `active-task.md`: `Status: DONE (ROLLED BACK)`
3. Libera LOCK.
4. Coordina con humano el rollback del branch.

### 6. Si hay cambios de arquitectura

Si el reporte de Gemini revela decisiones arquitectónicas nuevas:

```bash
# En decisions.md, agrega un nuevo ADR con los hallazgos
```

Usa el skill `/update-memory` para el formato correcto.
