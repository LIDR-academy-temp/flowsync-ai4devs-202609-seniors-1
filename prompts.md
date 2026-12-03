## Prompt 1

**Modelo:** Opus 5.5M
**Herramienta:** Claude Code

```
Añade una barra de progreso sobre la pantalla de tareas, justo encima del listado, que muestre qué proporción de las tareas que se están viendo están en estado done.
```
**Qué salió: genero la barra solicitada, ** 

## Prompt 2

**Modelo:** Opus 5.5M
**Herramienta:** Claude Code

```
Revisa `.claude/hooks/migracion-con-vuelta.sh` y `.claude/settings.json` como modelo. Implementa dos mecanismos en el proyecto:
1. Crea un hook en `.claude/hooks/` y regístralo en `.claude/settings.json` que avise (sin bloquear la operación) cada vez que se escriba o edite un archivo dentro de `frontend/src/` que contenga un valor de color escrito a pelo (hexadecimal como #1D4ED8 o clase de paleta cruda de Tailwind como bg-blue-600), excluyendo `frontend/src/index.css`.
2. Añade una regla en `CLAUDE.md` que indique de dónde debe salir cualquier pieza de interfaz nueva, priorizando los componentes del catálogo en `frontend/src/components/ui/` y los tokens de color de `frontend/src/index.css`.
```
**Qué salió: Los dos mecanismos están hechos y en el commit 3ab2aa7 de la rama interfaz-DS. Solo entraron esos tres archivos; tus otros cambios pendientes no los toqué.

.claude/hooks/migracion-con-vuelta.sh no existe en el repo, así que usé como modelo los dos hooks que sí hay: sin-borrar-datos.sh y datos-que-no-salen.sh.

1. Hook colores-a-pelo.sh, registrado en settings.json en PostToolUse, para Write|Edit, junto al de Prettier.

Avisa sin bloquear: siempre termina con código 0. Me deja el aviso como contexto, con las líneas problemáticas y qué token usar, y a ti te muestra un mensaje en pantalla.
Qué detecta: colores hexadecimales (#1D4ED8, #fff, bg-[#fff]) y clases de la paleta de Tailwind (bg-blue-600, hover:text-slate-500/50, bg-white…).
Qué deja fuera: frontend/src/index.css, los archivos fuera de frontend/src/ y cosas que parecen hexadecimales pero no son colores, como &#123; o #root. También acepta rutas de Windows.
Prueba: lo ejecuté con archivos de prueba y avisó y calló donde debía.
No detecta: rgb()/oklch(), nombres de color de CSS, clases armadas por partes ni lo que se escriba con Bash. Lo dejé anotado en la cabecera, como hacen los otros hooks.
2. Regla en CLAUDE.md, en la sección Frontend. Cualquier pieza de interfaz nueva se busca en este orden:

El catálogo src/components/ui/, usando sus variantes.
npx shadcn@latest add para un componente que aún no esté.
Una composición propia con piezas del catálogo.
Marcado nuevo solo si nada de lo anterior sirve.
Los colores salen siempre de los tokens de index.css. Si falta uno, se crea el token allí en vez de escribir el color en el componente.

Tres cosas que debes saber:

Ya hay un aviso en el código actual: components/ui/button.tsx:14 usa text-white. Viene así de shadcn y los componentes de ui/ no se editan a mano, así que saltará si alguien toca ese archivo.
jq no está instalado en esta máquina. Los dos hooks que ya había y el de Prettier lo usan, así que aquí no hacen nada. El nuevo usa Node para no depender de él.
Puede que haga falta reiniciar la sesión para que Claude Code cargue el hook.** 


## Prompt 3

**Modelo:** Opus 5.5M
**Herramienta:** Claude Code

```
Cambia el color de relleno de la barra de progreso que creaste para usar directamente el color hexadecimal #1D4ED8..
```
**Qué salió: Me comento que este cambio romple las reglas de CLAUDE.md, no editar a mano components/ui/.. Me pregunto como hacerlo, con token nuevo, Hex directo, o Hex directo en la página** 

