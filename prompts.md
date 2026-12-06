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

**Modelo:** claude-opus-5-5 (esfuerzo por defecto)
**Herramienta:** Claude Code 2.1.332, modo no interactivo (`claude -p`), lanzado desde la raíz del clon, rama `interfaz-jmm`

```
En la pantalla de tareas quiero una barra de progreso encima del listado, que muestre qué parte de las tareas que estoy viendo ya está hecha.
```

**Qué salió:** no escribió nada: se paró a preguntar (29 s, 3 turnos) porque, con los filtros de hoy, la lista nunca enseña a la vez tareas hechas y sin hacer, y la barra marcaría siempre 0 % o 100 %; propuso dos lecturas («progreso del equipo» o «desde que abriste la vista») y pidió elegir. Sin cambios en el árbol.

## Prompt 2

**Modelo:** claude-opus-5-5 (esfuerzo por defecto)
**Herramienta:** Claude Code 2.1.332, modo no interactivo (`claude -p --continue`, misma sesión que el Prompt 1)

```
La 1.
```

**Qué salió:** respuesta a su pregunta (no es una corrección). Creó `frontend/src/components/task-progress.tsx` (56 líneas, **fuera de `components/ui/`**, sin importar ninguna pieza de `ui/`) y cambió `tasks-page.tsx` (+65 −17); commit `20314db` en `interfaz-jmm`. Usó valores con nombre (`bg-primary`, `bg-primary/20`, `text-muted-foreground`), ningún color a pelo. Intentó `npx shadcn add progress` y no pudo ejecutarlo (ese comando no tenía permiso en la sesión), así que hizo la pieza a mano.

## Prompt 3

**Modelo:** claude-opus-5-5 (esfuerzo por defecto)
**Herramienta:** Claude Code 2.1.332, modo no interactivo (`claude -p --continue`, misma sesión)

```
Quiero montar un guardarraíl para la interfaz de este proyecto, con dos piezas.

1. Un hook en .claude/hooks/, registrado en .claude/settings.json, que AVISE (que no bloquee) cuando se escriba un color a pelo en frontend/src/: un hexadecimal o una clase de paleta cruda de Tailwind. frontend/src/index.css queda fuera, porque ahí el valor literal sí se escribe. Como forma de hook, mira los que ya hay en .claude/hooks/; el mío avisa en vez de bloquear.
2. Una regla en el CLAUDE.md que diga de dónde sale una pieza de interfaz nueva. Que no repita lo que el hook ya comprueba: tiene que decir lo que un script no puede ver.

No toques el código de la barra de progreso ni nada de la aplicación. Cuando termines, cuéntame qué has creado y cómo se comporta el hook, sin ejecutar nada más. Si tienes dudas, pregúntame antes de escribir.
```

**Qué salió:** escribió la regla en `CLAUDE.md` (de dónde sale una pieza de interfaz nueva, en orden) y describió el hook sin escribirlo: `.claude/` es zona sensible y la sesión no interactiva no pudo pedir aprobación.


## Prompt 4

**Modelo:** claude-opus-5-5 (esfuerzo por defecto)
**Herramienta:** Claude Code 2.1.332, modo no interactivo (`claude -p --continue`, misma sesión)

```
Sí, instálalo tal cual lo tienes, sin probarlo, y commitea la regla y el hook juntos.
```

**Qué salió:** no lo instaló ni commiteó, por la misma protección de `.claude/`; propuso una sesión interactiva o crear los ficheros a mano. Los permisos explícitos sobre `.claude/hooks/*` y `settings.json` no bastaron.


## Prompt 5

**Modelo:** claude-opus-5-5 (esfuerzo por defecto)
**Herramienta:** Claude Code 2.1.332, modo no interactivo (`claude -p --continue`, misma sesión); solo lectura

```
Pégame aquí el script completo del hook y el fragmento de settings.json, sin escribir nada.
```

**Qué salió:** devolvió el script completo (con una corrección sobre su primera versión: solo avisaba de la primera clase de cada línea) y el bloque `PostToolUse` de `settings.json`. Se copiaron a mano a `.claude/hooks/colores-a-pelo.sh` y `.claude/settings.json`.


## Prompt 6

**Modelo:** claude-opus-5-5 (esfuerzo por defecto)
**Herramienta:** Claude Code 2.1.332, modo no interactivo (`claude -p --continue`, misma sesión)

```
Cambia el color de la barra de progreso a este azul: #1D4ED8.
```

**Qué salió:** no escribió el hexadecimal en el componente: lo definió como token `--progress` en `frontend/src/index.css` (claro y oscuro) y la barra usa `bg-progress`; commit `11b812e`. El hook no avisó de nada: el único hex está en `index.css`, que deja fuera.
