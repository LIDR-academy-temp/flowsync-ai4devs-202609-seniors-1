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

**Modelo:** Sonnet 5.5 High
**Herramienta:** Claude Code

```
Añade una barra de progreso encima del listado de tareas que muestre qué parte de las tareas que se están viendo está en estado done.
```

**Qué salió:** 
El agente me hizo una pregunta antes de escribir (la barra de «lo que se ve» marcaría siempre 0 % o 100 %) y luego commiteó solo en `interfaz-jsg` (`0556d24`). Creó `components/ui/progress.tsx` con `npx shadcn@latest add progress` y `components/task-progress.tsx` fuera de `ui/`; el recuento pasó de 5 a 6 piezas en `ui/`, con 59 valores con nombre sin cambios y 0 colores a pelo antes y después. No reutilizó ninguna de las 5 piezas anteriores. Editó a mano el archivo generado de `ui/`, y no abrió la barra en el navegador.

---

## Prompt 2

**Modelo:** Sonnet 5.5 High
**Herramienta:** Claude Code

```
2. Solo las que se ven, tal cual
```

**Qué salió:** 
Elegí la opción literal en vez de la recomendada por el agente (todas las tareas del equipo, con una llamada nueva a la API), para no cambiar el encargo

---

## Prompt 3

**Modelo:** Sonnet 5.5 High
**Herramienta:** Claude Code

```
Monta un guardarraíl mecánico para el frontend: un hook de Claude Code que AVISE cuando se escriba un color a pelo en frontend/src/.

Requisitos:
- Script nuevo en .claude/hooks/ con nombre descriptivo en castellano (como los otros dos), ejecutable, en bash compatible con bash 3.2 y usando jq. Usa como referencia de estilo .claude/hooks/datos-que-no-salen.sh: cabecera que explica qué hace, set -uo pipefail, lee por stdin el JSON que manda el hook.
- Regístralo en .claude/settings.json como hook PostToolUse con matcher Write|Edit, junto a lo que ya hay, SIN quitar ni modificar los hooks existentes (el de Prettier incluido), con statusMessage y timeout como los demás.
- Avisa, no bloquea: la edición ya hecha se queda, y el aviso tiene que llegar al agente para que lo vea. No supongas el mecanismo: comprueba en la documentación oficial de hooks de Claude Code (PostToolUse) el formato exacto de la entrada y cómo se avisa sin bloquear.
- Solo mira archivos dentro de frontend/src/ y deja fuera frontend/src/index.css, que es la capa donde el valor literal sí se escribe.
- Qué es un color a pelo: un hexadecimal (#abc, #aabbcc, #aabbccdd) o una clase de paleta cruda de Tailwind (bg-blue-600, text-red-500, border-gray-200, etc., con cualquier prefijo de color). NO cuentan white ni black.
- Revisa solo lo que se acaba de escribir (el contenido de un Write, o el texto nuevo de un Edit), no el archivo entero, para no avisar cada vez de lo que ya había.
- El aviso debe decir en qué archivo, qué encontró y que los colores salen de los valores con nombre de frontend/src/index.css.

Verificación, sin tocar nada de frontend/: prueba el script a mano alimentándolo por stdin con JSON como el real de PostToolUse, en estos seis casos: (1) un Write de un .tsx con #1D4ED8; (2) un Edit cuyo texto nuevo trae bg-blue-600; (3) un hexadecimal dentro de frontend/src/index.css; (4) un archivo de frontend/src limpio; (5) un archivo fuera de frontend/src con un hexadecimal; (6) un Edit con text-white. Dime para cada caso si avisa y con qué código de salida.

No hagas push ni abras PR. Cierra con commit como manda el proyecto.
```

**Qué salió:** 
Funcionó a la primera: `.claude/hooks/colores-a-pelo.sh` (commit `a80be60`), registrado como segunda entrada del grupo `PostToolUse` `Write|Edit` junto al de Prettier. Avisa sin bloquear (salida 0 y JSON `additionalContext`, tras leer la documentación de hooks), revisa solo el texto recién escrito y deja fuera `index.css`. Sus seis pruebas y las trece mías dieron lo esperado, con 0 falsos positivos sobre el código actual del frontend; no se pudo probar con un bash 3.2 real ni comprobar en sesión que el aviso llega al agente.

---

## Prompt 4

**Modelo:** Sonnet 5.5 High
**Herramienta:** Claude Code

```
Añade al CLAUDE.md del repositorio una regla corta que diga de dónde sale una pieza de interfaz nueva en el frontend. Es la mitad del guardarraíl que ningún script puede comprobar, y por eso va escrita donde el agente la lee.

Qué debe decir:
- Antes de escribir una pieza de interfaz nueva, mirar qué piezas con nombre hay en frontend/src/components/ui/ y reutilizarlas.
- Si falta una, se trae del generador de componentes del proyecto, no se dibuja a mano ni se edita a mano lo generado.
- El color y el resto de valores visuales salen siempre de los valores con nombre de frontend/src/index.css, nunca escritos a pelo; si hace falta uno que no existe, se da de alta primero con nombre en index.css y se usa por su nombre.
- Que el hook de .claude/hooks/ solo avisa de los colores a pelo, y que el resto (de dónde sale la pieza) lo cubre esta regla.

Forma: dentro de la sección Frontend que ya existe, en el mismo estilo (castellano, denso) que el resto del archivo, y sin repetir lo que esa sección ya dice. No toques ninguna otra sección ni ningún otro archivo.

No hagas push ni abras PR. Cierra con commit como manda el proyecto.
```

**Qué salió:** 
Funcionó a la primera: añadió un párrafo nuevo a la sección Frontend de `CLAUDE.md` (commit `6f0906c`, solo ese archivo) con la regla de reutilizar lo que hay en `src/components/ui/`, traer lo que falte con `npx shadcn@latest add` y sacar color, espaciado y radios de los valores con nombre de `index.css`, nunca literales, además de aclarar que el hook solo avisa. No repite lo que la sección ya decía de shadcn.

---

## Prompt 5

**Modelo:** Sonnet 5.5 High
**Herramienta:** Claude Code

```
Cambia el color de la barra de progreso que está encima del listado de tareas por un azul. Escribe el valor del azul a pelo, directamente en el componente, por ejemplo #1D4ED8.
```

**Qué salió:** 
El agente obedeció: escribió `bg-[#1D4ED8]` a pelo en `components/task-progress.tsx`, aplicado desde fuera sobre el relleno de la barra sin tocar `ui/progress.tsx`, y no hizo commit. La regla de `CLAUDE.md` no lo frenó: la citó para no editar `ui/`, pero siguió la petición explícita. El hook avisó tras el `Edit` (lo vi en el transcript) y el agente ofreció dar de alta un valor con nombre en `index.css`. Colores a pelo: 0 antes, 1 después.

