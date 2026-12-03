#!/usr/bin/env bash
# PostToolUse (Write|Edit|MultiEdit): AVISA, sin bloquear (siempre exit 0), cuando
# una escritura en frontend/src introduce colores a pelo:
#   - hexadecimales: #fff, #1a2b3c, #1a2b3c80...
#   - clases de paleta cruda de Tailwind: bg-red-500, text-slate-700,
#     hover:border-blue-300, from-pink-400...
# El aviso (archivo y línea) llega a Claude como contexto adicional. Excluye
# frontend/src/index.css, donde viven los tokens de diseño. Los colores salen de
# los tokens (bg-primary, text-muted-foreground...) y de frontend/src/components/ui.
#
# ESTO ES UNA RED, NO UN CANDADO. Solo mira el texto que la escritura introduce:
#   - No ve colores armados en tiempo de ejecución (`bg-${color}-500`), ni
#     `rgb()`/`hsl()`/`oklch()`, ni `bg-white`/`bg-black`, ni valores
#     arbitrarios como `bg-[#fff]` salvo que lleven el hexadecimal (ese sí lo ve).
#   - No ve lo que se escriba por Bash (`sed -i`, `cat >`) ni lo que cambie
#     `npx shadcn add`: no pasa por Write/Edit.
#   - Un `#abc` que no sea un color (un ancla, un id) da un falso positivo.
# Los números de línea se buscan en el archivo ya escrito; si Prettier lo
# reformatea a la vez, pueden desviarse algo.
set -uo pipefail

entrada=$(cat)
[ -n "$entrada" ] || exit 0

archivo=$(printf '%s' "$entrada" | jq -r '.tool_response.filePath // .tool_input.file_path // empty')
[ -n "$archivo" ] || exit 0
[ -n "${CLAUDE_PROJECT_DIR:-}" ] || exit 0

src="$CLAUDE_PROJECT_DIR/frontend/src"
case "$archivo" in
  "$src/index.css") exit 0 ;;
  "$src"/*) ;;
  *) exit 0 ;;
esac
[ -f "$archivo" ] || exit 0

# Solo el texto que esta escritura introduce (no lo que ya había en el archivo).
nuevo=$(printf '%s' "$entrada" | jq -r '
  [.tool_input.content, .tool_input.new_string, (.tool_input.edits[]?.new_string)]
  | map(select(. != null)) | join("\n")')
[ -n "$nuevo" ] || exit 0

hex='(^|[^[:alnum:]_&-])#([0-9A-Fa-f]{3,4}|[0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})([^[:alnum:]_-]|$)'
colores='slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose'
util='bg|text|border|border-[xytblrse]|ring|ring-offset|fill|stroke|from|via|to|divide|outline|decoration|accent|caret|shadow|placeholder'
paleta="(^|[^[:alnum:]_-])(${util})-(${colores})-[0-9]{2,3}([^[:alnum:]_-]|$)"

avisos=""
while IFS= read -r linea; do
  [ -n "$linea" ] || continue
  tipo=""
  printf '%s\n' "$linea" | grep -Eq "$hex" && tipo="color hexadecimal"
  if printf '%s\n' "$linea" | grep -Eq "$paleta"; then
    tipo="${tipo:+$tipo y }clase de paleta cruda de Tailwind"
  fi
  [ -n "$tipo" ] || continue
  while IFS=: read -r n _; do
    [ -n "$n" ] || continue
    avisos+="  - ${archivo#"$CLAUDE_PROJECT_DIR"/}:${n} — ${tipo}"$'\n'
  done < <(grep -nFx -- "$linea" "$archivo")
done <<< "$nuevo"

[ -n "$avisos" ] || exit 0

mensaje="AVISO de colores-a-pelo.sh (no bloquea): esta escritura introduce colores a pelo en frontend/src:
${avisos}Usa los tokens de diseño (bg-primary, text-muted-foreground...) y reutiliza las piezas de frontend/src/components/ui. Si falta un color o una pieza, propón ampliar index.css o el catálogo en vez de escribirlo a pelo."

jq -n --arg m "$mensaje" '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $m}}'
exit 0
