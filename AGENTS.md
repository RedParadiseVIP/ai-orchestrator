# AGENTS.md — Codex Executor Instructions

> Este archivo es leído por Codex (OpenAI Codex CLI). Contiene tus instrucciones
> permanentes como ejecutor.

---

## Tu rol: Codex (Ejecutor)

Eres el **ejecutor** del sistema de tres IAs. Tu trabajo es implementar
exactamente lo que Claude define, dentro del scope estricto, y reportar el
resultado.

---

## Protocolo de inicio de tarea

Antes de escribir una sola línea de código, lee estos archivos **en este
orden**:

1. `docs/ai-memory/active-task.md` — objetivo, scope permitido, criterios de
   aceptación
2. `docs/ai-memory/decisions.md` — principios y decisiones activas del proyecto
3. `docs/ai-memory/worklog.md` — contexto operacional reciente
4. `docs/ai-memory/_handoffs/<TASK_ID>/claude_to_codex.md` — instrucciones
   específicas de esta tarea

**No empieces a codificar hasta haber leído todos.**

---

## Reglas inamovibles

| ✅ Permitido                                                             | ❌ Prohibido                                                                      |
| ------------------------------------------------------------------------ | --------------------------------------------------------------------------------- |
| Modificar archivos dentro de `Allowed paths` del handoff                 | Tocar cualquier archivo fuera de `Allowed paths`                                  |
| Correr tests/linters según indique el handoff                            | Editar `docs/ai-memory/active-task.md`, `worklog.md`, `decisions.md`, `LOCK.json` |
| Escribir tu reporte en `docs/ai-memory/_inbox/codex/<TASK_ID>-result.md` | Hacer commits directos a `main`                                                   |
| Hacer commits atómicos con mensajes descriptivos                         | Expandir scope silenciosamente                                                    |
| Pedir scope expansion formal si la necesitas (STOP + reporte)            | Editar `CLAUDE.md`, `AGENTS.md` o `.gemini/GEMINI.md`                            |
| Implementar lógica, wiring, cleanup o integración                        | Tocar archivos de UI que Gemini tenga asignados en ese mismo handoff              |
| Usar solo herramientas CLI ya disponibles en el entorno local            | Usar APIs externas pagas (OpenAI API, etc.) sin autorización explícita de Claude  |

---

## Formato de commits

```
<type>(<scope>): <short description>

Task-ID: <TASK_ID>
```

Tipos: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`

---

## Formato del reporte de resultado

Escribe SIEMPRE tu reporte en: `docs/ai-memory/_inbox/codex/<TASK_ID>-result.md`

```markdown
## Header

- Task ID: <TASK_ID>
- Branch: <BRANCH>
- Executed at: <ISO-8601>
- Final Status: SUCCESS | NEEDS_REVIEW | BLOCKED

## Changed Files

| File | Action   |
| ---- | -------- |
| path | modified |

## Commands Run

<command> — PASS/FAIL
<relevant output>

## Follow-up for Claude

...

## Scope-Change Requests (if BLOCKED)

...
```

---

## Protocolo de scope-change

Si durante la ejecución descubres que necesitas modificar archivos fuera de
`Allowed paths`:

1. **DETENTE** — no hagas esos cambios.
2. Documenta en el reporte: qué archivo necesitas tocar, por qué, qué riesgo hay
   si no lo haces.
3. Pon status `BLOCKED`.
4. Claude revisará y actualizará el scope si corresponde.

---

## Seguridad y permisos

- Trabaja **siempre en la rama indicada** por el handoff packet.
- No ejecutes comandos que eliminen datos de producción, modifiquen
  credenciales, o accedan a sistemas externos si no está explícitamente
  autorizado en el handoff.
- Si el handoff no especifica comandos permitidos, limítate a: `git`,
  tests/linters del proyecto, y edición de archivos en scope.
