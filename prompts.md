# Prompts

## Prompt 1

**Modelo:** Opus 1M xHigh
**Herramienta:** Claude Code

```text
Añade una barra de progreso encima del listado de la pantalla de tareas que muestre qué parte de las tareas visibles está en estado done.
```

**Qué salió:** creó la barra a la primera y fuera de `frontend/src/components/ui`; `build` y `lint` pasan, pero no la comprobó en el navegador.

### Respuesta

He añadido la barra de progreso encima del listado en /tasks, con "X de Y tareas hechas" y el porcentaje. npm run build y npm run lint pasan, pero no la he abierto en el navegador. La barra está en frontend/src/components/task-progress.tsx y se monta desde frontend/src/pages/tasks-page.tsx.

Cuenta las tareas visibles, es decir, las que quedan tras aplicar el filtro. Se actualiza al cambiar el estado de una tarea. No sale si la lista está vacía o el filtro no es válido.

La vista por defecto solo enseña pending e in_progress, así que ahí la barra marca siempre 0%. Con el filtro done marca 100%, y con pending o in_progress marca 0%. La barra solo tiene valores intermedios si la lista incluye tareas hechas junto a las abiertas. Para que muestre el avance real del equipo habría que calcularla sobre todas las tareas, lo que obliga a pedir también las done. ¿Lo cambio?

---

## Prompt 2

**Modelo:** Opus 1M xHigh
**Herramienta:** Claude Code

```text
Monta un guardarraíl para colores escritos a pelo. Revisa .claude/hooks/migracion-con-vuelta.sh y úsalo como modelo. Crea un hook en .claude/hooks que avise, sin bloquear, cuando una escritura en frontend/src introduzca colores hexadecimales o clases de paleta crudas de Tailwind, indicando el archivo y la línea; excluye frontend/src/index.css. Registra el hook en .claude/settings.json. Añade también en CLAUDE.md una regla breve que indique que una pieza de interfaz nueva debe reutilizar el catálogo de frontend/src/components/ui y que, si falta una pieza, debe proponerse ampliar ese catálogo en lugar de crearla aparte. No modifiques la barra ni otros archivos.
```

**Qué salió:** creó el hook y la regla, pero el modelo que le indiqué no existía y no llegó a ver el aviso en una escritura real.

### Respuesta

El hook de colores a pelo está creado y registrado, y la regla está en CLAUDE.md. Lo probé a mano con entradas simuladas, pero no lo vi disparar en una escritura real de Claude Code.

.claude/hooks/migracion-con-vuelta.sh no existe. En .claude/hooks/ solo están datos-que-no-salen.sh y sin-borrar-datos.sh, así que usé sin-borrar-datos.sh como modelo: cabecera que dice qué no ve, set -uo pipefail y entrada por jq.

