#!/usr/bin/env bash
# PostToolUse (Write|Edit|MultiEdit): AVISA, sin bloquear, cuando lo que se
# acaba de escribir en frontend/src/ trae un color a pelo:
#   - un hexadecimal (#rgb, #rgba, #rrggbb, #rrggbbaa), también dentro de una
#     clase arbitraria como `bg-[#ff0000]`;
#   - una clase de la paleta cruda de Tailwind (`bg-red-500`, `hover:text-zinc-900`,
#     `border-sky-300/50`, `text-white`, `bg-black`…).
# frontend/src/index.css queda fuera: ahí es donde el valor literal se escribe,
# como definición de un token.
#
# Solo mira el texto NUEVO (el `content` de Write, el `new_string` de Edit, los
# `new_string` de MultiEdit), no el fichero entero: tocar una línea de un
# fichero que ya tuviera un color no avisa por el color viejo.
#
# Nunca bloquea: sale siempre con 0. El aviso va en JSON, a Claude por
# `additionalContext` y a la persona por `systemMessage`. La herramienta ya se
# ha ejecutado, así que el aviso llega después de la escritura.
#
# ESTO ES UNA RED, NO UN CANDADO. Lo que NO ve:
#   - Lo que no entra por Write/Edit: `npx shadcn add`, un `sed` o un `cat >`
#     por Bash, un fichero copiado. Lo que genera la CLI de shadcn trae sus
#     propias clases (p. ej. `text-white` en `ui/button.tsx`) y no se toca.
#   - Colores que no son hexadecimales ni de paleta: `rgb()`, `hsl()`,
#     `oklch()`, nombres CSS (`red`, `tomato`) en un `style={{ ... }}`.
#   - Clases armadas por partes (`bg-${color}-500`) o que vienen de una variable.
#   - Si el token elegido es el adecuado: `bg-destructive` para algo que no es
#     destructivo pasa limpio. Eso lo dice la regla de CLAUDE.md, no este hook.
# Y puede avisar de más: un `#add` o `#123` en un comentario o en un `href`
# tiene forma de hexadecimal. Como solo avisa, se prefiere eso a callarse.
set -uo pipefail

entrada=$(cat)

ruta=$(printf '%s' "$entrada" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -n "$ruta" ] || exit 0

raiz="${CLAUDE_PROJECT_DIR:-$(pwd)}"
relativa="${ruta#"$raiz"/}"

case "$relativa" in
  frontend/src/index.css) exit 0 ;;
  frontend/src/*) ;;
  *) exit 0 ;;
esac

texto=$(printf '%s' "$entrada" | jq -r '
  [ .tool_input.content, .tool_input.new_string, (.tool_input.edits[]?.new_string) ]
  | map(select(. != null)) | join("\n")
' 2>/dev/null)
[ -n "$texto" ] || exit 0

# Un trozo por línea, cortando por espacios, comillas, llaves, paréntesis y
# signos de JSX. Así dos clases seguidas (`bg-red-500 text-zinc-900`) caen en
# líneas distintas y `grep -o` no se come el separador que necesita la segunda.
trozos=$(printf '%s\n' "$texto" | tr -s " \t\"'\`{}()<>,;=" '\n')

# Hexadecimal: 3, 4, 6 u 8 cifras, sin ser parte de una palabra ni de una
# entidad HTML (`&#123;`).
re_hex='(^|[^&[:alnum:]_])#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})([^[:alnum:]_-]|$)'

# Paleta cruda: utilidad de color + color de la paleta + tono, con opacidad
# opcional; o blanco/negro, que no llevan tono. Delante puede ir una variante
# (`hover:`, `dark:`, `md:`) o un `!`: por eso el `:` y el `!` valen como borde.
utilidades='bg|text|border|border-[xytrblse]|outline|ring|ring-offset|inset-ring|shadow|inset-shadow|drop-shadow|divide|fill|stroke|from|via|to|accent|caret|decoration|placeholder'
colores='slate|gray|zinc|neutral|stone|mauve|olive|mist|taupe|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose'
re_paleta="(^|[^[:alnum:]_-])(${utilidades})-((${colores})-(50|[1-9]00|950)|black|white)(/[0-9]+)?([^[:alnum:]_-]|$)"

limpiar() { sed -E 's/^[^#[:alpha:]]//; s/[^[:alnum:]/]$//'; }

hex=$(printf '%s\n' "$trozos" | grep -oE "$re_hex" | limpiar | sort -u | paste -sd ' ' -)
paleta=$(printf '%s\n' "$trozos" | grep -oE "$re_paleta" | limpiar | sort -u | paste -sd ' ' -)

[ -n "$hex$paleta" ] || exit 0

aviso="AVISO de colores-a-pelo.sh en ${relativa}:"
[ -n "$hex" ] && aviso+=$'\n'"  - hexadecimal: ${hex}"
[ -n "$paleta" ] && aviso+=$'\n'"  - paleta cruda de Tailwind: ${paleta}"
aviso+=$'\n'"Los colores salen de los tokens de frontend/src/index.css (bg-primary, text-muted-foreground, bg-destructive…). Si ninguno sirve, añade el token allí y úsalo por su nombre. Si el color es intencionado, déjalo y explica por qué al cerrar la tarea. No es un bloqueo: el fichero ya está escrito."

jq -n --arg aviso "$aviso" '{
  systemMessage: $aviso,
  hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $aviso }
}'
exit 0
