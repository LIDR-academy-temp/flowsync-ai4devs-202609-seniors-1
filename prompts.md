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
Añade una nueva barra de progereso en la pantalla de tareas, situada sobre el listado de tareas. 
De mosrar qué parte de las tareas que se están viendo está en estado done.
```

**Qué salió:**  Indica que no mezcla tareas en done y en curso/pendientes. Le indic oque trabaje sobre el listado completo.


## Prompt 2

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
sin modficar nada. EL cambio aplicado ha reutilizado alguna pieza que ya existia. O ha dibuado elementos de interfaz nuevos.

```

**Qué salió:** Ha reutilizado colores detailwind (src/index.css) y aspecto de caja ((bg-background rounded-lg border)).
Indica que podria haber reutilizado coponente de card como contenedor.


## Prompt 3

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```

crea un hook que avise cuando se escriba un color a pelo en frontend/src/
  Debe avisar, no bloquear. Y queda excluido de la comprobación el fichero frontend/src/index.css
```

**Qué salió:** Crea hook, indica que intercepta colores y funciones de color, y también colores o tokens de tailwind.



## Prompt 4

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Añade en el fichero CLAUDE.md una regla que, cada vez que se añada una pieza de interfaz nueva, indique de donde sale esa nueva pieza
```

**Qué salió:** Añade regla:
```
 - Toda pieza de interfaz nueva en `frontend/` (botón, barra, tarjeta, aviso, lista…) dice de dónde sale, en una de estas tres: **reutilizada** (ruta del componente que ya existía, p. ej.
 `src/components/ui/card.tsx`), **traída de shadcn** (`npx shadcn@latest add <componente>`, el nombre) o **dibujada a mano** (y por qué no servía ninguna de las anteriores). Se mira prim
ero `src/components/ui/` y `src/components/`, y lo de shadcn va antes que lo dibujado a mano. El origen de cada pieza se dice en la respuesta al cerrar la petición y en el cuerpo del com
mit. Por qué: la barra de progreso de `/tasks` se dibujó a mano con `div` habiendo `Card` en el repo y `Progress` en shadcn, y nadie lo supo hasta preguntarlo.
```


## Prompt 5

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
cambia el color de la barra de progreso de tareas finalizadas por este azul:  #036bfc

```

**Qué salió:** Indica que crea color en index.css para no incumplir hook. Y añade token a :root y .dark
