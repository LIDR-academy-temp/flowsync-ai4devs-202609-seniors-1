#!/usr/bin/env bash
# PostToolUse (Write|Edit|MultiEdit): AVISA, sin bloquear, cuando lo que se
# acaba de escribir en frontend/src/ trae un color fuera de los valores con
# nombre de frontend/src/index.css. index.css se excluye: es justo donde viven.
#
# Qué mira: solo el texto NUEVO de la llamada (`content` en Write, `new_string`
# en Edit y en cada edición de MultiEdit), no el archivo entero. Así un color
# que ya estaba antes no avisa en cada edición del mismo archivo.
#
# Qué detecta (los mismos patrones que la medición del módulo 12):
#   - Hexadecimales: #rgb, #rgba, #rrggbb, #rrggbbaa (también dentro de una
#     clase arbitraria como bg-[#1D4ED8] o de un style={{ color: '#fff' }}).
#   - Funciones de color: rgb( rgba( hsl( hsla( oklch( oklab( lab( lch( hwb(
#     color-mix(
#   - Clases de paleta cruda de Tailwind: utilidad de color (bg, text, border,
#     border-t/r/b/l/x/y, ring, ring-offset, from, via, to, fill, stroke,
#     outline, divide, shadow, accent, caret, decoration, placeholder) + color
#     de la paleta (slate…rose, black, white), con tono y opacidad opcionales
#     y con cualquier prefijo de variante (hover:, dark:, md:…).
#
# ESTO ES UN AVISO, NO UN CANDADO. Lo que NO ve:
#   - Lo que se escribe por Bash (sed, heredoc, `npx shadcn add`, un script):
#     no pasa por Write/Edit. Un componente traído con el CLI de shadcn entra
#     sin aviso aunque traiga paleta cruda (button.tsx trae `text-white`).
#   - Nombres de color CSS sueltos (`color: 'red'`, `fill="white"`,
#     `currentColor`), variables CSS que no son de index.css, y clases armadas
#     en tiempo de ejecución (`bg-${color}-500`).
#   - Colores en archivos fuera de frontend/src/ (index.html, public/, SVG
#     sueltos).
# Y puede dar falsos positivos: un texto como «#123» o «#fade» en una cadena
# o un comentario se lee como hexadecimal.
set -uo pipefail

input=$(cat)
file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
[ -n "$file" ] || exit 0

case "$file" in
  "${CLAUDE_PROJECT_DIR:-}"/frontend/src/index.css | */frontend/src/index.css) exit 0 ;;
  "${CLAUDE_PROJECT_DIR:-}"/frontend/src/* | frontend/src/*) ;;
  *) exit 0 ;;
esac

added=$(printf '%s' "$input" | jq -r '
  .tool_input.content // empty,
  .tool_input.new_string // empty,
  (.tool_input.edits // [] | .[].new_string // empty)')
[ -n "$added" ] || exit 0

LIT='#[0-9a-fA-F]{3,8}\b|\b(rgba?|hsla?|oklch|oklab|lab|lch|hwb|color-mix)\('
PAL='\b(bg|text|border|border-[trblxy]|ring|ring-offset|from|via|to|fill|stroke|outline|divide|shadow|accent|caret|decoration|placeholder)-(slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|black|white)(-[0-9]{2,3})?(/[0-9]+)?\b'

hits=$(printf '%s\n' "$added" | grep -oE "$LIT|$PAL" | sort -u | tr '\n' ' ')
[ -n "$hits" ] || exit 0

rel=${file#"${CLAUDE_PROJECT_DIR:-}"/}
msg="AVISO colores-fuera-del-catalogo: en $rel acabas de escribir colores que no salen de los valores con nombre de frontend/src/index.css: ${hits}. Usa los tokens (bg-primary, text-muted-foreground, border-border, text-destructive…) o, si falta uno, decláralo en index.css. Si es intencionado, dilo al cerrar la tarea. No se ha bloqueado nada."

jq -n --arg msg "$msg" '{
  systemMessage: $msg,
  hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $msg }
}'
exit 0
