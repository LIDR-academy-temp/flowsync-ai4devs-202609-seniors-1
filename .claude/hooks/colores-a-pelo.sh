#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA, sin bloquear, cuando un archivo de
# `frontend/src/` queda con un color escrito a pelo:
#   - hexadecimal: #1D4ED8, #fff, #00000080 (también dentro de `bg-[#...]`)
#   - clase de paleta cruda de Tailwind: bg-blue-600, hover:text-slate-500,
#     border-red-200/50, bg-white, text-black...
# `frontend/src/index.css` queda fuera: es justo donde viven los tokens.
#
# Por qué avisa y no bloquea: el archivo ya está escrito cuando corre (es
# PostToolUse) y puede haber un caso legítimo. El aviso le llega a Claude como
# contexto para que lo cambie por un token (`bg-primary`, `text-muted-foreground`,
# `border-border`, `text-destructive`...) o un componente de
# `frontend/src/components/ui/`, y a la persona como mensaje en pantalla.
#
# ESTO ES UNA RED, NO UN CANDADO. Lo que NO ve:
#   - Colores en otros formatos: rgb(), hsl(), oklch(), nombres CSS (`red`) o
#     estilos en línea con variables que no sean de la paleta.
#   - Clases armadas por partes (`bg-${color}-600`) o que vienen de fuera del
#     archivo (constantes importadas, datos).
#   - Lo que se escriba sin pasar por Write/Edit (Bash, sed, un generador).
# Mira el archivo entero tras la edición, así que también avisa de colores que
# ya estaban antes; eso es deliberado: si tocas el archivo, lo dejas limpio.
set -uo pipefail

entrada=$(cat)
f=$(printf '%s' "$entrada" | node -e '
  let s = ""; process.stdin.on("data", c => s += c).on("end", () => {
    try { const j = JSON.parse(s);
      process.stdout.write((j.tool_response && j.tool_response.filePath) || (j.tool_input && j.tool_input.file_path) || "");
    } catch { }
  });' 2>/dev/null)
[ -n "$f" ] || exit 0
[ -f "$f" ] || exit 0

# Normaliza la ruta (Windows trae barras invertidas y la unidad en cualquier caja).
norm=$(printf '%s' "$f" | tr '\\' '/' | tr '[:upper:]' '[:lower:]')
case "$norm" in
  */frontend/src/index.css) exit 0 ;;
  */frontend/src/*) ;;
  *) exit 0 ;;
esac

hex='(^|[^[:alnum:]_&])#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})([^[:alnum:]_-]|$)'
paleta='slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose'
utilidad='bg|text|border|border-[trblxyse]|ring|ring-offset|outline|fill|stroke|from|via|to|divide|placeholder|accent|caret|decoration|shadow|inset-shadow'
tw="(^|[^[:alnum:]_-])($utilidad)-(($paleta)-(50|[1-9]00|950)|black|white)(/[0-9]+)?([^[:alnum:]_-]|$)"

hallazgos=$(grep -nE "$hex|$tw" "$f" | cut -c1-200 | head -n 15)
[ -n "$hallazgos" ] || exit 0

total=$(grep -cE "$hex|$tw" "$f")
rel=${f#"${CLAUDE_PROJECT_DIR:-}"}

AVISO="AVISO de colores-a-pelo.sh (no bloquea): $rel tiene $total línea(s) con colores escritos a pelo (hex o paleta cruda de Tailwind).
Cámbialos por los tokens de frontend/src/index.css (bg-primary, text-primary-foreground, bg-muted, text-muted-foreground, border-border, text-destructive...) o usa un componente de frontend/src/components/ui/. Si falta un token, se añade en index.css, no se escribe el color en el componente.
$hallazgos" node -e '
  const m = process.env.AVISO;
  process.stdout.write(JSON.stringify({
    systemMessage: m.split("\n")[0],
    hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: m }
  }));'
exit 0
