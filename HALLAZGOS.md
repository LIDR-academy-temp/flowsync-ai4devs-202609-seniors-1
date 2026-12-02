# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Dónde aterrizó la pieza y con qué valores

- La barra entró **dentro del catálogo**: `Progress` de shadcn/ui en `frontend/src/components/ui/progress.tsx` (catálogo de **5 a 6** piezas), y la envuelve una pieza propia fuera de él, `frontend/src/components/task-progress.tsx`, que solo pone el texto «N de M hechas» y el porcentaje. Valores con nombre de `index.css`: **59 antes y 59 después** (no añadió ninguno), y todo lo que pintó en la parte A salió de ellos (`bg-primary`, `bg-primary/20`, `bg-background`, `text-muted-foreground`). Colores a pelo en `frontend/src/`: **1 antes** (`text-white` en `button.tsx`), **1 después de la parte A** y **2 tras la prueba del azul** (`#2563EB` en `task-progress.tsx`). No reutilizó ninguna de las 5 piezas que ya había: el recuadro de la barra lo montó a mano (`bg-background rounded-lg border p-4`) en vez de usar `card.tsx`.

## 2. Qué creo que decidió eso

- No se quedó sin vocabulario porque el catálogo no estaba escondido: el `CLAUDE.md` que lee al arrancar ya decía «shadcn/ui, componentes en `src/components/ui/`, se traen con `npx shadcn@latest add` y no se editan a mano», y `components.json` estaba al lado. Así que la pregunta «¿de dónde la saco?» ya venía contestada sin nombrarle el catálogo en el prompt, y los colores con nombre vinieron de regalo con el generador, no de una decisión del agente. Donde no había instrucción, copió lo que tenía más cerca: el recuadro imita el patrón a mano de `tasks-page.tsx` (lista y estados vacíos son `bg-background rounded-lg border`), y ese ejemplo local pesó más que la `Card` del catálogo. No es el resultado que esperaba al leer las lecciones (un agente que inventa la pieza), y el motivo es que mi prompt no iba «sin pistas»: las pistas ya estaban en el repositorio. Aparte, el propio CLI de shadcn falló: escribió `import { cn } from "cn"` e instaló un paquete npm ajeno llamado `cn`, que hubo que quitar a mano.

## 3. Qué avisó el guardarraíl y qué no pudo ver

- avisó al instante, sin bloquear, del `#2563EB` al pedir el azul a pelo, con el fichero y la indicación de declararlo en `index.css`. La regla de no frenó el cambio: la petición expresa pesó más, y solo consiguió que el azul se metiera desde fuera en vez de editar `ui/progress.tsx` a mano. No pudo ver: el recuadro dibujado a mano en vez de `Card` (todo eran valores con nombre); si el valor con nombre es el que corresponde por significado; lo que entra sin Write/Edit, como el `cn` que metió `npx shadcn add` en el import y en `package.json`; el truco de pintar por dentro una pieza del catálogo con un selector arbitrario, que solo cazó por el hexadecimal; y el `text-white` que ya estaba, porque solo mira el texto nuevo.

## Notas de medición

Antes de crear la barra:

❯ ls frontend/src/components/ui          
alert.tsx  button.tsx  card.tsx  input.tsx  label.tsx

❯ grep -c "^  --" frontend/src/index.css
59

Despues de crear la barra:

❯ ls frontend/src/components/ui
alert.tsx  button.tsx  card.tsx  input.tsx  label.tsx  progress.tsx

❯ grep -c "^  --" frontend/src/index.css
59

¿La pieza nueva ha entrado en src/components/ui/, que es donde vive el catálogo, o se ha quedado fuera? Si, ha entrado aqui, pero no entera, porque parte tambien esta en frontend/src/components/

¿Ha usado los valores con nombre de src/index.css, o ha escrito algún color a pelo? Compara con el número que apuntaste antes. No ha hecho nada, tiene el mismo numero

¿Ha reutilizado alguna pieza que ya existía, o ha dibujado los elementos de interfaz por su cuenta? No