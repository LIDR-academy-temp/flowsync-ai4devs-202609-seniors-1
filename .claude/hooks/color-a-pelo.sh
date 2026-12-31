#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA cuando lo que se acaba de escribir en
# frontend/src/ trae un color literal. No bloquea: siempre sale con 0 y el aviso
# llega a Claude (additionalContext) y a la persona (systemMessage).
# frontend/src/index.css queda fuera: es la capa donde el valor literal sí se escribe.
#
# Mira solo el texto escrito (content / new_string), no el fichero entero, para
# no avisar de colores que ya estaban.
#
# Es una red, no un candado. No ve: lo escrito por Bash, los colores armados con
# variables o trozos de cadena, ni los nombres CSS (`red`) fuera de una
# propiedad de color (p. ej. dentro de `border: '1px solid red'`).
set -uo pipefail

entrada=$(cat)
fichero=$(printf '%s' "$entrada" | jq -r '.tool_input.file_path // empty')
root="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null)}"

case "$fichero" in
  "$root"/frontend/src/index.css) exit 0 ;;
  "$root"/frontend/src/*) ;;
  *) exit 0 ;;
esac

texto=$(printf '%s' "$entrada" | jq -r '.tool_input.content // .tool_input.new_string // empty')
[ -n "$texto" ] || exit 0

ini='(^|[^[:alnum:]_&-])'
fin='($|[^[:alnum:]_-])'

# #fff, #ffff, #ffffff, #ffffffff (también dentro de bg-[#fff]).
re_hex="${ini}#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})${fin}"
# rgb(), hsl(), oklch()... con un valor literal; rgb(var(--x)) no cuenta.
re_funcion="(^|[^[:alnum:]-])(rgba?|hsla?|hwb|lab|lch|oklab|oklch)\([[:space:]]*([0-9.]|from )[^)]*\)?"
# Clases de la paleta de Tailwind: bg-red-500, text-white, border-t-slate-200...
re_tailwind="(^|[^[:alnum:]_])(bg|text|border(-[trblxyse])?|ring(-offset)?|outline|fill|stroke|from|via|to|shadow|accent|caret|divide|decoration|placeholder)-(white|black|(slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose)-[0-9]{2,3})${fin}"
# color: 'red', fill="black"...
re_nombre="(color|Color|background|fill|stroke)[[:space:]]*[:=][[:space:]]*[{]?[\"']?(white|black|red|green|blue|yellow|orange|purple|pink|gray|grey)${fin}"

# Se doblan los espacios para que dos colores seguidos no compartan separador.
hallazgos=$(printf '%s\n' "$texto" \
  | sed 's/ /  /g' \
  | grep -oE -e "$re_hex" -e "$re_funcion" -e "$re_tailwind" -e "$re_nombre" \
  | sed -E "s/  +/ /g; s/^[^[:alnum:]#]+//; s/[[:space:]\"';,:}<\`\/]+$//; s/\]$//" \
  | sort -u | head -10 | paste -sd ';' - | sed 's/;/; /g')
[ -n "$hallazgos" ] || exit 0

rel="${fichero#"$root"/}"
jq -n --arg f "$rel" --arg h "$hallazgos" '{
  systemMessage: "Color a pelo en \($f): \($h)",
  hookSpecificOutput: {
    hookEventName: "PostToolUse",
    additionalContext: "AVISO de color-a-pelo.sh (no bloquea): en \($f) se ha escrito un color literal: \($h). Usa un token del tema (bg-primary, text-muted-foreground, var(--destructive)...). Si falta el token, decláralo en frontend/src/index.css."
  }
}'
exit 0
