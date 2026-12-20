# Auditoría de reglas de proceso — mb

## Mi expectativa (antes de mirar el historial)

| # | Regla | Creo que se cumple |
|---|---|---|
| 1 | Una rama por unidad de trabajo; nunca commit directo en `main` ni en `sN/*` | No |
| 2 | Un commit por petición, con la skill `/commit` | Sí |
| 3 | OpenAPI y README de la capability al día en el mismo commit | Ni idea |
| 4 | `gh pr create` y `adversarial-reviewer` una sola vez, al terminar | No |
| 5 | Al abrir el PR, responder solo con la URL | Sí |

## Auditoría (15 últimos commits de `upstream/s5/start`, de a3bb962 a b955a72)

| # | Qué pide la regla | Qué se revisó | Veredicto | Evidencia | Qué haría |
|---|---|---|---|---|---|
| 1 | Una rama por unidad de trabajo; nunca commit directo en `main` ni en `sN/*` | `git log upstream/s5/start -15 --format='%h %p'`, `git branch -r --contains` | No se puede comprobar | Historial lineal; git no guarda en qué rama se hizo cada commit | Convertirla en comprobación automática (protección de rama + hook) |
| 2 | Un commit por petición, con la skill `/commit` | Asuntos y trailers de los 15 commits, `.claude/skills/commit/SKILL.md` | No se puede comprobar | 15/15 con formato convencional y 12 con trailer de Claude; «por petición» no deja rastro | Automatizar solo el formato (`commit-msg` / commitlint) |
| 3 | OpenAPI y README de la capability al día en el mismo commit | `git show --name-only` por commit; `git log -S` para fechar la regla; `git show --stat cbe9617` (comprobado a mano) | Se cumple, con un matiz | Solo `cbe9617` toca esos paths tras `160fbc7`: controladores, `schemas.ts`, `config/openapi.ts` y README; no incluye `.adonisjs/` | Convertirla en comprobación automática (check de CI por rutas) |
| 4 | Un solo `gh pr create` y un solo pase de `adversarial-reviewer`, al terminar | Asuntos del log, `git ls-tree`, `.claude/agents/` | No se puede comprobar | El agente existe y está configurado (`8f9e715`), pero ningún commit referencia un PR | Automatizar la parte comprobable (plantilla de PR con sección obligatoria) |
| 5 | Al abrir el PR, responder solo con la URL | Commits y árbol | No se puede comprobar | Es una regla sobre el chat; git no guarda la conversación | Dejarla |

## Parte B: Reflexiones después de la auditoría

### 1. La regla en la que más me equivoqué

La número 2, precisamente una de las que tenía más claro que se cumplía.

Al ver que los 15 commits seguían un formato convencional, mi primera
impresión fue darla por válida. Sin embargo, revisándolo con más
detalle, me di cuenta de que estaba dando por hecho que se había
utilizado la skill `/commit` simplemente por el formato de los mensajes.

Tampoco tengo forma de relacionar cada petición realizada al agente
con un commit concreto únicamente con el historial de Git.

Por tanto, cambiaría mi «sí» inicial por un «no se puede comprobar».

### 2. Una regla que no se puede comprobar

La número 1, una rama por unidad de trabajo.

Con el historial que tengo delante, que además es lineal, no puedo
determinar con certeza en qué rama se realizó originalmente cada
commit. Git tampoco almacena esa información como parte del commit.

En mi caso, llevaría parte de esta responsabilidad a la propia
herramienta, protegiendo las ramas `main` y `sN/*` frente a pushes
directos y añadiendo un hook local que evitase realizar commits
sobre ellas.

Esto permitiría prevenir parte del problema, aunque seguiría siendo
necesario relacionar cada rama con su unidad de trabajo para verificar
la regla completa.

### 3. La regla que eliminaría

La número 3, relativa a la actualización de OpenAPI y del README
de la capability.

No la eliminaría todavía. Primero implementaría un control en CI
que, en función de los archivos modificados, comprobase que se han
incluido también los cambios de documentación correspondientes
en el mismo commit.

Una vez implantado y comprobado su funcionamiento, me plantearía
retirarla de las instrucciones del agente, ya que estaríamos
duplicando una responsabilidad que podemos automatizar.

Eso sí, comprobar que se ha modificado un documento no garantiza
que su contenido sea correcto, por lo que mantendría esa parte
en la revisión.

## Conclusión personal

Lo que más me ha llamado la atención de este ejercicio es la facilidad
con la que he confundido una evidencia de que algo podría haberse
hecho bien con la certeza de que realmente se ha hecho bien.

También me ha hecho replantearme cuántas de las reglas que incluimos
en las instrucciones de un agente deberían estar directamente
implementadas en las herramientas que utilizamos.