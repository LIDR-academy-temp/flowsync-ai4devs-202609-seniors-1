#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA, no bloquea, cuando lo que el agente acaba de
# escribir en frontend/src/ lleva un color a pelo:
#   - hexadecimal: #fff, #1e293b, #00000080
#   - función de color: rgb(), rgba(), hsl(), hsla(), hwb(), lab(), lch(),
#     oklab(), oklch()
#   - un color de la paleta de Tailwind en una clase: bg-red-500,
#     hover:text-slate-700, border-t-zinc-200, ring-white, text-black…
# Los colores salen de los tokens de frontend/src/index.css (bg-primary,
# text-muted-foreground, border-destructive…). index.css queda fuera: es la
# capa donde el valor literal sí se escribe.
#
# Solo mira lo que se acaba de escribir (`content` en Write, `new_string` en
# Edit), no el archivo entero: un color que ya estaba antes no vuelve a avisar
# cada vez que alguien toca otra línea del mismo archivo.
#
# ESTO ES UNA RED, NO UN CANDADO. Lo que NO ve:
#   - Los colores por su nombre CSS (`color: 'red'`, `fill="white"` en un SVG),
#     porque la lista es larga y choca con palabras corrientes.
#   - Lo que entra por Bash: `npx shadcn add`, `sed`, un heredoc, `cp`. Lo que
#     genera la CLI de shadcn no pasa por aquí.
#   - Un color armado en tiempo de ejecución (`bg-${color}-500`) o que viene de
#     una variable o de otro archivo.
# Y avisa de más con un ancla que parezca hexadecimal (`href="#add"`).
set -uo pipefail

entrada=$(cat)

archivo=$(printf '%s' "$entrada" | jq -r '.tool_input.file_path // empty')
case "$archivo" in
  "$CLAUDE_PROJECT_DIR"/frontend/src/index.css) exit 0 ;;
  "$CLAUDE_PROJECT_DIR"/frontend/src/*) ;;
  *) exit 0 ;;
esac

escrito=$(printf '%s' "$entrada" | jq -r '.tool_input.content // .tool_input.new_string // empty')
[ -n "$escrito" ] || exit 0

# Límite de palabra a mano en vez de \b, que grep -E no garantiza en macOS.
antes='(^|[^[:alnum:]_-])'
hex='#([[:xdigit:]]{8}|[[:xdigit:]]{6}|[[:xdigit:]]{3,4})([^[:alnum:]_-]|$)'
# En un valor entre corchetes de Tailwind el `_` hace de espacio: bg-[oklch(0.5_0_0)].
funcion="(^|[^[:alnum:]-])(rgba?|hsla?|hwb|lab|lch|oklab|oklch)\("
utilidad='(bg|text|border(-[xytrblse])?|ring|ring-offset|outline|decoration|divide|fill|stroke|from|via|to|shadow|inset-shadow|accent|caret|placeholder)'
paleta='(slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|mauve|olive|mist|taupe)-[0-9]{2,3}|white|black'
tailwind="${antes}${utilidad}-(${paleta})([^[:alnum:]_-]|$)"

# Se parte por los separadores antes de buscar: grep -o no solapa coincidencias,
# y el espacio que cierra `bg-red-500` ya no serviría de límite para la clase
# de al lado (`bg-red-500 text-white` solo avisaría de la primera).
encontrados=$(printf '%s\n' "$escrito" |
  tr -s " \t\"'\`{}<>=;," '\n' |
  grep -Eo "${hex}|${funcion}|${tailwind}" |
  sed -E 's/^[^[:alnum:]#]+//; s/[^[:alnum:]()-]+$//; s/\($/()/' |
  sort -u | paste -sd ',' - | sed 's/,/, /g')
[ -n "$encontrados" ] || exit 0

ruta=${archivo#"$CLAUDE_PROJECT_DIR"/}
aviso="Color a pelo en ${ruta}: ${encontrados}. Los colores salen de los tokens de frontend/src/index.css (bg-primary, text-muted-foreground, border-destructive…); si falta el que necesitas, se añade allí como token y se usa por su nombre."

jq -n --arg aviso "$aviso" '{
  systemMessage: $aviso,
  hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $aviso }
}'
exit 0
