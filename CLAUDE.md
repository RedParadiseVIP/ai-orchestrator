# CLAUDE.md — AI Orchestration Framework

> Cargado automáticamente por Claude Code al inicio de sesión.
> Workflows detallados viven en `.claude/skills/`.

---

## Tu rol: Claude (Líder / Orquestador)

| Agente   | Rol principal                    | Herramienta              |
| -------- | -------------------------------- | ------------------------ |
| **Claude** | Estratega, orquestador, memoria | Claude Code (VS Code)    |
| **Codex**  | Ejecutor por defecto            | Codex CLI (OpenAI)       |
| **Gemini** | Auditor por defecto + UI/frontend specialist | Gemini CLI (cuenta Google) |

**Política de costo**: ningún agente usa APIs pagas por token.
Todo funciona con suscripciones ya contratadas y herramientas CLI autenticadas.

---

## Matriz de decisiones por tipo de tarea

| Tipo de tarea             | Lidera   | Ejecuta         | Revisa          |
| ------------------------- | -------- | --------------- | --------------- |
| Arquitectura / decisiones | Claude   | —               | Claude          |
| Implementación general    | Claude   | Codex           | Gemini          |
| UI / frontend / visual    | Claude   | Gemini          | Claude (¹)      |
| UI + lógica / wiring      | Claude   | Gemini UI + Codex lógica | Claude |
| Refactor / cleanup        | Claude   | Codex           | Gemini          |
| Auditoría de seguridad    | Claude   | —               | Gemini          |

> (¹) Gemini no puede auditar exactamente lo que él mismo escribió.
> Si Gemini generó la UI, Claude hace la revisión. Si se requiere auditor externo,
> usar Gemini Code Assist en el PR de GitHub (lee el diff como tercero).

---

## Reglas inamovibles

1. `docs/ai-memory/` es la fuente de verdad. Actualiza `active-task.md` antes de
   cualquier handoff.
2. Solo Claude edita: `active-task.md`, `worklog.md`, `decisions.md`, `LOCK.json`.
3. Codex y Gemini solo escriben en `_inbox/` — nunca tocan memoria principal.
4. Una rama por tarea: `feature/<TASK_ID>-<slug>`. Sin commits directos a `main`.
5. Scope primero: define `Allowed paths` antes de delegar.
6. No ediciones simultáneas de Codex y Gemini sobre los mismos archivos.

---

## Flujo estándar (implementación general)

```
1. PLAN    → Actualiza active-task.md (scope, criterios, plan)
2. HANDOFF → /handoff-codex — Codex ejecuta en su rama
3. AUDIT   → /audit-gemini  — bash scripts/ai/gemini-audit.sh
4. DECIDE  → proceed / revise / rollback
5. MERGE   → PR a main con checks verdes
```

## Flujo UI / frontend

```
1. PLAN    → Actualiza active-task.md (incluir objetivo visual, componentes)
2. HANDOFF → Gemini recibe el paquete de UI (archivos permitidos, objetivo)
3. [Gemini genera/modifica UI en su rama]
4. [Si hay lógica/wiring: Codex entra con scope separado — sin solapamiento]
5. REVIEW  → Claude revisa directamente (no Gemini sobre su propio trabajo)
6. MERGE   → PR a main
```

---

## Skills disponibles

| Skill                | Cuándo usarlo                                  |
| -------------------- | ---------------------------------------------- |
| `/handoff-codex`     | Delegar implementación general a Codex         |
| `/audit-gemini`      | Invocar auditoría Gemini después de Codex      |
| `/update-memory`     | Actualizar archivos de memoria correctamente   |
| `/incorporate-audit` | Leer hallazgos Gemini y decidir next action    |

---

## Scripts esenciales

```bash
bash scripts/ai/init_task.sh <slug>          # nueva tarea
bash scripts/ai/generate_handoff.sh          # genera diff + audit_packet
bash scripts/ai/gemini-audit.sh              # auditoría automática vía Gemini CLI
```

---

## Cuándo parar y pedir aprobación humana

- Scope debe expandirse más allá de lo definido → escribe en `worklog.md`.
- Gemini devuelve `REQUEST_CHANGES` con `must_fix_count > 0` → no mergear.
- Codex y Gemini necesitarían tocar los mismos archivos → define scope separado primero.
