#!/usr/bin/env bash
# PostToolUse (Write|Edit|MultiEdit): AVISA, no bloquea, cuando lo que se acaba
# de escribir en frontend/src/ trae un color a pelo en vez de un valor con
# nombre de frontend/src/index.css:
#   - hexadecimales: #fff, #1D4ED8, #1d4ed8cc (también dentro de bg-[#...])
#   - funciones de color: rgb(), rgba(), hsl(), hsla(), oklch(), oklab(),
#     lab(), lch(), hwb(), color()
#   - clases de paleta cruda de Tailwind: bg-blue-600, hover:text-red-500/80,
#     border-white, text-black...
# frontend/src/index.css queda fuera: es la capa donde el valor literal SÍ se
# escribe, para darle nombre.
#
# Solo mira el texto NUEVO (content de Write, new_string de Edit/MultiEdit),
# no el fichero entero: tocar un fichero que ya traía un color a pelo no
# vuelve a avisar por él, solo por lo que se añade.
#
# ESTO ES UN AVISO, NO UN CANDADO. Lo que NO ve:
#   - Lo que no entra por Write/Edit: un `sed` o un `cat >` por Bash, un
#     `npx shadcn add` que genera ficheros, un `git checkout` o un merge.
#   - Colores por nombre de CSS (`color: 'red'`, `fill="tomato"`) o armados en
#     tiempo de ejecución (`bg-${color}-500`, una variable que vale '#fff').
#   - Ficheros fuera de frontend/src/ (estilos en frontend/index.html, por ej.).
#   - Si un valor con nombre es el CORRECTO: `bg-destructive` en un botón que
#     no destruye nada pasa limpio. Eso no es mecánico: lo dice la regla de
#     CLAUDE.md sobre de dónde sale una pieza nueva, no este script.
#   - Falsos positivos posibles: un `#123` en un comentario (una incidencia)
#     se lee como hexadecimal.
set -uo pipefail

input=$(cat)

file=$(jq -r '.tool_response.filePath // .tool_input.file_path // empty' <<<"$input")
[ -n "$file" ] || exit 0

src="${CLAUDE_PROJECT_DIR:-$PWD}/frontend/src/"
case "$file" in
  "$src"index.css) exit 0 ;;
  "$src"*) ;;
  *) exit 0 ;;
esac
case "$file" in
  *.ts | *.tsx | *.js | *.jsx | *.css) ;;
  *) exit 0 ;;
esac

# Lo nuevo: el contenido de Write, o los new_string de Edit / MultiEdit.
nuevo=$(jq -r '
  .tool_input
  | if .content != null then .content
    elif .new_string != null then .new_string
    elif .edits != null then ([.edits[].new_string] | join("\n"))
    else empty end
' <<<"$input")
[ -n "$nuevo" ] || exit 0

palette='slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose'
props='bg|text|border|border-[xytrblse]|ring|ring-offset|outline|fill|stroke|from|via|to|divide|placeholder|shadow|accent|caret|decoration'

hallazgos=$(
  {
    grep -oE '#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})\b' <<<"$nuevo"
    grep -oiE '\b(rgba?|hsla?|oklch|oklab|lab|lch|hwb|color)\(' <<<"$nuevo"
    grep -oE "(^|[[:space:]\"'\`{:])([a-z0-9-]+:)*($props)-(($palette)-[0-9]{2,3}|white|black)(/[0-9]+)?\b" <<<"$nuevo" |
      sed -E "s/^[[:space:]\"'\`{:]//"
  } | sort -u
)
[ -n "$hallazgos" ] || exit 0

rel="${file#"${CLAUDE_PROJECT_DIR:-$PWD}/"}"
lista=$(printf '%s\n' "$hallazgos" | sed 's/^/  - /')

mensaje="AVISO colores-a-pelo.sh: $rel trae colores escritos a pelo:
$lista
En frontend/src/ el color sale de los valores con nombre de frontend/src/index.css (bg-primary, text-muted-foreground, bg-destructive...). Si ninguno encaja, el valor nuevo se declara primero en index.css con su nombre y luego se usa por ese nombre. Esto es un aviso: no se ha deshecho nada."

jq -n --arg m "$mensaje" '{
  systemMessage: $m,
  hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $m }
}'
exit 0
