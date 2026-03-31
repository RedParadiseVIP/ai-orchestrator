---
description: Generar paquete de auditoría e invocar Gemini CLI automáticamente después de que Codex terminó
---

# /ai-orchestrator:audit-gemini

**Cuándo usar**: Cuando Codex reporta `SUCCESS` o `NEEDS_REVIEW` y quieres que
Gemini audite antes de mergear.

**No usar**: Si la tarea fue UI/frontend ejecutada por Gemini — en ese caso
Claude hace la revisión directamente (Gemini no audita su propio trabajo).

## Pasos

### 1. Verificar que el result de Codex existe

Lee `docs/ai-memory/_inbox/codex/<TASK_ID>-result.md`.
- Si status es `BLOCKED` → NO continúes. Ve a `/ai-orchestrator:incorporate-audit`.
- Si status es `SUCCESS` o `NEEDS_REVIEW` → continúa.

### 2. Generar diff.patch y checks.log

```bash
TASK_ID=$(python3 scripts/ai/task_id.py)
bash scripts/ai/generate_handoff.sh "$TASK_ID"
```

### 3. Invocar Gemini CLI automáticamente

```bash
bash scripts/ai/gemini-audit.sh "$TASK_ID"
```

Gemini CLI usa tu cuenta Google (Gemini Code Assist) — sin API key, sin costo adicional.
El resultado se guarda en `docs/ai-memory/_inbox/gemini/<TASK_ID>-audit.md`.

### 4. Actualizar active-task.md

```
Status: AUDITING
Handoff status: Codex → Gemini: DONE (automated)
```

### 5. Actualizar worklog.md

```markdown
### <ISO-8601> — Task <TASK_ID> — Claude

- Summary: Auditoría Gemini ejecutada automáticamente vía Gemini CLI.
- Artifact: docs/ai-memory/_inbox/gemini/<TASK_ID>-audit.md
```

### 6. Output final

- ✅ diff.patch generado
- ✅ audit_packet.md listo
- ✅ Gemini CLI invocado → resultado en `_inbox/gemini/`
- 📋 **Próximo paso**: `/ai-orchestrator:incorporate-audit`
