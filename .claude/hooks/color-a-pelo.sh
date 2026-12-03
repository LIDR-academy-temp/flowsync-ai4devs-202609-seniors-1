#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA, no bloquea, cuando el texto que se acaba de
# escribir en frontend/src/ lleva un color a pelo en vez de un token del tema:
#   - hexadecimales (#fff, #1a2b3c, #1a2b3cff)
#   - funciones de color (rgb, rgba, hsl, hsla, hwb, lab, lch, oklab, oklch, color-mix)
#   - paleta de Tailwind (bg-red-500, text-slate-900...) y bg-white / text-black...
# Lo correcto es un token de src/index.css (bg-primary, text-muted-foreground...).
#
# frontend/src/index.css queda fuera: es la capa donde el valor literal sí se escribe.
# Solo mira el texto nuevo (content de Write, new_string de Edit), así que no
# reprocha lo que ya estaba. Salida 0 siempre: el aviso viaja como contexto para
# el agente (additionalContext), nunca como bloqueo.
#
# ESTO ES UNA RED, NO UN CANDADO: no ve un color armado en dos cadenas, ni uno
# que entra por un fichero que no pasa por Write/Edit (sed, un generador, la CLI
# de shadcn), ni si el token elegido es el adecuado.
set -uo pipefail

input=$(cat)
file=$(printf '%s' "$input" | jq -r '.tool_response.filePath // .tool_input.file_path // empty')
[ -n "$file" ] || exit 0

root="${CLAUDE_PROJECT_DIR:-$PWD}"
case "$file" in
  "$root"/frontend/src/index.css) exit 0 ;;
  "$root"/frontend/src/*.tsx | "$root"/frontend/src/*.ts | "$root"/frontend/src/*.jsx | "$root"/frontend/src/*.js | "$root"/frontend/src/*.css) ;;
  "$root"/frontend/src/*/*.tsx | "$root"/frontend/src/*/*.ts | "$root"/frontend/src/*/*.css) ;;
  *) exit 0 ;;
esac

texto=$(printf '%s' "$input" | jq -r '.tool_input.content // .tool_input.new_string // empty')
[ -n "$texto" ] || exit 0

paleta='slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose'
util='bg|text|border|ring|fill|stroke|from|via|to|outline|divide|accent|caret|decoration|shadow|placeholder'

hallazgos=$(printf '%s\n' "$texto" | grep -nE \
  -e "(^|[^[:alnum:]_&])#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{4}|[0-9a-fA-F]{3})([^[:alnum:]_]|$)" \
  -e '(^|[^[:alnum:]_-])(rgba?|hsla?|hwb|lab|lch|oklab|oklch|color-mix)\(' \
  -e "(^|[^[:alnum:]_-])(${util})-(${paleta})-[0-9]{2,3}([^[:alnum:]_]|$)" \
  -e "(^|[^[:alnum:]_-])(${util})-(white|black)([^[:alnum:]_-]|$)" \
  | cut -c1-120 | head -5)
[ -n "$hallazgos" ] || exit 0

mensaje="AVISO de color-a-pelo.sh en ${file#"$root"/}: hay colores escritos a pelo (no bloquea).
$hallazgos
Usa un token de frontend/src/index.css (bg-primary, text-muted-foreground, border-border, bg-destructive...). Si no hay token que sirva, añádelo en index.css, que es la única capa donde el valor literal sí se escribe, y úsalo desde aquí."

jq -n --arg m "$mensaje" '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $m}}'
exit 0
