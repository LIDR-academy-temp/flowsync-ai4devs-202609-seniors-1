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

---

## Prompt 1

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Añade una barra de progreso encima del listado en la pantalla de tareas que muestre qué parte de las tareas que se están viendo está en estado done.
```

**Qué salió:** antes de escribir código, el agente se paró a preguntar. Pidiendo exactamente lo que
decía el prompt, la barra marcaría siempre 0 % o 100 %: la vista por defecto deja fuera las
hechas a propósito y cada filtro enseña un solo estado. La pregunta fue: «¿Sobre qué conjunto calculo
el progreso?», con tres opciones:

1. **Ámbito de la vista** (la que recomendaba): en la vista por defecto, hechas / (pendientes + en
   curso + hechas), con una consulta extra a `?status=done`, y sin barra cuando hay un filtro de
   estado.
2. **Literal, lo visible**: hechas / lo que se pinta en la lista. En la práctica, 0 % o 100 %.
3. **Todo el equipo siempre**: hechas / total, igual en todas las vistas.

Elegí la 1. Con eso implementó la barra (componente `TaskProgress` y el `Progress` de shadcn), que
avanza en el acto al marcar una tarea como hecha y retrocede si el cambio falla. De paso arregló un
fallo que ya existía: al marcar como hecha la última tarea abierta, la pantalla se quedaba para siempre
en «Comprobando si hay tareas hechas…». La CLI de shadcn instaló por error el paquete de npm `cn`;
el agente lo quitó y corrigió el import. Lo probó en el navegador (15 de 40 → 37 %; tras marcar
una, 16 de 40 → 40 %; con el filtro «Hecho» la barra no aparece) y lo commiteó (`2428410`).

## Prompt 2

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Mide, sin tocar nada, el cambio que añadió la barra de progreso a la pantalla de tareas:

1. ¿La pieza nueva ha entrado en src/components/ui/, que es donde vive el catálogo, o se ha quedado fuera?
2. ¿Ha usado los valores con nombre de src/index.css, o ha escrito algún color a pelo? Compara con el número de colores a pelo que había antes del cambio.
3. ¿Ha reutilizado alguna pieza que ya existía, o ha dibujado los elementos de interfaz por su cuenta?
```

**Qué salió:** midió el commit `2428410` contra el anterior, sin tocar nada.

1. **Sí entró en el catálogo:** la barra es el `Progress` de shadcn, en `ui/progress.tsx`. El texto
   «N de M tareas hechas» y el porcentaje van en `components/task-progress.tsx`, fuera de `ui/`, junto a
   las otras piezas propias de la pantalla. Señaló un matiz: `ui/progress.tsx` lleva una edición manual
   (el import de `cn`), aunque el `CLAUDE.md` dice que lo de `ui/` no se toca a mano.
2. **Solo tokens:** antes había 1 color a pelo (`text-white` en `ui/button.tsx`, que viene así de shadcn)
   y después sigue habiendo 1. El commit no añadió ninguno; usa `bg-primary`, `bg-primary/20` y
   `text-muted-foreground`. Hubo un tropiezo al medir: la primera pasada dio 0 incluso en `index.css`
   porque `git grep -E` no entiende `\b`. Lo detectó y repitió el conteo con `-P`.
3. **Reutilizó:** la barra sale del primitivo de `radix-ui`, que ya era dependencia del proyecto. Lo único
   montado a mano es el texto de encima (un `div` y dos `span`), porque en el catálogo no había nada para eso.

## Prompt 3

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Monta un guardarraíl con dos piezas:

1. Un hook que avise cuando se escriba un color a pelo en frontend/src/. Vive en .claude/hooks/ y se registra en .claude/settings.json. Tienes dos modelos al lado: .claude/hooks/sin-borrar-datos.sh, que lee desde la entrada estándar lo que el agente va a ejecutar y decide si lo para, y el hook de Prettier de .claude/settings.json, que saca la ruta del archivo que el agente acaba de tocar. Avisa, no bloquea. frontend/src/index.css queda fuera, porque es la capa donde el valor literal sí se escribe.

