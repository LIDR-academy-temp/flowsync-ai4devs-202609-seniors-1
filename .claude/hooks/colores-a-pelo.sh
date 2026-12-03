#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA, sin bloquear, cuando lo que se acaba de
# escribir en frontend/src/ mete un color a pelo en vez de un token de
# src/index.css. Queda fuera index.css, que es justo donde viven los tokens.
#
# Solo mira el texto introducido (content en Write, new_string en Edit), no el
# fichero entero: así no repite avisos por colores que ya estaban.
#
# Qué cuenta como color a pelo:
#   - hexadecimales: #fff, #ffffff, #ffffffaa (también dentro de bg-[#...])
#   - funciones de color: rgb(), rgba(), hsl(), hsla(), hwb(), lab(), lch(),
#     oklab(), oklch(), color()
#   - la paleta fija de Tailwind: bg-red-500, text-white, border-black/50...
#
# Sale siempre con 0: es un aviso, nunca un bloqueo.

set -u

input=$(cat)

file=$(jq -r '.tool_response.filePath // .tool_input.file_path // empty' <<<"$input" 2>/dev/null)
[ -n "$file" ] || exit 0

src="${CLAUDE_PROJECT_DIR:-$(pwd)}/frontend/src"
case "$file" in
  "$src"/index.css) exit 0 ;;
  "$src"/*) ;;
  *) exit 0 ;;
esac
case "$file" in
  *.ts | *.tsx | *.js | *.jsx | *.css) ;;
  *) exit 0 ;;
esac

text=$(jq -r '.tool_input.content // .tool_input.new_string // empty' <<<"$input" 2>/dev/null)
[ -n "$text" ] || exit 0

palette='slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose'
props='bg|text|border|border-[trblxyse]|ring|ring-offset|outline|fill|stroke|from|via|to|decoration|divide|shadow|accent|caret|placeholder'

# El hex va precedido de algo que no sea letra, dígito, punto o guion bajo,
# para no confundir campos privados (this.#add) con colores.
pattern="(^|[^A-Za-z0-9_.])#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})\b"
pattern+="|\b(rgba?|hsla?|hwb|lab|lch|oklab|oklch|color)\("
pattern+="|\b($props)-(($palette)-[0-9]{2,3}|white|black)\b"

matches=$(grep -oE "$pattern" <<<"$text" | sed -E 's/^[^#A-Za-z]+//' | sort -u)
[ -n "$matches" ] || exit 0

rel=${file#"${CLAUDE_PROJECT_DIR:-$(pwd)}"/}
detail=""
while IFS= read -r m; do
  lines=$(grep -nF -- "$m" "$file" 2>/dev/null | cut -d: -f1 | paste -sd, -)
  detail+="  - ${m}${lines:+ (línea ${lines})}"$'\n'
done <<<"$matches"

msg="Aviso: color a pelo en ${rel}. Usa los tokens de frontend/src/index.css (bg-primary, text-muted-foreground, var(--...)) en lugar de:"$'\n'"${detail}"

jq -n --arg msg "$msg" '{
  systemMessage: $msg,
  hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $msg }
}'
exit 0