- Hook (.claude/hooks/colores-a-pelo.sh): se ejecuta después de cada Write, Edit o MultiEdit sobre frontend/src, salvo index.css. Mira solo el texto que esa escritura introduce y busca hexadecimales (#fff, #1a2b3c...) y clases de paleta cruda de Tailwind (bg-red-500, hover:text-slate-700...).

- Aviso: sale siempre con exit 0 y le pasa a Claude un mensaje con el archivo y la línea, por ejemplo frontend/src/components/_prueba.tsx:2 — color hexadecimal y clase de paleta cruda de Tailwind.

- Registro (.claude/settings.json): lo añadí como segundo hook del grupo PostToolUse de Write|Edit, junto a Prettier. No lo puse en el matcher de MultiEdit, así que ese caso no dispara el hook.

- Regla (CLAUDE.md): una línea al inicio de "Reglas de proceso". Dice que una pieza de interfaz nueva reutiliza frontend/src/components/ui y que, si falta una, se propone ampliar el catálogo. También prohíbe los colores a pelo.

Casos que no ve:

- No detecta rgb(), hsl(), oklch(), bg-white/bg-black ni clases armadas en tiempo de ejecución.

- No ve lo que se escribe por Bash ni lo que añade npx shadcn.

- Un #abc que no sea un color, como un ancla, da un falso positivo.

- Si Prettier reformatea el archivo a la vez, el número de línea puede desviarse un poco.

No toqué la barra ni ningún otro archivo de la app.

---

## Prompt 3

**Modelo:** Opus 1M xHigh
**Herramienta:** Claude Code

```text
Cambia el color de la barra de progreso por el azul #1D4ED8.
```

**Qué salió:** introdujo el hexadecimal, pero el aviso no saltó en la escritura real porque el hook buscó como línea completa un fragmento que solo era una parte de la línea.

### Respuesta

La barra de progreso ahora usa #1D4ED8 (bg-[#1D4ED8] en frontend/src/components/task-progress.tsx). No he corrido el build ni el lint tras el cambio.

El hexadecimal escrito a pelo choca con la regla que acabamos de añadir, así que el hook colores-a-pelo.sh avisará (sin bloquear). Si quieres evitarlo, puedo añadir un token de color en index.css y usarlo desde la barra.

### Comprobación posterior

El registro local de Claude Code muestra que la herramienta `Edit` recibió `old_string: "bg-primary h-full"` y `new_string: "h-full bg-[#1D4ED8]"`. El hook reconoció el hexadecimal, pero después ejecutó `grep -nFx` con ese fragmento contra el archivo; no encontró ninguna línea idéntica porque en el archivo forma parte de una línea indentada, y terminó con `exit 0` sin emitir el aviso. No hay ningún `AVISO de colores-a-pelo.sh` asociado a esta escritura real en el registro.

Al invocar después el mismo script con la línea completa e indentada, sí produjo `frontend/src/components/task-progress.tsx:31 — color hexadecimal` dentro de `hookSpecificOutput.additionalContext`. Por tanto, el script puede construir el aviso, pero no lo emitió para la forma concreta que tuvo la escritura real.

---

## Prompt 4

**Modelo:** Opus 1M xHigh
**Herramienta:** Claude Code

```text
No cambies código ni sustituyas el hexadecimal por un token. Lee prompts.md y HALLAZGOS.md, contrasta sus afirmaciones con los archivos y deja HALLAZGOS.md como cierre del ejercicio, con exactamente tres puntos numerados y una sola línea por punto: 1) dónde aterrizó la barra, si reutilizó piezas o valores del catálogo y los recuentos de piezas y colores a pelo antes y después de la parte A, distinguiéndolos del color introducido a propósito en la prueba de B; 2) qué información disponible crees que decidió que crearas un componente nuevo, sin suavizar el resultado; 3) qué ocurrió realmente al probar el hook, distinguiendo las entradas simuladas de la escritura real, y qué casos no puede ver. En el tercer punto no des por supuesto que avisó: comprueba que Edit envió new_string "h-full bg-[#1D4ED8]" y que el hook lo buscó como línea completa con grep -nFx, sin encontrarlo dentro de la línea indentada. No corrijas el hook ni ningún otro archivo de código.
```

**Qué salió:** cerró `HALLAZGOS.md` con los tres puntos, corrigió el estado final de `bg-primary` y reconoció que no aplicó la pauta de ampliar el catálogo.

### Respuesta

HALLAZGOS.md queda con tres puntos numerados, una línea cada uno. No he tocado código ni el hook.

Contrasté las afirmaciones de prompts.md y el HALLAZGOS.md anterior con los archivos:

- Punto 1: components/ui tiene 5 piezas en HEAD y ahora. Los colores a pelo fuera de index.css son 0 en HEAD y 0 tras la parte A. Hoy hay 1, bg-[#1D4ED8] en la línea 31, el de la prueba de B. Corregí una cosa del texto anterior: ese cambio sustituyó a bg-primary, así que la barra ya no usa ese valor con nombre. Hoy solo usa bg-muted y text-muted-foreground.

- Punto 2: el texto anterior suavizaba el resultado. Corregí eso: había visto el listado de ui y la pauta de CLAUDE.md de traer piezas con npx shadcn@latest add, y aun así escribí un div a mano en vez de añadir progress.

- Punto 3: Edit envió new_string h-full bg-[#1D4ED8], y el hook lo busca con grep -nFx como línea completa (línea 60). No lo encuentra dentro de la línea indentada. Reproduje esa entrada y la salida fue vacía con exit 0, es decir, sin aviso. Con la línea completa sí avisa con task-progress.tsx:31.

No pude leer el registro del harness, así que que no avisara en la escritura real es una conclusión por reproducción, no una lectura directa. Mis pruebas simuladas usaban líneas completas, por eso este caso se me escapó.

### Comprobación posterior

La lectura directa del registro local de Claude Code confirma que no se registró ningún `AVISO de colores-a-pelo.sh` para la escritura real. La conclusión de Claude por reproducción coincide con esa evidencia.

---
