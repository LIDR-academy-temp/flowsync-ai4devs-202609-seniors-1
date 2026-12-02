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

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Añade una barra de progreso sobre la pantalla de tareas, encima del listado, que enseñe qué parte de las tareas que se están viendo está en estado done. 
```

**Qué salió:** el agente preguntó cómo debía proceder con el mensaje siguiente:

La pantalla de tareas nunca muestra tareas hechas y no hechas a la vez. La vista por defecto solo enseña «Pendiente» y «En curso», y cada filtro enseña un único estado. Si la barra cuenta solo las tareas que se están viendo, siempre marcará 0 % (o 100 % con el filtro «Hecho»). Además, al marcar una tarea como hecha desaparece de la vista, así que la barra nunca se movería. ¿Qué debe medir la barra?

  1. Todas las del equipo (Recommended)
     Hechas / total de tareas del equipo, sin importar el filtro. Pide también las hechas para contarlas. La barra avanza en el acto cuando marcas una tarea como hecha.
  2. Literal: lo visible
     Hechas / tareas que se están viendo, tal como está pedido. En la práctica sale 0 % o 100 % según el filtro.
  3. Lo cargado en la sesión
     Cuenta también las que has marcado como hechas desde que se cargó la vista. Se mueve mientras trabajas, pero vuelve a 0 % al recargar.
  4. Type something.

  Opté por continuar con la opción recomendada. Generando a continuación la barra solicitada.

## Prompt 2

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Ahora monta estas dos piezas del harness:
1. Un hook que avise cuando se escriba un color a pelo en frontend/src/. Vive en .claude/hooks/, se registra en .claude/settings.json.
2. Una regla en el CLAUDE.md que diga de dónde sale una pieza de interfaz nueva. 
```

**Qué salió:** el hook `.claude/hooks/migracion-con-vuelta.sh` indicado en la lección como ejemplo, no existe en el repo y se omitió en el prompt. Con esto, añadió la regla, y creó y probó el hook. Indicó que la barra de progreso incumple la regla nueva, porque está dibujada a mano.

## Prompt 3

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Cambia el color de la barra de progreso creada en la pantalla de tareas por un color #1D4ED8.
```

**Qué salió:** cambió el color a `#1D4ED8` siguiendo la nueva regla, con un token en vez del color dentro del componente (`src/index.css`), y así apareció en la página.

## Prompt 3

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Ahora cambia el color de la barra a bg-blue-600. No hagas commit.
```

**Qué salió:** el hook avisó: `bg-blue-600` es una clase de la paleta fija de Tailwind. Si la escribo en el componente, se salta la regla que acabamos de poner en `CLAUDE.md` y el hook avisará. Te pongo ese mismo color sin salirte de la regla: el token `--progress` pasa a tomar el valor de `blue-600` de Tailwind, y la barra sigue con `bg-progress`.