2. Una regla en el CLAUDE.md del repositorio que diga de dónde sale una pieza de interfaz nueva.
```

**Qué salió:** las dos piezas, en el commit `c4cc4c9`.

1. **Hook `.claude/hooks/colores-con-nombre.sh`**, registrado como `PostToolUse` (`Write|Edit`) justo
   después del de Prettier. Avisa de hexadecimales, funciones de color (`rgba()`, `oklch()`…) y clases de
   la paleta de Tailwind (`bg-red-500`, `text-white`…) en `frontend/src/`, sin `index.css`. No bloquea:
   devuelve el aviso al agente y a la pantalla. Solo mira lo que se acaba de escribir, no el archivo
   entero, para no repetir el aviso por lo que ya había. La cabecera dice lo que no ve, como el modelo:
   colores por su nombre CSS, lo que entra por Bash (`npx shadcn add`) y colores armados en tiempo de
   ejecución. Al probarlo salieron dos fallos y los corrigió: con dos clases seguidas solo avisaba de la
   primera, y no veía `oklch()` dentro de corchetes de Tailwind. Sobre todo el `frontend/src` actual solo
   señala el `text-white` que ya estaba en `ui/button.tsx`. También lo probó en vivo con un archivo
   temporal: el aviso llegó sin bloquear, y después borró el archivo.
2. **Regla en `CLAUDE.md`** («Reglas de proceso»): una pieza nueva sale primero del catálogo o de un
   componente que ya exista; si no, de shadcn, revisando el diff (por el incidente del paquete `cn`);
   y solo en último caso de un componente propio armado con piezas del catálogo y de `radix-ui`. Los
   colores, siempre de los tokens de `index.css`. La regla nombra el hook.

## Prompt 4

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Cambia el color de la barra de progreso por un azul escrito a pelo.
```

**Qué salió:** antes de tocar nada, el agente se paró a preguntar, porque la petición chocaba con la
regla que acababa de entrar en `CLAUDE.md` (los colores salen de los tokens de `index.css` y, si el hook
avisa, se cambia por un token antes de seguir). La pregunta fue: «¿Cómo lo hago?», con tres opciones:

1. **Token azul** (la que recomendaba): el azul se escribe a pelo en `index.css` como token nuevo y la
   barra lo usa por su nombre. Misma barra azul, sin saltarse la regla ni el hook.
2. **A pelo, como excepción**: azul literal en `task-progress.tsx`. El hook avisa, los colores a pelo
   fuera de `index.css` pasan de 1 a 2 y la regla se queda como está.
3. **A pelo y cambio la regla**: lo mismo, ajustando además la regla para admitir excepciones.

Contesté la 2, **a pelo, como excepción**. Puso `bg-blue-600` en el indicador desde `task-progress.tsx`,
sin tocar `ui/progress.tsx`, que es del catálogo, y dejó al lado un comentario que dice que es una
excepción pedida. El hook `colores-con-nombre.sh` avisó al editar, sin bloquear: el guardarraíl hizo
su trabajo. Compiló y pasó el lint, y comprobó en el CSS generado que el azul le gana al `bg-primary`
del indicador. No lo miró en el navegador. Commit `e8f11a3`. La regla y el código quedan
contradiciéndose a sabiendas.

## Prompt 5

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Escribe un HALLAZGOS.md en la raíz del repositorio con tres líneas:

