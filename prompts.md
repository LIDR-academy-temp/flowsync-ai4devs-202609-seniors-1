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

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
ayúdame a buscar colores hard-coded en hexadecimal o clases de paleta gruda (bg-blue-600) en frontend/src. Dámelo en una tabla
```

**Qué salió:** funcionó a la primera. Un solo hallazgo: `text-white` en `components/ui/button.tsx:14`, en la variante `destructive` generada por shadcn. Los 36 `oklch()` de `index.css` no cuentan porque son las definiciones de los tokens.

---

## Prompt 2

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
crea una barra de progreso sobre la pantalla de tareas, justo encima del listado, que enseñe la proporción de tareas está en `done` dentro de las que se están viendo.
```

**Qué salió:** tuvo que preguntar. Tal como estaba escrito, la barra marcaría siempre 0 % (o 100 % con el filtro «Hecho»), porque la vista por defecto excluye las hechas. Respuesta elegida: «Lo cargado en esta vista». `npx shadcn add progress` importó `cn` desde un paquete de npm ajeno llamado `cn` y lo instaló; se quitó el paquete y se corrigió el import a `@/lib/utils`. Commit `9fbeaec`.

---

## Prompt 3

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
De nuevo, ayúdame a buscar colores hard-coded en hexadecimal o clases de paleta gruda (bg-blue-600) en frontend/src. Compara con la vez anterior
```

**Qué salió:** funcionó a la primera. Sin colores nuevos: sigue el mismo `text-white` de `button.tsx`. Lo único nuevo es un `style={{ transform }}` en `ui/progress.tsx`, que no es un color.

---

## Prompt 4

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Vamos a definir un poco mejor el harness, creando: 
* hook que evite que se escriban colores a pelo en frontend/src. Ya tienes un modelo escrito que hace lo mismo sobre otra cosa en `.claude/hooks/migracion-con-vuelta.sh`. Avisa pero no bloquea. Deja fuera `frontend/src/index.css`, que es donde debería vivir el valor literal, si se escribiese
* una regla en CLAUDE.md que diga de dónde sale una pieza de interfaz nueva
```

**Qué salió:** el modelo citado (`migracion-con-vuelta.sh`) no existía en ninguna rama ni en el historial; se tomaron como modelo `sin-borrar-datos.sh` y `datos-que-no-salen.sh`. Se creó el hook `PostToolUse` `colores-a-pelo.sh`, que avisa sin bloquear. La primera versión dejaba escapar una clase tras otra y cortaba los valores arbitrarios; se corrigió y se probó con ocho casos. Se añadió a `CLAUDE.md` la regla «De dónde sale una pieza de interfaz nueva»: componente propio, después shadcn revisando su salida, después componente propio nuevo sobre tokens. Commit `42ae2af`.

---

## Prompt 5

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
cambia el color de la barra de progreso por #3492eb
```

**Qué salió:** funcionó a la primera, siguiendo la regla nueva. El valor fue a un token `--progress` en `index.css`, en claro y en oscuro, y la barra lo usa como `bg-progress` desde `task-progress.tsx`, sin editar el componente generado. Commit `3e6c9b9`.

---

## Prompt 6

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Exporta todos los prompts y el resultado de su ejecución a prompts.md. Hay ya ejemplos en el archivo. Reemplázalos
```

**Qué salió:** este archivo. Se quitó el ejemplo y se mantuvieron las instrucciones de cómo rellenarlo.
