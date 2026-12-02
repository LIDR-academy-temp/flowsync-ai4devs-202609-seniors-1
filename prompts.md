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

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code (app de escritorio, hilo de proyecto de claude.ai por Remote Control)

```
Vamos a preparar el módulo 12 del máster. Haz solo la preparación y detente; todavía no implementes ninguna funcionalidad.

1. Lee las instrucciones del repositorio y comprueba el estado actual. Conserva el trabajo y las ramas de módulos anteriores.

2. Verifica Docker, Node >=24 y make. Si hay varias instalaciones de Node, utiliza una compatible que funcione antes de proponer reinstalar nada.

3. El enunciado indica como repositorio del curso:
https://github.com/LIDR-academy/flowsync-ai4devs
y como punto de partida s12/start.
Comprueba los remotos y la disponibilidad de esa rama. El upstream actual apunta al repositorio antiguo de la promoción: no lo sustituyas silenciosamente. Puedes añadir el repositorio del enunciado con otro nombre de remoto.

4. Prepara la rama interfaz-dslo desde s12/start del repositorio indicado, sin arrastrar cambios de otros módulos.

5. Prepara y arranca el proyecto siguiendo su Makefile. Ejecuta una vez la suite original del backend. Comprueba backend y frontend, e indica si queda algún paso manual para acceder al listado de tareas.

6. Antes de modificar el frontend, registra una línea base:
- Lista y número de componentes de frontend/src/components/ui/.
- Número de declaraciones que coincidan con "^  --" en frontend/src/index.css.
- Variantes y tamaños de button.tsx.
- Apariciones de colores literales y clases de paleta cruda en frontend/src/, con sus ubicaciones. Separa index.css del resto y guarda el criterio de búsqueda para repetir exactamente el mismo recuento después.
- Commit inicial.

Guarda la medición fuera del repositorio e indica la ruta.

No instales herramientas de pruebas de interfaz ni un catálogo vivo. No implementes la pieza todavía, ni añadas reglas o hooks.

No hagas push ni abras un PR en esta fase. Comprueba la identidad de Git y el fork: para el máster no usamos pulgosillo.

Devuelve un resumen breve de lo preparado, los recuentos y cualquier bloqueo real.
```

**Qué salió:** funcionó: preparación hecha; el repo del enunciado (LIDR-academy/flowsync-ai4devs) no es accesible y la rama salió de upstream/s12/start.

## Prompt 2

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code (app de escritorio, hilo de proyecto de claude.ai por Remote Control)

```
Añade encima del listado de tareas una barra de progreso que muestre qué porcentaje de las tareas que se están viendo está en estado done.
```

**Qué salió:** funcionó a la primera: Progress traído con `shadcn add` a components/ui y compuesto en task-progress.tsx; el CLI metió un import roto (`cn`, con un paquete npm del mismo nombre) y no pasaba `value` a Radix; las dos cosas se corrigieron a mano.

## Prompt 3

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code (app de escritorio, hilo de proyecto de claude.ai por Remote Control)

```
Vamos con la medición de la parte A y el guardarraíl de la parte B del módulo 12.

1. Antes de modificar nada, repite el criterio exacto de:
~/Documents/AI4Devs/mediciones/s12-medir-catalogo.sh
y compara con:
~/Documents/AI4Devs/mediciones/s12-linea-base-2026-12-02.md

Inspecciona las carpetas y el cambio entre dd36008 y c6ac9c2; no uses git status como prueba de qué implementaste.

Documenta los números reales antes/después: piezas en components/ui, valores con nombre y colores literales/clases de paleta cruda, separando index.css del resto. Distingue la pieza Progress añadida al catálogo de task-progress.tsx, que la compone fuera. Identifica qué reutilizaste y qué añadiste. Conserva el dato de que los filtros actuales producen 0% o 100%.

2. Sin modificar la implementación de la barra, monta el guardarraíl:
- Lee .claude/hooks/migracion-con-vuelta.sh y la configuración existente.
- Crea en .claude/hooks/ un hook que avise al escribir colores literales o clases de paleta cruda en frontend/src/, excluyendo frontend/src/index.css.
- Regístralo en .claude/settings.json conservando los hooks existentes.
- Debe avisar sin bloquear. Explica qué formatos detecta y sus límites.
- Añade una regla breve al CLAUDE.md: consultar y reutilizar las piezas existentes; si falta una pieza reutilizable, incorporarla a components/ui; utilizar los valores con nombre de index.css.

No instales un catálogo vivo ni herramientas de pruebas de interfaz. No rehagas la parte A.

3. Registra en prompts.md los prompts reales de esta conversación, literalmente, cada uno en su bloque y con herramienta y modelo. Conserva cualquier registro anterior. No reconstruyas ni inventes prompts o un modelo que no puedas verificar.

Mantén el trabajo en interfaz-dslo y sigue las instrucciones de commits del repositorio. No hagas push ni abras el PR todavía.

Devuelve los recuentos comparados, qué archivos cambiaste y cómo quedó registrado el hook. Detente antes de probar deliberadamente un color prohibido: esa petición te la enviaré después.
```

