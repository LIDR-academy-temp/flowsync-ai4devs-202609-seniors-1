#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA (exit 2) cuando un archivo de
# .github/workflows/ que se acaba de escribir deja los workflows inválidos para
# actionlint.
#
# Es la mitad local del guardarraíl del pipeline: corre `make ci-lint`, el MISMO
# comando que el trabajo `lint-workflows` de ci.yml, así que lo que avisa aquí
# es lo que fallaría allí, antes de que el cambio salga de esta máquina.
#
# AVISA, NO BLOQUEA. En PostToolUse la herramienta ya ha escrito el archivo, así
# que el exit 2 no deshace nada: solo le pone delante a quien escribió qué
# archivo tocó y qué dijo actionlint.
#
# Valida TODOS los workflows, no solo el tocado: es lo que hace `make ci-lint`.
# Un aviso puede venir de otro archivo que ya estaba mal; el mensaje lo dice.
#
# Lo que NO ve:
#   - Lo que se cambie fuera de Claude (el editor, `sed`, un `git checkout`).
#   - Si Docker no está levantado, `make ci-lint` falla por eso y el aviso trae
#     el error de Docker en vez del de actionlint.
set -uo pipefail

entrada=$(cat)

archivo=$(printf '%s' "$entrada" | jq -r '.tool_response.filePath // .tool_input.file_path // empty')
[ -n "$archivo" ] || exit 0

proyecto="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# Solo lo que está bajo .github/workflows/; cualquier otro, en silencio.
case "$archivo" in
  "$proyecto"/.github/workflows/*) ;;
  *) exit 0 ;;
esac

# `-color` es para la terminal; aquí se lee como texto, sin las secuencias ANSI.
salida=$(make -s -C "$proyecto" ci-lint 2>&1)
estado=$?
[ "$estado" -eq 0 ] && exit 0

{
  echo "AVISO de workflow-valido.sh tras tocar ${archivo#"$proyecto"/}:"
  echo "\`make ci-lint\` (actionlint sobre .github/workflows/) ha fallado con código $estado:"
  echo ""
  printf '%s\n' "$salida" | sed 's/\x1b\[[0-9;]*m//g'
  echo ""
  echo "Por qué: es el mismo comando que corre el trabajo \`lint-workflows\` de ci.yml; lo que falla aquí, falla en el pipeline."
  echo "Qué hacer: corrige lo que señala actionlint (puede estar en otro workflow, no solo en el que tocaste) y vuelve a ejecutar \`make ci-lint\`. Esto avisa, no bloquea."
} >&2
exit 2
