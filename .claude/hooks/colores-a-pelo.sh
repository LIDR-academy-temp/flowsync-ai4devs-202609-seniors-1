#!/usr/bin/env bash
# PostToolUse (Write|Edit): avisa, sin bloquear, cuando lo que se acaba de
# escribir en frontend/src/ trae un color a pelo: un hexadecimal (#abc,
# #aabbcc, #aabbccdd) o una clase de paleta cruda de Tailwind (bg-blue-600,
# text-red-500, border-gray-200…). white y black no cuentan.
# Solo mira el texto nuevo (el `content` de un Write, el `new_string` de un
# Edit), no el archivo entero, y deja fuera frontend/src/index.css, que es la
# capa donde el valor literal sí se escribe.
# El aviso sale por stdout como JSON con `additionalContext` y código 0: la
# edición ya hecha se queda y el texto llega al agente junto al resultado.
set -uo pipefail

entrada=$(cat)

archivo=$(printf '%s' "$entrada" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -n "$archivo" ] || exit 0

root="${CLAUDE_PROJECT_DIR:-}"
[ -n "$root" ] || root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0

case "$archivo" in
  "$root/frontend/src/index.css") exit 0 ;;
  "$root/frontend/src/"*) ;;
  *) exit 0 ;;
esac

texto=$(printf '%s' "$entrada" | jq -r '.tool_input.content // .tool_input.new_string // empty' 2>/dev/null)
[ -n "$texto" ] || exit 0

hallazgos=""

# Hexadecimales de 3, 6 u 8 cifras. Se quitan antes las entidades HTML
# (&#123;) y se exige que antes del # no haya letra, cifra, & ni guion.
hex=$(printf '%s\n' "$texto" \
  | sed -E 's/&#[0-9]+;//g' \
  | grep -oE '(^|[^[:alnum:]&_-])#[0-9a-fA-F]+' \
  | sed -E 's/^[^#]*#/#/' \
  | grep -xE '#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})' \
  | sort -u)

# Clases de paleta cruda de Tailwind: <utilidad>-<color>-<tono>. Se trocea el
# texto en palabras (así `hover:bg-blue-600/50` da `bg-blue-600`) y se mira
# cada una entera.
paleta='slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose'
clases=$(printf '%s\n' "$texto" \
  | tr -c '[:alnum:]_-' '\n' \
  | grep -E "^[a-z]+(-[a-z]+)*-(${paleta})-(50|[1-9]00|950)$" \
  | sort -u)

for h in $hex $clases; do
  hallazgos="${hallazgos:+$hallazgos, }$h"
done

[ -n "$hallazgos" ] || exit 0

relativo="${archivo#"$root"/}"
mensaje="Aviso de .claude/hooks/colores-a-pelo.sh: en ${relativo} se acaba de escribir un color a pelo: ${hallazgos}. Los colores salen de los valores con nombre de frontend/src/index.css (clases como bg-primary, text-muted-foreground, border): usa uno de esos o, si falta, añádelo ahí en lugar de escribir el literal en el componente. La edición se ha hecho igualmente; este aviso no la bloquea."

jq -n --arg m "$mensaje" '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $m}}'
exit 0
