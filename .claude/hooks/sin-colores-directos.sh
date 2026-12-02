#!/usr/bin/env bash
# PostToolUse (Write|Edit): avisa cuando lo que se acaba de escribir en
# `frontend/src/` trae un color directo en vez de un token del sistema de diseño:
#   - un hexadecimal (#rgb, #rgba, #rrggbb, #rrggbbaa)
#   - una clase de la paleta de Tailwind (bg-red-500, text-white, ...)
# `frontend/src/index.css` queda fuera: es donde se definen los valores.
#
# SOLO AVISA. Corre después de la escritura y siempre sale con 0.
#
# Lo que NO ve: lo que se escriba por Bash o fuera de Claude, ni los colores en
# `rgb()`, `hsl()`, `oklch()` o por nombre CSS (`red`). Y puede avisar de más
# con un texto que parezca un hexadecimal (un ancla `#add`, un «#123»).
set -uo pipefail

entrada=$(cat)
fichero=$(printf '%s' "$entrada" | jq -r '.tool_response.filePath // .tool_input.file_path // empty')
root="${CLAUDE_PROJECT_DIR:-}"
[ -n "$root" ] || root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0

case "$fichero" in
  "$root"/frontend/src/index.css) exit 0 ;;
  "$root"/frontend/src/*) ;;
  *) exit 0 ;;
esac
[ -f "$fichero" ] || exit 0

printf '%s' "$entrada" | jq -c --rawfile texto "$fichero" --arg ruta "${fichero#"$root"/}" '
  def colores:
    [ scan("(?<![A-Za-z0-9_&-])#(?:[0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})(?![A-Za-z0-9_-])"),
      scan("(?<![A-Za-z0-9_-])(?:bg|text|border(?:-[trblxyse])?|ring(?:-offset)?|outline|fill|stroke|from|via|to|decoration|divide|accent|caret|placeholder|shadow|inset-shadow|inset-ring|drop-shadow)-(?:(?:slate|gray|zinc|neutral|stone|taupe|mauve|mist|olive|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose)-(?:950|[1-9]00|50)|white|black)(?![A-Za-z0-9_-])")
    ];
  def veces($c): colores | map(select(. == $c)) | length;

  (.tool_input.new_string // .tool_input.content // "") as $nuevo
  | (.tool_input.old_string // "") as $viejo
  # Introducido = aparece más veces en lo nuevo que en lo que sustituye.
  | [ $nuevo | colores | unique[] | . as $c
      | select(($nuevo | veces($c)) > ($viejo | veces($c))) ] as $introducidos
  | select($introducidos | length > 0)
  | ($texto | split("\n") | to_entries) as $lineas
  | [ $introducidos[] as $c
      | [ $lineas[] | select(.value | colores | index([$c])) ] as $con
      # Se prefieren las líneas que vienen en lo escrito; si Prettier las ha
      # cambiado entretanto, se listan todas las que tengan ese color.
      | [ $con[] | select((.value | gsub("^\\s+|\\s+$"; "")) as $l | $nuevo | contains($l)) ] as $propias
      | (if ($propias | length) > 0 then $propias else $con end) as $elegidas
      | if ($elegidas | length) > 0
        then $elegidas[] | "  - \($ruta):\(.key + 1) → \($c)"
        else "  - \($ruta) → \($c)"
        end
    ] as $hallazgos
  | ("Aviso de sin-colores-directos.sh: color escrito directamente.\n"
     + ($hallazgos | join("\n"))
     + "\nUsa un token de frontend/src/index.css (bg-primary, text-muted-foreground, border-border…). El cambio se ha guardado: esto no bloquea.") as $aviso
  | { systemMessage: $aviso,
      hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $aviso } }
' || true

exit 0
