#!/usr/bin/env bash
# PostToolUse (Write|Edit): avisa cuando lo que se acaba de escribir en
# frontend/src/ trae un color a pelo en vez de un token del tema. No bloquea
# (el fichero ya está escrito): devuelve el aviso a Claude como contexto y lo
# enseña a la persona, para que se cambie por un token de src/index.css.
#
# Qué cuenta como color a pelo:
#   - hexadecimales: #fff, #ffffff, #ffffff80
#   - funciones de color: rgb(), rgba(), hsl(), hsla(), hwb(), lab(), lch(),
#     oklab(), oklch()
#   - clases de la paleta fija de Tailwind: bg-red-500, text-slate-900,
#     border-white, from-emerald-400/50…
#
# Qué NO mira, a propósito:
#   - src/index.css: es donde se definen los tokens, así que ahí los valores
#     tienen que ir a pelo.
#   - src/components/ui/: lo genera shadcn y no se edita a mano.
#   - Solo lo que trae esta escritura (`content` en Write, `new_string` en
#     Edit), no el fichero entero: un aviso por algo que ya estaba no ayuda.
#
# Lo que se le escapa: nombres de color CSS sueltos (`color: 'red'`), colores
# armados por concatenación o leídos de una variable, y lo que se escriba por
# Bash en vez de por Write/Edit. Es una red para el descuido, no un candado.
set -uo pipefail

entrada=$(cat)

ruta=$(printf '%s' "$entrada" | jq -r '.tool_input.file_path // .tool_response.filePath // empty')
[ -n "$ruta" ] || exit 0
ruta=${ruta//\\//}

case "$ruta" in
  */frontend/src/index.css | */frontend/src/components/ui/*) exit 0 ;;
  */frontend/src/*.tsx | */frontend/src/*.ts | */frontend/src/*.jsx | */frontend/src/*.js | */frontend/src/*.css) ;;
  *) exit 0 ;;
esac

texto=$(printf '%s' "$entrada" | jq -r '.tool_input.content // .tool_input.new_string // empty')
[ -n "$texto" ] || exit 0

paleta='slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose'
utilidades='bg|text|border|border-[trblxyse]|ring|ring-offset|outline|fill|stroke|from|via|to|divide|decoration|shadow|accent|caret|placeholder|inset-shadow|inset-ring'

# Se trocea el texto por separadores (espacios, comillas, llaves, corchetes,
# los `:` de las variantes como `hover:`…) y se mira cada trozo entero. Con un
# solo grep sobre el texto corrido, dos clases seguidas comparten el espacio
# del medio y la segunda se pierde.
re_hex='^#([[:xdigit:]]{8}|[[:xdigit:]]{6}|[[:xdigit:]]{3,4})$'
re_tailwind="^-?(${utilidades})-((${paleta})-[0-9]{2,3}|white|black)(/[0-9]+)?$"
re_funcion='(^|[^[:alnum:]_-])(rgba?|hsla?|hwb|lab|lch|oklab|oklch)\('

trozos=$(printf '%s\n' "$texto" | tr -s "[:space:]\"'\`{}<>=,;:()[]!" '\n')

hallazgos=$(
  {
    printf '%s\n' "$trozos" | grep -E -e "$re_hex" -e "$re_tailwind"
    printf '%s\n' "$texto" | grep -Eo "$re_funcion" | sed -E 's/^[^[:alpha:]]+//; s/\($/(…)/'
  } | sort -u
)

[ -n "$hallazgos" ] || exit 0

lista=$(printf '%s\n' "$hallazgos" | paste -sd ',' - | sed 's/,/, /g')
nombre=${ruta##*/frontend/}

aviso="Color a pelo en frontend/${nombre}: ${lista}. Los colores salen de los tokens del tema (src/index.css, bloques :root, .dark y @theme inline) y se usan con sus clases (bg-primary, text-muted-foreground…). Si no hay un token que sirva, se añade allí, con valor claro y oscuro, en vez de escribir el color en el componente."

jq -n --arg aviso "$aviso" --arg corto "Color a pelo en frontend/${nombre}: ${lista}" '{
  systemMessage: $corto,
  hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $aviso }
}'
exit 0
