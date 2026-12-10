#!/usr/bin/env bash
# PostToolUse (Write|Edit): AVISA (exit 2) cuando un archivo de
# .github/workflows/ queda inválido según actionlint.
#
# Comprueba con `make ci-lint`, EXACTAMENTE el mismo comando que corre el
# trabajo `lint-workflows` de .github/workflows/ci.yml: lo que este hook da por
# bueno es lo que el pipeline da por bueno, sin una segunda configuración que
# pueda divergir. Es la mitad local del guardarraíl; la otra mitad es el
# pipeline.
#
# AVISA, NO BLOQUEA. En PostToolUse la herramienta ya ha escrito el archivo, así
# que el exit 2 no deshace nada: solo le pone el mensaje delante a quien escribió
# para que lo arregle antes de que el workflow salga de esta máquina.
#
# Cualquier archivo fuera de .github/workflows/: sale con 0 sin decir nada.
#
# ESTO ES UNA RED, NO UN CANDADO. Lo que NO ve:
#   - Lo que se cambie fuera de Claude (el editor, `sed`, un `git checkout`).
#   - Errores que solo aparecen al ejecutar en GitHub: secretos que no existen,
#     permisos que el repositorio no concede, una acción que falla por dentro.
#   - `make ci-lint` valida TODOS los workflows: si el que falla es otro, el
#     aviso sale igual, con lo que dijo actionlint para que se vea cuál es.
#   - Sin Docker en marcha, `make ci-lint` falla por eso y el aviso lo dice:
#     no es un workflow mal escrito, es que no se pudo comprobar.
set -uo pipefail

entrada=$(cat)

archivo=$(printf '%s' "$entrada" | jq -r '.tool_response.filePath // .tool_input.file_path // empty')
[ -n "$archivo" ] || exit 0

proyecto="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# Solo .github/workflows/.
case "$archivo" in
  "$proyecto"/.github/workflows/*) ;;
  *) exit 0 ;;
esac

salida=$(cd "$proyecto" && make ci-lint 2>&1)
[ $? -ne 0 ] || exit 0

{
  echo "AVISO de workflow-valido.sh en ${archivo#"$proyecto"/}:"
  echo "\`make ci-lint\` (actionlint, el mismo comando que el trabajo lint-workflows de ci.yml) ha fallado:"
  echo ""
  printf '%s\n' "$salida"
  echo ""
  echo "Por qué: un workflow inválido no se descubre hasta que GitHub intenta ejecutarlo, y entonces falla en el remoto, con el pull request ya abierto."
  echo "Qué hacer: corrige lo que señala actionlint y vuelve a guardar el archivo. Si el fallo es de Docker y no del workflow, arranca Docker y ejecuta \`make ci-lint\`. Esto avisa, no bloquea."
} >&2
exit 2
