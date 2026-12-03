#!/usr/bin/env bash
# PostToolUse (Write|Edit): avisa de colores literales en frontend/src/ sin bloquear.
set -uo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
project_dir=${CLAUDE_PROJECT_DIR:-$(cd -- "$script_dir/../.." && pwd)}

payload=$(cat)
file_path=$(printf '%s' "$payload" | node -e '
let input = ""
process.stdin.setEncoding("utf8")
process.stdin.on("data", (chunk) => { input += chunk })
process.stdin.on("end", () => {
  try {
    const event = JSON.parse(input)
    const path = event.tool_response?.filePath
      ?? event.tool_response?.file_path
      ?? event.tool_input?.file_path
      ?? ""
    process.stdout.write(typeof path === "string" ? path : "")
  } catch {}
})
' 2>/dev/null) || exit 0

case "$file_path" in
  frontend/src/*) file_path="$project_dir/$file_path" ;;
  "$project_dir"/frontend/src/*) ;;
  *) exit 0 ;;
esac

[[ "$file_path" == "$project_dir/frontend/src/index.css" ]] && exit 0
[[ -f "$file_path" ]] || exit 0

raw_color_pattern='#[[:xdigit:]]{3,8}|(bg|text|border|ring|outline|fill|stroke|decoration|shadow|from|via|to)-(slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose)-(50|100|200|300|400|500|600|700|800|900|950)|(bg|text|border|ring|outline|fill|stroke|decoration|shadow)-(black|white)'
matches=$(grep -Ein -o "$raw_color_pattern" "$file_path" 2>/dev/null || true)

if [[ -n "$matches" ]]; then
  printf 'Aviso: hay colores escritos directamente en %s:\n%s\n' "$file_path" "$matches" >&2
  printf 'Usa los valores con nombre del proyecto cuando encajen; este aviso no bloquea el cambio.\n' >&2
fi

exit 0
