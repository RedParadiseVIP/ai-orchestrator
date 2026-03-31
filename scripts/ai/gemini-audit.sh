#!/usr/bin/env bash
# gemini-audit.sh — Invoca Gemini CLI en modo headless sobre un audit packet.
#
# Usage:
#   bash scripts/ai/gemini-audit.sh <TASK_ID>
#   bash scripts/ai/gemini-audit.sh          # lee TASK_ID de LOCK.json
#
# Output: docs/ai-memory/_inbox/gemini/<TASK_ID>-audit.md
# Requires: gemini CLI en PATH (npm install -g @google/generative-ai-sdk o gemini)

set -euo pipefail

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT"

# ── 1. Resolver TASK_ID ────────────────────────────────────────────────────────
TASK_ID="${1:-}"
if [[ -z "$TASK_ID" ]]; then
  TASK_ID="$(python3 -c "import json; print(json.load(open('docs/ai-memory/LOCK.json'))['task_id'])" 2>/dev/null || echo "")"
fi
if [[ -z "$TASK_ID" || "$TASK_ID" == "NONE" ]]; then
  echo "ERROR: No Task ID activo."
  echo "Opciones:"
  echo "  a) bash scripts/ai/init_task.sh <slug>"
  echo "  b) bash scripts/ai/gemini-audit.sh <TASK_ID>"
  exit 1
fi

# ── 2. Verificar audit packet ──────────────────────────────────────────────────
AUDIT_PACKET="docs/ai-memory/_handoffs/${TASK_ID}/audit_packet.md"
if [[ ! -f "$AUDIT_PACKET" ]]; then
  echo "Audit packet no encontrado: $AUDIT_PACKET"
  echo "Generando handoff primero..."
  bash scripts/ai/generate_handoff.sh "$TASK_ID"
fi

# ── 3. Verificar gemini CLI ────────────────────────────────────────────────────
if ! command -v gemini &>/dev/null; then
  echo "ERROR: 'gemini' no está en PATH."
  echo "Instálalo con: npm install -g @google/generative-ai-sdk"
  exit 1
fi

# ── 4. Preparar output ─────────────────────────────────────────────────────────
OUTPUT_DIR="docs/ai-memory/_inbox/gemini"
OUTPUT_FILE="${OUTPUT_DIR}/${TASK_ID}-audit.md"
mkdir -p "$OUTPUT_DIR"
NOW="$(date -Iseconds 2>/dev/null || python3 -c 'import datetime; print(datetime.datetime.now().isoformat())')"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Gemini Audit — Task: ${TASK_ID}"
echo "  Packet : ${AUDIT_PACKET}"
echo "  Output : ${OUTPUT_FILE}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# ── 5. Invocar Gemini CLI ──────────────────────────────────────────────────────
# .gemini/GEMINI.md se carga automáticamente al correr desde la raíz del repo.
# El audit_packet se pasa por stdin; -p agrega la instrucción de output.
INSTRUCTION="Audita el paquete anterior siguiendo tus instrucciones en GEMINI.md.
Devuelve el reporte estructurado completo con las secciones:
Summary, Must-Fix, Should-Fix, Nice-to-Have, Questions, Final Recommendation,
y el JSON machine-readable al final."

RAW_OUTPUT=""
# Intento con reintentos simples (429 = sin capacidad, espera y reintenta)
MAX_ATTEMPTS=3
ATTEMPT=0
SUCCESS=false
while [[ $ATTEMPT -lt $MAX_ATTEMPTS ]]; do
  ATTEMPT=$((ATTEMPT + 1))
  echo "Invocando Gemini CLI (intento ${ATTEMPT}/${MAX_ATTEMPTS})..."
  RAW_OUTPUT="$(cat "$AUDIT_PACKET" | gemini \
      --approval-mode yolo \
      -o text \
      -p "$INSTRUCTION" 2>&1)" && SUCCESS=true && break
  echo "  ↳ Falló. Esperando 15s antes de reintentar..."
  sleep 15
done

if [[ "$SUCCESS" == "true" ]]; then
  echo "✅ Gemini respondió correctamente."
else
  echo "⚠️  Gemini CLI falló tras ${MAX_ATTEMPTS} intentos. Guardando error en output."
fi

# ── 6. Escribir resultado con header ──────────────────────────────────────────
cat > "$OUTPUT_FILE" <<EOF
# Gemini Audit Report

- **Task ID:** ${TASK_ID}
- **Generated:** ${NOW}
- **Packet:** ${AUDIT_PACKET}
- **Gemini CLI version:** $(gemini --version 2>/dev/null || echo "unknown")

---

${RAW_OUTPUT}
EOF

echo ""
echo "✅ Auditoría guardada en: ${OUTPUT_FILE}"
echo ""
echo "Siguiente paso → Claude lee el reporte y decide:"
echo "  PROCEED   — merge a main"
echo "  REVISE    — corregir must-fix y re-auditar"
echo "  ROLLBACK  — revertir la rama"