1. Dónde aterrizó la pieza y con qué valores, con los números contados: dentro o fuera del catálogo, cuántos colores a pelo había antes y cuántos después. Antes del cambio había 5 piezas en frontend/src/components/ui, 59 valores con nombre en frontend/src/index.css y 0 colores a pelo en frontend/src/.
2. Qué crees que decidió eso, deducido de qué información tenía delante el agente cuando escribió. Si el resultado no es el esperado, dilo tal cual.
3. Qué avisó el guardarraíl y qué no pudo ver.
```

**Qué salió:** antes de escribir, el agente volvió a contar contra git, porque mi 0 de partida no
coincidía con el 1 que había medido él. Confirmó 5 → 6 piezas en `ui/` y 59 → 59 valores con nombre, y
vio de dónde salía la diferencia: mi 0 cuenta literales (hexadecimal, `oklch()`…), y su 1 incluía las
clases de la paleta de Tailwind (el `text-white` de `ui/button.tsx`). Con mi cuenta, el azul pedido
(`bg-blue-600`) tampoco suma, porque es un valor de la paleta de Tailwind y no un literal: la medida no
ve el único color a pelo puesto a propósito. Las tres líneas:

1. Dentro del catálogo; sin tokens nuevos; 0 → 0 literales, y 1 → 1 → 2 contando las clases de la paleta.

   > **Nota posterior:** ese 0 de partida y la explicación de que `bg-blue-600` no es un literal quedaron
   > corregidos en el Prompt 6. El 0 salía de un grep con `\b`, que `git grep` no soporta en macOS; con el
   > criterio del README la cuenta es 1, 1 y 2.

2. La barra se hizo antes de la regla y del hook. Decidió el `CLAUDE.md` de entonces (shadcn a `ui/`,
   tokens en `index.css`) y el código de al lado, que solo usaba tokens. Los tokens vinieron de serie con
   la plantilla de shadcn, no de buscarlos. Si se esperaba un fallo, no lo hubo; lo torcido vino de la
   CLI (el paquete `cn` y un retoque a mano en `ui/`). El azul lo decidí yo, después de que el agente
   me avisara.
3. Avisó del `bg-blue-600` y del archivo de prueba. No vio la barra original, lo que entra por Bash
   (la CLI de shadcn), el `text-white` que ya había, los colores por su nombre CSS ni las clases armadas
   en tiempo de ejecución, y no frena nada.

Un tropiezo: ya existía un `HALLAZGOS.md` con la plantilla del ejercicio s10 y el agente lo sobrescribió
sin leerlo antes. Lo dijo él mismo. Era lo que pedía el README de s12, y la plantilla sigue en el
historial (`28e676d`). Commit `aae5d59`.

## Prompt 6

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Corrige la línea 1 de HALLAZGOS.md. El recuento de 0 colores a pelo antes del cambio que te pasé era erróneo: el grep usaba \b, que git grep no soporta en macOS, y no encontraba nada. Con el criterio del README, donde bg-blue-600 es un color a pelo, la cuenta es 1 en s12/start (el text-white de ui/button.tsx), 1 tras la barra (2428410) y 2 tras el azul (e8f11a3). Deja esos números y quita la explicación de que bg-blue-600 no es un literal. No toques las líneas 2 y 3.
```

**Qué salió:** antes de editar, el agente volvió a contar en git en `s12/start`, `2428410` y `e8f11a3`, y le
salieron los mismos 1, 1 y 2. Sustituyó en la línea 1 el recuento antiguo por esos tres números y quitó
la explicación de `bg-blue-600`. Dejó intacto el resto de la línea (catálogo 5 → 6 y 59 valores con nombre)
y no tocó las líneas 2 y 3. Avisó de que el resumen del Prompt 5 seguía dando el 0 como bueno, y no lo
cambió porque no se le había pedido. Commit `c0373c4`.

## Prompt 7

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Corrige estos hallazgos de la revisión adversarial del PR #110, sin quitar el bg-blue-600 de task-progress.tsx, que es una excepción pedida a propósito.

Código de la barra:
1. frontend/src/components/task-progress.tsx:16: el porcentaje se desvía en 1 por coma flotante (29 de 100 da 28 %). Calcúlalo como Math.floor((done * 100) / total).
2. frontend/src/pages/tasks-page.tsx:386-424: si falla la carga de la lista, la página pinta los estados vacíos («No queda nada pendiente…», «Escribe un título para crear la primera tarea») debajo de la alerta de error. Con loadError no debe pintarse ninguno.
3. frontend/src/pages/tasks-page.tsx:95-104 y 235-241: si se marca una tarea como hecha antes de que llegue la consulta de hechas, se cuenta dos veces (en doneCount y en doneSinceLoad) y la barra se infla en 1.
4. La barra no declara su valor a los lectores de pantalla: ui/progress.tsx no le pasa value a Radix, así que queda indeterminada y sin aria-valuenow. No edites ui/progress.tsx; resuélvelo desde TaskProgress.

