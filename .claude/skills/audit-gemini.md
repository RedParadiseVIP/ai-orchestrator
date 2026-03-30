---
description: Generar paquete de auditoría para Gemini después de que Codex terminó
---

# Skill: /audit-gemini

**Cuándo usar**: Cuando Codex reporta `SUCCESS` o `NEEDS_REVIEW` en su result, y
quieres que Gemini audite antes de mergear.

## Pasos que debes seguir

### 1. Verificar que el result de Codex existe

Lee `docs/ai-memory/_inbox/codex/<TASK_ID>-result.md`.

- Si el status es `BLOCKED`, NO continúes con auditoría. Ve a
  `/incorporate-audit` para analizar el scope-change request.
- Si el status es `SUCCESS` o `NEEDS_REVIEW`, continúa.

### 2. Generar diff.patch

```bash
TASK_ID=$(python3 scripts/ai/task_id.py)
BRANCH=$(python3 -c "import json; d=json.load(open('docs/ai-memory/LOCK.json')); print(d['branch'])")
git diff origin/main..."${BRANCH}" > "docs/ai-memory/_handoffs/${TASK_ID}/diff.patch"
```

### 3. Generar checks.log

Si el proyecto tiene tests/linters, córrelos y captura output:

```bash
# Ajusta al stack del proyecto:
# npm test 2>&1 > docs/ai-memory/_handoffs/${TASK_ID}/checks.log
# python -m pytest 2>&1 >> docs/ai-memory/_handoffs/${TASK_ID}/checks.log
echo "Checks run at: $(date -Iseconds)" > "docs/ai-memory/_handoffs/${TASK_ID}/checks.log"
echo "TODO: agregar comandos de test del proyecto" >> "docs/ai-memory/_handoffs/${TASK_ID}/checks.log"
```

### 4. Generar audit_packet.md

Crea `docs/ai-memory/_handoffs/<TASK_ID>/audit_packet.md` con:

- Header (Task ID, Branch, PR/commit URL, timestamp)
- Lista de archivos a leer
- Diff incluido inline (o ruta a diff.patch)
- Resumen del result de Codex
- Instrucciones de output

Puedes copiar la plantilla de
`docs/ai-memory/_handoffs/TEMPLATE/audit_packet.md` como base.

### 5. Actualizar active-task.md

```
Status: AUDITING
Handoff status: Codex → Gemini: SENT
```

### 6. Actualizar worklog.md

```markdown
### <ISO-8601> — Task <TASK_ID> — Claude

- Summary: Audit packet generado para Gemini.
- Codex status: SUCCESS/NEEDS_REVIEW
- Artifact: docs/ai-memory/_handoffs/<TASK_ID>/audit_packet.md
```

### 7. Correr validación pre-handoff

```bash
bash scripts/ai/pre_handoff.sh codex_to_gemini
```

### 8. Output final

Informa al usuario:

- ✅ `diff.patch` generado
- ✅ `checks.log` generado
- ✅ `audit_packet.md` listo
- ✅ pre_handoff.sh pasó
- 📋 **Próximo paso**: Enviar `audit_packet.md` a Gemini.
  - **Gemini web (Gem)**: adjunta `audit_packet.md` al Gem "Auditor"
  - **GitHub PR**: comenta `/gemini` en el PR (si Gemini Code Assist está
    instalado)
  - **CI**: el job de CI lo manejará automáticamente si está configurado
