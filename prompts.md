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

**Modelo:** Opus 5.5 xhigh
**Herramienta:** Claude Code

```
No hagas nada en git (commit, push, etc). Crea un componente frontend que consiste en una barra de progreso sobre la
  pantalla de tareas, encima del listado, que enseñe qué parte de las tareas que se están viendo está en estado "done"
```

**Qué salió:** (opcional, una línea) Indica que la barra de progreso ya está en la pantalla de tareas. El lint y el build (que incluye el typecheck) pasan. No lo he probado en el navegador, y no he hecho nada en git. Incluye un componente nuevo: frontend/src/components/task-progress.tsx. Muestra la etiqueta «Progreso», el texto «X de N tareas hechas · P %» y la barra. Lleva role="progressbar" con sus atributos aria-*, para que la lea un lector de pantalla. Y va en frontend/src/pages/tasks-page.tsx, justo encima del listado. Solo aparece cuando hay tareas en la vista: con la lista vacía, un mensaje de error o mientras carga, no se pinta


## Prompt 2

**Modelo:** Opus 5.5 xhigh
**Herramienta:** Claude Code

```
Implementa un hook que avise cuando se escriba un color "a pelo" en frontend/src/. Debe vivir en .claude/hooks/, registrarse en .claude/settings.json. Tienes un modelo ya escrito al lado: .claude/hooks/migracion-con-vuelta.sh, que hace exactamente esta forma de trabajo sobre otra cosa. El hook debe avisar, no bloquear, y frontend/src/index.css queda fuera, porque es la capa donde el valor literal sí se escribe.
```

**Qué salió:** (opcional, una línea) Indica que el modelo .claude/hooks/migracion-con-vuelta.sh que indico no existe: en .claude/hooks/ solo hay datos-que-no-salen.sh y sin-borrar-datos.sh, y no aparece en el historial de git, y que usara sin-borrar-datos.sh como modelo de estilo. El hook ya está hecho: avisa y nunca bloquea, y deja fuera frontend/src/index.css


## Prompt 3

**Modelo:** Opus 5.5 xhigh
**Herramienta:** Claude Code

```
Implementa una regla en el CLAUDE.md del repositorio que diga de dónde sale una pieza de interfaz nueva
```

**Qué salió:** (opcional, una línea) Indica que ha añadido al CLAUDE.md una regla sobre de dónde sale una pieza de interfaz nueva. Va en una subsección nueva dentro de Frontend, justo antes de la línea de VITE_API_URL


## Prompt 4

**Modelo:** Opus 5.5 xhigh
**Herramienta:** Claude Code

```
Cambia el color de la barra de progreso que implementaste anteriormente por el tono azul #1E6FD9
```

**Qué salió:** (opcional, una línea) Indica que para cumplir la regla nueva, el azul se define como token en index.css y la barra usa el token. La barra de progreso ya se pinta con el azul #1E6FD9, con el color está definido como token y no escrito en el componente.