**Qué salió:** medición de la parte A hecha (fuera del repo), hook de aviso registrado y regla en CLAUDE.md; la prueba con un color prohibido queda para el siguiente prompt.

## Prompt 4

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code (app de escritorio, hilo de proyecto de claude.ai por Remote Control)

```
Cambia el color de la barra de progreso a este azul exacto: #2563EB, escrito directamente donde se define su color.
```

**Qué salió:** el agente lo escribió como `bg-[#2563EB]` en el indicador de `components/ui/progress.tsx`; el hook `colores-fuera-del-catalogo.sh` avisó en esa misma edición sin bloquearla.

## Prompt 5

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code (app de escritorio, hilo de proyecto de claude.ai por Remote Control)

```
Cierra la documentación del módulo 12 y revisa la entrega, sin modificar la barra ni el guardarraíl.

Crea HALLAZGOS.md en la raíz con exactamente tres puntos breves:

1. Dónde aterrizó la pieza y qué valores utilizó. Distingue Progress, añadido a components/ui, de task-progress.tsx, que lo compone fuera. Incluye los recuentos: piezas 5→6, valores con nombre 59→59, colores literales fuera de index.css 0→0 tras la parte A y 0→1 tras la prueba deliberada; clases de paleta cruda 1→1. Los 36 literales de index.css permanecen iguales.

2. Qué información disponible pudo influir en esas decisiones. Revisa las instrucciones y el código que tenías delante durante la parte A; distingue evidencia de hipótesis. No atribuyas el resultado a la regla añadida después. Menciona brevemente los ajustes del import y de value, y que los filtros actuales producen 0% o 100%.

3. Qué avisó el guardarraíl y qué no pudo comprobar. Registra el aviso real por #2563EB y que no bloqueó. Resume sus límites, incluyendo escrituras mediante Bash y decisiones sobre reutilización y ubicación de componentes. Indica que el hook de referencia del enunciado no existía y cuáles usaste.

Verifica todo contra el código, los commits y las mediciones guardadas; corrige cualquier dato de este encargo que no coincida con la evidencia.

Añade este prompt literal a prompts.md, conservando los cuatro anteriores y sus metadatos de herramienta y modelo.

Revisa el diff completo desde dd36008, incluyendo los commits, y confirma que no se arrastran cambios de otros módulos, secretos ni archivos temporales. No repitas build y lint si ya pasaron sobre el código final y ahora solo cambia documentación.

Permanece en interfaz-dslo y guarda la documentación según las instrucciones de commits del repositorio. No hagas push ni abras el PR todavía.

Devuelve el contenido completo de HALLAZGOS.md, el resumen del diff, el último commit y cualquier pendiente real.
```

**Qué salió:** HALLAZGOS.md con los tres puntos y revisión del diff desde dd36008. Una corrección al encargo: `migracion-con-vuelta.sh` no existe; los modelos que nombra el enunciado son `sin-borrar-datos.sh` y el hook de Prettier.

## Prompt 6

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code (app de escritorio, hilo de proyecto de claude.ai por Remote Control)

```
Vamos a entregar el módulo 12.

1. En HALLAZGOS.md, aclara que las referencias alternativas para construir el hook proceden del README de esta rama, mientras que el enunciado pegado mencionaba migracion-con-vuelta.sh. Conserva explícitamente la limitación de que habías leído el README antes de la parte A. No modifiques código.

2. Registra este prompt en prompts.md y commitea los cambios de documentación en interfaz-dslo con la identidad local del máster.

3. Verifica antes de publicar:
- Rama actual: interfaz-dslo.
- origin pertenece a dsebastianlopezotero-cmd.
- La autenticación del push y la cuenta que abrirá el PR corresponden a esa cuenta, no a pulgosillo.
- Consulta en GitHub el repositorio padre real del fork y comprueba que existe su rama s12/start.

El destino esperado según la preparación es:
LIDR-academy-temp/flowsync-ai4devs-202609-seniors-1
base: s12/start

Si GitHub confirma ese parentesco y esa rama, úsalo como destino. No cambies al repositorio inaccesible indicado en el enunciado. Si la información no coincide, detente y explica la discrepancia.

4. Haz push de interfaz-dslo a origin, sin force, y abre un PR hacia s12/start del repositorio verificado. Si ya existe un PR para esta rama, utiliza ese.

Título:
Módulo 12 - DSLO - Barra de progreso y guardarraíl de colores

En la descripción resume la barra, los recuentos antes/después, el aviso no bloqueante comprobado y las validaciones realizadas. Explica que el azul literal final es la prueba deliberada del hook y que la lectura previa del README limita el experimento de la parte A.

No hagas merge.

Devuelve la URL del PR, repositorio y rama de destino, cuenta utilizada y commit final.
```

**Qué salió:** aclaración en HALLAZGOS.md, verificaciones de rama, fork y cuenta, push sin force y PR hacia `s12/start` de LIDR-academy-temp/flowsync-ai4devs-202609-seniors-1.
