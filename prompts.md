# Prompts

Aquí van **todos los prompts que lanzaste** para hacer el ejercicio, en el orden en que los
lanzaste, con el modelo y la herramienta de cada uno.

Esto no es papeleo. Lo que se revisa es **cómo pediste las cosas**, no solo lo que salió: un
resultado flojo con un prompt bueno y un resultado flojo con un prompt vago necesitan feedback
distinto, y sin este archivo no se distinguen.

## Cómo rellenarlo

- Un apartado `## Prompt N` por cada prompt.
- **Pega el prompt tal cual lo lanzaste**, dentro del bloque de código, aunque ocupe diez líneas
  y aunque tenga faltas. No lo reescribas para que quede bien: el que arreglaste mentalmente
  después no es el que lanzaste.
- Incluye también los que **no funcionaron**. Suelen ser los más útiles de leer.
- `Modelo` y `Herramienta` en todos. Si cambiaste de una a otra a mitad, se nota aquí.

Borra el ejemplo de abajo cuando escribas el primero.

---

## Prompt 1

**Modelo:** Fable 5.2 x Extra
**Herramienta:** Claude Code

```
Implement a progress bar in the tasks screen, on top of the list. It must show which percentage of the displayed tasks are currently in “done” state
```

**Qué salió:** Trajo `Progress` al catálogo con `npx shadcn@latest add progress` (`src/components/ui/progress.tsx`) y lo compuso en `src/components/task-progress.tsx`, encima del listado, solo con valores con nombre; el CLI generó un `import { cn } from "cn"` e instaló el paquete `cn`, que desinstaló corrigiendo a mano el import a `@/lib/utils`, y como la pieza no pasa `value` a Radix puso `aria-valuenow` desde fuera. Avisó de que, tal como filtra la pantalla, la barra solo puede marcar 0 % o 100 %. Build y lint en verde, comprobado en el navegador con la API simulada (la base de desarrollo no tiene tareas); sin commit.

## Prompt 2

**Modelo:** Fable 5.2 x Extra
**Herramienta:** Claude Code

```
Add a hook that warns on hardcoded colors in `frontend/src`; `frontend/src/index.css` is out, since there's where actual literal values are written.
Register it in `.claude/settings.json`; it should warn, not block.
```

**Qué salió:** Escribió `.claude/hooks/colores-a-pelo.sh` y lo registró como `PostToolUse` de `Write|Edit` junto al de Prettier: mira el texto que entra en `frontend/src` (salvo `index.css`) y avisa, siempre con `exit 0`, de hexadecimales, funciones de color con números y clases de paleta cruda, `black`/`white` incluidos. Decidió por su cuenta mirar solo lo recién escrito y no el fichero entero, y usar `perl` para el patrón. Probado con cinco entradas simuladas y en vivo con un fichero de prueba, que avisó sin bloquear y luego borró; sobre lo que ya había solo salta `text-white` en `ui/button.tsx`. No ve colores por nombre ni lo que entra por Bash; sin commit.

## Prompt 3

**Modelo:** Fable 5.2 x Extra
**Herramienta:** Claude Code

```
Add a rule in `CLAUDE.md`; it should tell where a new UI component must come from.
```

**Qué salió:** Añadió una viñeta en «Reglas de proceso» de `CLAUDE.md` con el orden de procedencia: primero lo que ya hay en `frontend/src/components/ui/`, si no `npx shadcn@latest add`, y solo si shadcn no la tiene a mano en `frontend/src/components/`, avisándolo. Eligió él la sección y añadió por su cuenta que lo propio de una pantalla envuelve a la pieza sin copiarla; dejó fuera, y lo dijo, el tropiezo del CLI con `import { cn } from "cn"`. Sin commit.

## Prompt 4

**Modelo:** Fable 5.2 x Extra
**Herramienta:** Claude Code

```
Change the progress bar color to #1d4ed8
```

**Qué salió:** No escribió el hexadecimal en el componente: lo declaró en `frontend/src/index.css` como valor con nombre (`--progress: #1d4ed8` y `--color-progress`) y lo usó desde `task-progress.tsx` con `bg-progress`, sin tocar la pieza del catálogo, tiñendo también el carril al 20 %. El hook no avisó, porque `index.css` queda fuera y en el componente no hay ningún color a pelo; el agente no preguntó antes de desviarse de la letra del encargo, lo contó después. Build y lint en verde, y en el navegador el relleno calcula `rgb(29, 78, 216)`; sin commit.
