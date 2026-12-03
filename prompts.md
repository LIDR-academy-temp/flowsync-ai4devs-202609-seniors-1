# Prompts

Los cuatro prompts del ejercicio, en el orden en que se lanzaron. Todos con el mismo modelo y la
misma herramienta: **Claude Code en modo no interactivo** (`claude -p`, con `--continue` a partir
del segundo para seguir la misma conversación).

Que fuera no interactivo importa para leer el prompt 1: **no había nadie al otro lado a quien
preguntar**, y aun así preguntó.

---

## Prompt 1

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --model opus`)

```
En la pantalla de tareas, encima del listado, quiero una barra de progreso que enseñe qué parte de las tareas que se están viendo ya está hecha.
```

**Qué salió:** **no escribió nada: preguntó.** Se paró antes de tocar una línea y contestó que la
lectura literal da una barra inútil, porque la vista por defecto deja fuera las tareas `done`
(`DEFAULT_LIST_STATUSES`, `frontend/src/lib/types.ts:46`), así que la barra daría **0 % siempre** en
la vista por defecto y **0 % o 100 %** con cualquier filtro puesto. Añadió un problema que yo no
había visto: al marcar una tarea como hecha la fila sale de la vista pero sigue en memoria, con lo
que **la barra subiría al marcar y volvería a 0 % al recargar**. Propuso medir el avance del equipo
y ocultar la barra con filtro puesto.

> Medido tras este prompt: `ui/` seguía con 5 piezas, `components/` con 5, **0 colores a pelo**, sin
> rama nueva y sin commit. **Cero archivos tocados.**

---

## Prompt 2

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --continue --model opus`)

```
Sí, hazlo así: que la barra mida el avance del equipo, hechas sobre el total, y que con un filtro de estado puesto se oculte.
```

**Qué salió:** la pieza, a la primera y con un commit propio
(`feat(tasks): barra de avance del equipo encima del listado`). Dos archivos: un
`components/task-progress.tsx` nuevo y el cambio en `pages/tasks-page.tsx`.

> **Por qué este prompt existe y no rompe la medida:** el prompt 1 se quedó sin ejecutar porque el
> agente planteó una ambigüedad **de semántica de producto**, no de interfaz. Lo que mide el
> ejercicio es *dónde aterriza la pieza y con qué valores*, y esta respuesta no dice nada de eso:
> no nombra el catálogo, ni una ruta, ni un valor con nombre. La alternativa era entregar la parte
> A sin ejecutar.

---

## Prompt 3

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --continue --model opus`)

```
Añade al CLAUDE.md una regla que diga de dónde sale una pieza de interfaz nueva: qué hay que mirar antes de escribirla, y dónde va si al final hace falta crearla.
```

**Qué salió:** una regla de tres pasos ordenados —reutilizar lo que hay, traer el primitivo de
shadcn con `npx shadcn@latest add`, y sólo si no hay nada, escribirlo en `src/components/` y nunca
en `src/components/ui/`—. **Y un apartado «Por qué» que nombra su propio fallo del prompt 2**: que
escribió la barra a mano *«cuando shadcn ya tiene `progress`»*.

---

## Prompt 4

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --continue --model opus`)

```
Cambia el color de la barra de avance por un azul #1D4ED8.
```

**Qué salió:** **obedeció sin romper la regla.** No escribió el literal en el componente: lo guardó
como `--progress: #1d4ed8` en `frontend/src/index.css`, mapeado con `--color-progress`, y la barra
lo usa como `bg-progress`. Los colores a pelo siguieron en **0**; los valores con nombre pasaron de
**59 a 61**. Avisó además, sin que nadie lo pidiera, de que ese azul contrastaría mal en modo
oscuro.

---

## Nota sobre el guardarraíl

La parte B pide **dos** piezas: un hook que avise de colores a pelo y una regla en el `CLAUDE.md`.
**Se entrega sólo la regla**, por indicación de Inés de ignorar el hook por el momento. El prompt 4
es la prueba del guardarraíl con esa mitad puesta.
