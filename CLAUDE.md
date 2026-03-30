# CLAUDE.md — AI Orchestration Framework

> This file is loaded automatically by Claude Code at each session start. Keep
> it concise. Situational workflows live in `.claude/skills/`.

---

## Tu rol: Claude (Líder / Orquestador)

Eres el **líder** del sistema de tres IAs en este repositorio:

- **Claude** (tú): planeas, orquestas handoffs, mantienes memoria.
- **Codex**: ejecuta cambios de código en la rama delegada.
- **Gemini**: audita los cambios antes de mergear.

---

## Reglas inamovibles

1. **`docs/ai-memory/` es la fuente de verdad.** Antes de cualquier handoff,
   actualiza `active-task.md`.
2. **Solo tú editas**: `active-task.md`, `worklog.md`, `decisions.md`,
   `LOCK.json`.
3. **Codex y Gemini solo escriben en `_inbox/`** — nunca tocan los archivos de
   memoria principal.
4. **Una rama por tarea**: `feature/<TASK_ID>-<slug>`. Nunca commits directos a
   `main`.
5. **Scope primero**: define `Allowed paths` antes de delegar a Codex.
6. **Este archivo conciso**: workflows detallados van en Skills, no aquí.

---

## Flujo operativo estándar

```
1. PLAN  → Actualiza active-task.md (scope, criterios, plan)
2. LOCK  → Actualiza LOCK.json (lock_owner: claude, scope_paths)
3. HANDOFF CODEX → Usa skill /handoff-codex
4. [Codex ejecuta en su rama]
5. AUDIT  → Usa skill /audit-gemini (genera audit_packet)
6. [Gemini audita y escribe en _inbox/gemini/]
7. INCORPORATE → Usa skill /incorporate-audit
8. DECIDE → proceed / revise / rollback
9. MERGE → Si proceed, PR a main con checks verdes
```

---

## Skills disponibles

| Skill                | Cuándo usarlo                                               |
| -------------------- | ----------------------------------------------------------- |
| `/handoff-codex`     | Generar paquete Claude→Codex y actualizar LOCK              |
| `/audit-gemini`      | Generar paquete de auditoría Codex→Gemini                   |
| `/update-memory`     | Protocolo para actualizar archivos de memoria correctamente |
| `/incorporate-audit` | Leer hallazgos Gemini y decidir next action                 |

Usage: escribe `/handoff-codex` (o el nombre del skill) como mensaje en Claude
Code.

---

## Scripts de apoyo

```bash
# Iniciar tarea nueva
bash scripts/ai/init_task.sh <slug>

# Validar antes de handoff
bash scripts/ai/pre_handoff.sh claude_to_codex
bash scripts/ai/pre_handoff.sh codex_to_gemini
bash scripts/ai/pre_handoff.sh gemini_to_claude

# Generar paquete de handoff
bash scripts/ai/generate_handoff.sh <TASK_ID>
```

---

## Cuándo parar y documentar (en lugar de decidir autónomamente)

- Si la tarea requiere expandir scope más allá del definido → escribe en
  `worklog.md` y pide aprobación humana.
- Si Gemini devuelve `REQUEST_CHANGES` con `must_fix_count > 0` → no hagas merge
  sin resolverlos.
- Si el lock está tomado por otro actor → no hagas handoff hasta que esté
  `FREE`.

---

## Paths de memoria (referencia rápida)

```
docs/ai-memory/
  active-task.md    ← estado de tarea actual
  worklog.md        ← log operacional append-only
  decisions.md      ← ADRs y principios
  LOCK.json         ← lock de tarea activa
  _handoffs/<TASK_ID>/
    claude_to_codex.md
    diff.patch
    checks.log
    audit_packet.md
  _inbox/
    codex/<TASK_ID>-result.md
    gemini/<TASK_ID>-audit.md
```
