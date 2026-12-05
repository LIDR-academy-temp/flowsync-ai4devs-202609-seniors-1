#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA, sin bloquear (siempre exit 0), cuando lo que
# se acaba de escribir en frontend/src trae un color a pelo en vez de un valor
# con nombre. frontend/src/index.css queda fuera: es donde el valor literal sí
# se escribe. Mira el texto que entra, no el fichero entero:
#   - hexadecimales: #1d4ed8, #fff, también dentro de bg-[#1d4ed8]
#   - funciones de color con números: rgb(…), hsl(…), oklch(…)…
#   - clases de la paleta cruda de Tailwind: bg-blue-600, text-white…
#
# Lo que NO ve: colores por nombre (`color: 'red'`), los que llegan en una
# variable o se arman por partes, y lo que se escribe sin pasar por Write/Edit
# (`npx shadcn add`, un `sed` por Bash). Y avisa de más con un `#123` en un
# comentario, que tiene la misma forma que un color.
set -uo pipefail

entrada=$(cat)

f=$(jq -r '.tool_input.file_path // empty' <<<"$entrada")
src="${CLAUDE_PROJECT_DIR:-}/frontend/src"
case "$f" in
  "$src/index.css") exit 0 ;;
  "$src"/*) ;;
  *) exit 0 ;;
esac

colores=$(jq -r '.tool_input | .content // .new_string // empty' <<<"$entrada" | perl -ne '
  BEGIN { $paleta = "slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose" }
  $vistos{$&} = 1 while /
      (?<![&.\w]) \# (?: [0-9a-fA-F]{8} | [0-9a-fA-F]{6} | [0-9a-fA-F]{3,4} ) (?![\w-])
    | (?<![\w-]) (?: rgba? | hsla? | hwb | lab | lch | oklab | oklch ) \( \s* [\d.] [^)]* \)?
    | (?<![\w-]) [a-z] [a-z-]* - (?: (?:$paleta) - (?: 50 | [1-9]00 | 950 ) | black | white ) (?![\w-])
  /gx;
  END { print join(", ", sort keys %vistos) }
')
[ -n "$colores" ] || exit 0

aviso="AVISO de colores-a-pelo.sh: en ${f#"${CLAUDE_PROJECT_DIR}"/} se ha escrito color a pelo: ${colores}. Los colores se usan por su valor con nombre (bg-primary, text-muted-foreground…); si hace falta uno nuevo, se declara en frontend/src/index.css y se usa por su nombre. Es un aviso: no se ha bloqueado nada."

jq -n --arg aviso "$aviso" '{
  systemMessage: $aviso,
  hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $aviso }
}'
exit 0