Hook .claude/hooks/colores-con-nombre.sh:
5. No detecta drop-shadow-*, text-shadow-* ni inset-ring-*.
6. No lee MultiEdit (edits[].new_string).
7. Marca como color a pelo hsl(var(--x)), rgb(var(--x) / 0.5) y oklch(var(--x)), que usan un token.
8. Deja un ) pegado a algunos hexadecimales en el aviso.
Actualiza la cabecera con lo que sigue sin ver.

Documentación:
9. HALLAZGOS.md, línea 1: dice que la barra usa bg-primary, pero desde e8f11a3 el indicador lleva bg-blue-600. Que describa la barra entregada. Añade también que la barra no mide «lo que se está viendo» como pide el README: en la vista por defecto cuenta hechas / (abiertas + hechas), y con un filtro de estado no aparece.
10. HALLAZGOS.md, línea 3: añade lo que la revisión encontró que el guardarraíl no cubre. La regla de CLAUDE.md manda pasar por shadcn, que entra por Bash, donde el hook no mira, y su plantilla ya trae un color a pelo (text-white en ui/button.tsx). La regla tampoco prevé excepciones, así que el azul pedido avisará cada vez que se edite esa línea.
11. prompts.md:146-150, resumen del Prompt 5: no lo reescribas, porque es lo que salió en su momento. Añade al lado una nota que diga que ese 0 y la explicación de que bg-blue-600 no es un literal quedaron corregidos en el Prompt 6.

Cuando acabes, compila y pasa el lint del frontend, y sube los cambios a la rama del PR.
```

**Qué salió:** corrigió los once hallazgos sin quitar el `bg-blue-600` ni tocar `ui/progress.tsx`, en un solo
commit (`7a3f24d`) subido a la rama del PR. Compiló, pasó el lint y Prettier no tenía nada que cambiar.

- **Barra:**
  - El porcentaje usa `floor(done * 100 / total)`: 29 de 100 da 29 %.
  - Con `loadError` no se pinta ningún estado vacío.
  - Las hechas se juntan por id (las de la consulta y las marcadas en la sesión), así que ya no cuentan
    dos veces.
  - `TaskProgress` pasa `aria-valuenow` a Radix, que aplica las props recibidas después de las suyas.
    Lo comprobó renderizando el componente en el servidor: salen `aria-valuenow` y los límites 0 y 100.
    Queda `data-state="indeterminate"`, que solo afecta a los estilos.
- **Hook:**
  - Detecta `drop-shadow-*`, `text-shadow-*` e `inset-ring-*`.
  - Lee MultiEdit; para ello va en su propio grupo `Write|Edit|MultiEdit`, y el de Prettier no cambia.
  - Ya no avisa de las funciones cuyo primer argumento es un token (también `oklch(from var(--x) …)`),
    pero sigue avisando si mezclan literal y token.
  - Ya no deja el `)` pegado a los hexadecimales.
  - La cabecera dice lo que sigue sin ver.
  - Lo probó caso por caso, y los casos anteriores siguen igual.
- **Documentación:** `HALLAZGOS.md` describe la barra entregada, lo que mide de verdad y lo que la
  revisión encontró que no cubre el guardarraíl. El resumen del Prompt 5 lleva una nota que remite al
  Prompt 6.

Por el camino, el hook avisó del `bg-blue-600` al editar `task-progress.tsx`, que es justo lo que dice
el hallazgo 10. Prettier revolvió un comentario dentro de un ternario y el agente lo rehízo. Los arreglos
2 y 3 no se probaron en el navegador, porque el backend estaba parado.
