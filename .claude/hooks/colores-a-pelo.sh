#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA, no bloquea, cuando un fichero de
# frontend/src/ queda con colores escritos a pelo:
#   - hexadecimales: #1D4ED8, #fff, #00000080
#   - clases de la paleta cruda de Tailwind: bg-blue-600, text-white,
#     border-slate-200, hover:bg-red-500/50…
#   - funciones de color literales: rgb(), rgba(), hsl(), hsla(), oklch()
# Lo correcto es usar los tokens del tema (bg-primary, text-muted-foreground…).
#
# Queda fuera frontend/src/index.css: es la capa donde se definen los tokens,
# y ahí el valor literal sí se escribe.
#
# Siempre sale con 0. El aviso llega a Claude como `additionalContext` y a la
# persona como `systemMessage`; la edición ya está hecha y no se deshace.
#
# ESTO ES UNA RED, NO UN CANDADO. Lo que NO ve:
#   - Lo que no entra por Write/Edit (un `sed` o un `npx shadcn add` por Bash).
#   - Clases armadas por partes (`bg-${color}-600`) o colores en variables.
#   - Falsos positivos posibles: un `#abc` que sea un ancla o un id en un
#     texto. Por eso avisa en vez de bloquear.
set -uo pipefail

f=$(jq -r '.tool_response.filePath // .tool_input.file_path // empty')
[ -n "$f" ] || exit 0

src="${CLAUDE_PROJECT_DIR:-$PWD}/frontend/src/"
case "$f" in
  "$src"index.css) exit 0 ;;
  "$src"*) ;;
  *) exit 0 ;;
esac
[ -f "$f" ] || exit 0

paleta='slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose'
utilidad='bg|text|border|border-[trblxyse]|ring|ring-offset|fill|stroke|from|via|to|outline|divide|shadow|accent|caret|decoration|placeholder'
patron="#[0-9a-fA-F]{3,8}([^0-9a-zA-Z_-]|\$)|(^|[^[:alnum:]_-])(${utilidad})-((${paleta})-[0-9]{2,3}|black|white)([^[:alnum:]_-]|\$)|(rgba?|hsla?|oklch)\\("

hallazgos=$(grep -nE "$patron" "$f" | cut -c1-200 | head -20)
[ -n "$hallazgos" ] || exit 0

rel="${f#"${CLAUDE_PROJECT_DIR:-$PWD}/"}"
n=$(printf '%s\n' "$hallazgos" | wc -l | tr -d ' ')
contexto="AVISO de colores-a-pelo.sh: ${rel} tiene ${n} línea(s) con colores escritos a pelo (hexadecimal, paleta cruda de Tailwind o rgb/hsl/oklch). Usa los tokens del tema de frontend/src/index.css (bg-primary, text-muted-foreground, bg-destructive…); si falta uno, se define allí. Líneas:
${hallazgos}"

jq -n --arg ctx "$contexto" --arg msg "colores-a-pelo: ${n} línea(s) con color literal en ${rel}" '{
  systemMessage: $msg,
  hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $ctx }
}'
exit 0
