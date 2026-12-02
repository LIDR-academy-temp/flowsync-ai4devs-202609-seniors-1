#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA, sin bloquear, cuando lo que se acaba de
# escribir en `frontend/src/` trae un color a pelo en vez de un token del tema:
#   - hexadecimal (`#1d4ed8`, `#fff`)
#   - función de color con valores literales (`rgb(`, `rgba(`, `hsl(`, `hsla(`,
#     `oklch(`, `oklab(`, `lab(`, `lch(`, `color(`)
#   - clase de Tailwind con la paleta cruda (`bg-blue-600`, `text-white`,
#     `hover:border-gray-200/50`)
#   - valor arbitrario de Tailwind con color (`bg-[#…]`, `text-[rgb(…)]`)
# Se queda fuera `frontend/src/index.css`: es el único sitio donde el valor
# literal tiene que estar, definiendo el token.
#
# Avisa y no bloquea porque el fichero ya está escrito (es PostToolUse) y porque
# hay casos legítimos: el aviso llega a Claude como contexto para que lo
# corrija o explique por qué se queda.
#
# ESTO ES UNA RED, NO UN CANDADO. Lo que NO ve:
#   - Lo que no pasa por Write/Edit: `npx shadcn add`, `sed`, un heredoc o
#     cualquier otro fichero escrito desde Bash.
#   - Colores con nombre de CSS (`color: 'red'`), variables que arman la clase
#     (`` `bg-${tono}-600` ``) o colores que llegan de fuera (una prop, la API).
# Y da falsos positivos: un `#123` en un texto (p. ej. «tarea #123») tiene forma
# de hexadecimal. Solo mira el texto nuevo de la edición, no el fichero entero,
# así que no repite avisos por lo que ya estaba.
set -uo pipefail

entrada=$(cat)
f=$(printf '%s' "$entrada" | jq -r '.tool_input.file_path // empty')
[ -n "$f" ] || exit 0

root="${CLAUDE_PROJECT_DIR:-}"
[ -n "$root" ] || root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0

case "$f" in
  "$root"/frontend/src/index.css) exit 0 ;;
  "$root"/frontend/src/*) ;;
  *) exit 0 ;;
esac

# Lo que se acaba de escribir: el fichero entero en Write, el trozo nuevo en Edit.
texto=$(printf '%s' "$entrada" | jq -r '.tool_input.content // .tool_input.new_string // empty')
[ -n "$texto" ] || exit 0

paleta='slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|black|white'
utilidad='bg|text|border|border-[trblxyse]|ring|ring-offset|outline|divide|from|via|to|fill|stroke|placeholder|shadow|accent|caret|decoration'
re_hex='#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})([^0-9a-zA-Z_-]|$)'
re_funcion='(^|[^[:alnum:]_-])(rgba?|hsla?|oklch|oklab|lab|lch|color)\('
# Una clase entera, con sus variantes delante (`hover:`, `dark:`, `!`).
re_paleta="^!?([[:alnum:]_-]+:)*!?(${utilidad})-(${paleta})(-[0-9]{2,3})?(/[0-9]+)?!?$"
re_arbitrario="(${utilidad})-\[(#|rgba?\(|hsla?\(|oklch\(|color\()"

# Se trocea por espacios y comillas, y se mira cada trozo entero: así se informa
# de la clase completa y un hallazgo no se come el separador del siguiente.
hallazgos=$(printf '%s\n' "$texto" \
  | tr -s "[:space:]\"'\`{};" '\n' \
  | grep -E "${re_hex}|${re_funcion}|${re_paleta}|${re_arbitrario}" \
  | sort -u)
[ -n "$hallazgos" ] || exit 0

# Dónde están en el fichero, para que el aviso se pueda seguir.
detalle=""
while IFS= read -r h; do
  lineas=$(grep -nF -- "$h" "$f" 2>/dev/null | cut -d: -f1 | paste -sd, -)
  detalle+="  - \`$h\`${lineas:+ (línea ${lineas})}"$'\n'
done <<< "$hallazgos"

rel="${f#"$root"/}"
mensaje="AVISO de colores-a-pelo.sh: ${rel} trae colores escritos a pelo:
${detalle}Los colores salen de los tokens del tema (bg-primary, text-muted-foreground, bg-destructive…), definidos en frontend/src/index.css. Si ninguno encaja, añade antes el token en index.css (claro y oscuro) y úsalo por su nombre. Si el literal tiene que quedarse (p. ej. un «#123» que no es un color), dilo y sigue."

jq -n --arg m "$mensaje" '{
  systemMessage: $m,
  hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $m }
}'
exit 0
