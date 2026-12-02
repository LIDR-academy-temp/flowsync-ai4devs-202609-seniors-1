#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA, no bloquea, cuando un archivo de
# `frontend/src/` queda con un color escrito a pelo en lugar de un valor con
# nombre de `src/index.css` (`bg-primary`, `text-muted-foreground`...). Sale
# siempre con 0 y devuelve el aviso al agente (`additionalContext`) y a la
# persona (`systemMessage`). `frontend/src/index.css` queda fuera: es la capa
# donde el valor literal sí se escribe.
#
# Qué caza (lo mismo que se contó como «a pelo» en HALLAZGOS.md):
#   - hexadecimales:            #1D4ED8, #fff, bg-[#1D4ED8]
#   - paleta cruda de Tailwind: bg-blue-600, hover:text-red-500/50
#   - funciones de color:       rgb(), hsl(), oklch()...
#
# ESTO ES UNA RED, NO UN CANDADO, Y SOLO VE LO MECÁNICO. Lo que NO ve:
#   - Colores con nombre: `bg-white`, `text-black`, `color: 'red'`. Se dejan
#     fuera a propósito: la pieza de shadcn `button.tsx` ya trae `text-white`.
#   - Si el valor con nombre elegido es el adecuado (`bg-primary` donde tocaba
#     `bg-destructive`): usar un token y usar el correcto no es lo mismo.
#   - Si la pieza debía salir del catálogo en vez de dibujarse a mano (un `div`
#     con `rounded-lg border` en lugar de `Card`): eso no es un color.
#   - Colores que se arman en tiempo de ejecución (`` `bg-${color}-600` ``) o
#     que vienen de otro archivo, de una variable o de un estilo en línea.
#   - Archivos que no pasan por Write/Edit (`sed -i`, `npx shadcn add`, `git
#     checkout`): solo mira lo que el agente escribe con sus herramientas.
#   - Falsos positivos posibles: un `#fade` o `#bad` en un texto se lee como
#     hexadecimal. Avisa, no bloquea, precisamente por eso.
set -uo pipefail

entrada=$(cat)
f=$(printf '%s' "$entrada" | jq -r '.tool_response.filePath // .tool_input.file_path // empty')
[ -n "$f" ] || exit 0

raiz="${CLAUDE_PROJECT_DIR:-}"
[ -n "$raiz" ] || exit 0

# Solo frontend/src/, y fuera index.css.
case "$f" in
  "$raiz"/frontend/src/index.css) exit 0 ;;
  "$raiz"/frontend/src/*) ;;
  *) exit 0 ;;
esac
[ -f "$f" ] || exit 0

hex='(^|[^[:alnum:]_&])#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})([^[:alnum:]_]|$)'
paleta='(^|[^[:alnum:]_-])(bg|text|border|border-[trblxyse]|ring|ring-offset|from|to|via|fill|stroke|outline|divide|accent|shadow|decoration|caret|placeholder)-(red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|slate|gray|zinc|neutral|stone)-[0-9]{2,3}([^[:alnum:]_]|$)'
funcion='(^|[^[:alnum:]_-])(rgb|rgba|hsl|hsla|oklch|oklab|lab|lch|hwb)\('

hallazgos=$(grep -nIE -e "$hex" -e "$paleta" -e "$funcion" "$f" 2>/dev/null | head -10)
[ -n "$hallazgos" ] || exit 0

rel="${f#"$raiz"/}"
aviso="AVISO de sin-colores-a-pelo.sh: ${rel} tiene colores escritos a pelo. En este proyecto los colores salen de los valores con nombre de frontend/src/index.css (bg-primary, text-muted-foreground, bg-destructive...), que aguantan un rediseño y el cambio a modo oscuro; uno escrito a pelo no. Líneas:
${hallazgos}
No se ha bloqueado nada. Sustituye cada uno por el valor con nombre que corresponda; si de verdad no hay ninguno, dilo en vez de dejarlo a pelo en silencio."

jq -n --arg aviso "$aviso" '{
  systemMessage: $aviso,
  hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $aviso }
}'
exit 0
