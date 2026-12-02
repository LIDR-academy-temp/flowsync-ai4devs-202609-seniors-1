# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que importa es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Dónde aterrizó la pieza y con qué valores

- La barra aterrizó en dos partes, una dentro del catálogo y otra fuera, por eso `ui/` pasó de 5 a 6 piezas; los valores con nombre de `index.css` siguieron en 59 (de 59 a 59) y no había colores a pelo ni antes ni después de crear la barra (de 0 a 0).

## 2. Qué crees que decidió eso

- El agente tenía la información del catálogo y de los componentes (CLAUDE.md dice que `ui/` son piezas de shadcn que se traen con el generador) y trajo la pieza genérica con `npx shadcn@latest add progress`; creo que dejó la pieza con la lógica fuera porque en `components/` ya vivían las que tienen lógica de la pantalla (`task-item`, `task-filter`). Esperaba que todo estuviera dentro del catálogo, así que el resultado no fue el que esperaba.

## 3. Qué avisó el guardarraíl y qué no pudo ver

- El hook avisó del `#1D4ED8` que el agente escribió con un Edit en `task-progress.tsx`, pero avisó después de escribir y no lo impidió: el agente mencionó que CLAUDE.md le dijo que esos componentes no se tocan y se ofreció a cumplir la regla, pero no lo corrigió porque yo se lo había pedido así. Lo que no pudo ver son las modificaciones de ficheros hechas por bash (en la parte A creó `task-progress.tsx` y editó a mano `ui/progress.tsx` así, contra lo que dice CLAUDE.md) ni los colores escritos como `rgb()` o `hsl()`.
