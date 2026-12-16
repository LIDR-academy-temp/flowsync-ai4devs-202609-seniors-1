---
name: commit
description: Genera y crea un commit con formato Conventional Commits, tipo(scope): descripción, a partir únicamente de los cambios ya preparados (staged). Nunca añade, quita ni modifica archivos del índice. Úsala cuando el usuario pida "haz commit", "commitea lo preparado" o invoque /commit.
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git commit:*)
---

# Commit convencional de los cambios preparados

## Regla principal

Trabaja **solo con lo que ya está en el índice**. Está prohibido:

- `git add`, `git rm`, `git mv`, `git restore`, `git reset`, `git stash` o cualquier otro comando que cambie el índice o el árbol de trabajo.
- `git commit -a`, `git commit --all`, `git commit <rutas>` o `--amend`.
- Editar archivos para "arreglar" algo antes del commit.

Si falta algo en el índice, díselo al usuario y que lo prepare él.

## Pasos

1. **Comprobar que hay algo preparado.**
   Ejecuta `git diff --cached --name-status`. Si la salida está vacía, dile al usuario que no hay cambios preparados y **termina** sin hacer commit.

2. **Revisar el índice.**
   - Si aparece algún `desktop.ini` preparado, **no hagas el commit**: avisa al usuario de que lo saque del índice (este repositorio nunca debe versionarlos, ver `CLAUDE.md`).
   - Avisa también, sin bloquear el commit, si ves algo que parezca un secreto (`.env`, claves, tokens).

3. **Leer los cambios.**
   Ejecuta `git diff --cached --stat` y `git diff --cached`. Si el diff es muy grande, léelo por archivos (`git diff --cached -- <ruta>`). Basa el mensaje **solo** en este diff. No tengas en cuenta los cambios sin preparar ni los archivos sin seguimiento.

4. **Ver el estilo del repositorio.**
   Ejecuta `git log --oneline -15` para ver qué scopes y qué idioma se usan. En este repositorio los mensajes van en **español** (p. ej. `docs(s1): enunciado del ejercicio ...`).

5. **Redactar el mensaje.**

   ```
   tipo(scope): descripción

   [cuerpo opcional]
   ```

   - **tipo**, uno de: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
   - **scope**: la zona afectada, en minúsculas y corto. Usa `frontend` o `backend`, o algo más concreto como `auth`, `skills` o `deps`. Si los cambios tocan varias zonas sin una dominante, quita el scope (`tipo: descripción`).
   - **descripción**: en imperativo o presente, en minúscula, sin punto final y de unos 72 caracteres como máximo en la primera línea. Explica el qué y el porqué, no repitas los nombres de los archivos.
   - **Cambio incompatible**: añade `!` (`feat(api)!: ...`) y un pie `BREAKING CHANGE: ...`.
   - **Cuerpo**: solo si aporta contexto que no se deduce del título, con líneas de unos 72 caracteres. Si los cambios mezclan propósitos claramente distintos, menciónalo y sugiere al usuario dividirlos en varios commits, pero no lo hagas tú.
   - Añade al final las líneas de atribución que pida el entorno, si las hay.

6. **Crear el commit.**
   Usa un heredoc para conservar el formato:

   ```bash
   git commit -F - <<'EOF'
   tipo(scope): descripción

   cuerpo opcional
   EOF
   ```

   No uses `--no-verify`. Si un hook falla, muestra el error y detente. No modifiques archivos para que pase.

7. **Confirmar.**
   Ejecuta `git log -1 --stat` y muestra al usuario el hash y el mensaje del commit creado.
