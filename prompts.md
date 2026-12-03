# Prompts

Aquí van **todos los prompts que lanzaste** para hacer el ejercicio, en el orden en que los lanzaste, con el modelo y la herramienta de cada uno.

Esto no es papeleo. Lo que se revisa es **cómo pediste las cosas**, no solo lo que salió: un resultado flojo con un prompt bueno y un resultado flojo con un prompt vago necesitan feedback distinto, y sin este archivo no se distinguen.

## Prompt 1

**Modelo:** Codex (GPT-6)
**Herramienta:** Codex, terminal (`functions.exec`) · **Tiempo:** 30 s

```
Lee el formato de `prompts.md` y vamos rellenándolo según entren los prompts, con cada sección completa.

### Cómo registrar cada prompt

- Añade una sección numerada por cada prompt, en el orden acordado.
- Copia el texto del prompt dentro de su propio bloque de código y conserva literalmente lo que yo haya escrito.
- Indica el modelo y la herramienta; añade el tiempo en la misma línea que la herramienta.
- Debajo de `Qué salió`, escribe solo una frase que resuma el resultado de ejecutar ese prompt.
- Cuando redactes un prompt nuevo, usa cabeceras claras y un tono coloquial.
```

**Qué salió:** Lee la plantilla y registra el formato acordado para las entradas.

## Prompt 2

**Modelo:** Codex (GPT-6)
**Herramienta:** Codex, terminal (`functions.exec`) · **Tiempo:** 0,8s

```
Lee `CLAUDE.md` y `README.md` antes de empezar. Usa también las instrucciones locales y la documentación relevante para entender el proyecto, sus reglas y el objetivo de la tarea.

### Reglas para proteger el trabajo existente y controlar cambios

- Antes de proponer cambios, inspecciona la rama y el estado del repositorio. Conserva los cambios existentes del usuario.
- No sobrescribas, elimines, muevas ni reformatees archivos que tengan cambios del usuario.
- La lectura y el análisis no autorizan escrituras. Antes de editar o crear archivos —incluidos código, documentación, prompts, configuración, hooks e instrucciones del agente—, presenta qué cambiarías y por qué, y espera mi aprobación explícita.
- Si cambia el alcance aprobado o aparece un archivo adicional que no estaba incluido, vuelve a consultar antes de tocarlo.
- Sin autorización explícita, no cambies ramas; no hagas staging, commits, push, PR ni merges; no instales dependencias; no regeneres código; no ejecutes migraciones, seeders ni operaciones de base de datos; no arranques servicios que escriban datos; y no publiques ni despliegues.
- Puedes hacer inspecciones de solo lectura. Antes de ejecutar pruebas o comandos con efectos inciertos sobre archivos, bases de datos, servicios o recursos externos, explica el posible efecto y pide aprobación.
- Al informar, separa lo leído, lo observado y lo propuesto. No afirmes que una regla, cambio o prueba está implementada si solo la redactaste o recomendaste.
- Si falta autorización para continuar, detente tras presentar el plan concreto.
```

**Qué salió:** Redacta reglas para leer primero la documentación y pedir autorización antes de cambios, sin aplicarlas al harness.

## Prompt 3

**Modelo:** Codex (GPT-6)
**Herramienta:** Codex, terminal (`functions.exec`) · **Tiempo:** 0,6s

```
Comprueba el catálogo antes de tocar nada
Es tu línea de partida, y mirarla ahora es lo que hace que el resultado del ejercicio signifique algo. Dos comandos y un vistazo:
ls frontend/src/components/ui          # qué piezas con nombre existen
grep -c "^  --" frontend/src/index.css # cuántos valores con nombre hay declarados

Apunta esos dos números, el de piezas con nombre y el de valores con nombre. Y abre un momento frontend/src/components/ui/button.tsx para ver qué variantes y qué tamaños declara el botón: es el vocabulario que ya existe, y no te lo va a contar nadie más.

🔎 Y busca, antes de empezar, valores de color escritos a pelo en frontend/src/. Hexadecimales (#1D4ED8) o clases de paleta cruda (bg-blue-600). Apunta cuántos encuentras. Ese número es la otra mitad de tu línea de partida, y sin él la parte B del ejercicio no se puede responder.
```

**Qué salió:** La revisión inicial encontró 5 piezas, 59 valores con nombre y 0 colores crudos; el botón declara seis variantes y ocho tamaños.

## Prompt 4

**Modelo:** Codex (GPT-6)
**Herramienta:** Codex, terminal (`functions.exec`) · **Tiempo:** ≈31 s de redacción (borrador no ejecutado)

```
### Objetivo

Añade encima del listado de tareas una barra que muestre qué porcentaje de las tareas que se están viendo ya está terminado.

### Cómo quiero que trabajes

Haz una sola pasada y resuelve los detalles de la interfaz con tu criterio. Limítate a lo necesario para mostrar ese progreso; no vuelvas a corregirlo ni a retocarlo después.

### Cuando termines

Cuéntame brevemente dónde quedó la pieza, qué elementos existentes aprovechaste y qué decisiones tomaste para mostrar el progreso.
```

**Qué salió:** Guarda el borrador estructurado después de implementar la barra y no lo usa para cambiarla.

## Prompt 5

**Modelo:** Codex (GPT-6)
**Herramienta:** Codex, terminal (`functions.exec`) · **Tiempo:** 38 s (desde el inicio de la revisión hasta guardar el prompt)

```
### Qué quiero que revises

Revisa el cambio de la barra que ya está hecho y compáralo con la línea de partida.

### Límites

- Esta revisión es solo de lectura: no edites, corrijas ni pidas rehacer nada.
- Mira las carpetas y el historial para localizar el resultado; no uses `git status`.

### Qué necesito saber

- ¿Dónde quedó la pieza nueva respecto de las piezas compartidas que ya existían?
- ¿Cuántos colores escritos directamente aparecen ahora frente al recuento inicial?
- ¿Se reutilizó una pieza existente o se construyó la barra con elementos propios?
```

**Qué salió:** La barra quedó en `frontend/src/components/task-progress.tsx`, fuera de las 5 piezas UI; usa colores con nombre, mantiene los colores crudos en 0 (0 antes y después; 59 valores con nombre) y se construye con `section` y `div`, sin reutilizar otra barra.

## Prompt 6

**Modelo:** Codex (GPT-6)
**Herramienta:** Codex, terminal (`functions.exec`) · **Tiempo:** 30s

```
### El aviso de color

Añade un hook que se active después de editar algo dentro del código del frontend y avise si encuentra un color literal o una clase de paleta cruda. Que el aviso explique qué encontró y sugiera usar un valor con nombre, pero que nunca bloquee la edición. Deja fuera el archivo donde se declaran esos valores.

### La regla para piezas nuevas

Actualiza las instrucciones del repositorio para que una pieza de interfaz nueva parta de una pieza existente o se añada al conjunto reutilizable del proyecto; evita dibujar desde cero un control que ya tenga equivalente.

### La prueba

Después, pide a propósito un cambio de color escrito directamente y comprueba qué aviso aparece y si la edición sigue adelante.
```

**Qué salió:** Implementó y registró el hook no bloqueante, añadió la regla en `CLAUDE.md` y, al probar `bg-blue-600`, el aviso apareció sin impedir la edición (código de salida 0).

## Prompt 7

**Modelo:** Codex (GPT-6)
**Herramienta:** Codex, terminal (`functions.exec`) · **Tiempo:** 0,04s de ejecución del hook (simulación de PostToolUse)

```
### Probemos el aviso

Cambia el color de la barra a azul usando la clase directa `bg-blue-600`. No cambies nada más y dime qué aviso aparece y si la edición siguió adelante.
```

**Qué salió:** El hook avisó de que `bg-blue-600` era un color escrito directamente y permitió continuar con la edición (código de salida 0).


## Prompt 8

**Modelo:** Codex (GPT-6)
**Herramienta:** Codex, terminal (`functions.exec`) · **Tiempo:** 30s

```
### Lo que quiero dejar por escrito

Escribe `HALLAZGOS.md` en la raíz con exactamente tres líneas, una por cada punto, basadas en lo que ocurrió en esta tarea.

### Las tres líneas

1. Di dónde quedó la barra, si entró en el conjunto de piezas reutilizables y cuántos colores escritos directamente había antes y después.
2. Explica qué crees que llevó a esa decisión mirando qué contexto tenía el agente cuando implementó la barra; separa los hechos de la inferencia.
3. Cuenta qué detectó el aviso y qué queda fuera de su alcance, incluida la prueba deliberada con el color azul.

### Cómo quiero que lo hagas

Haz una sola pasada, no retoques la implementación y no uses `git status` para localizar el cambio. Deja las tres líneas concretas y sin suavizar una diferencia entre lo esperado y lo que pasó.
```

**Qué salió:** Redactó y guardó un prompt estructurado para escribir las tres líneas de hallazgos.

## Prompt 9

**Modelo:** Sonnet (según la configuración de `adversarial-reviewer`)
**Herramienta:** Claude Code, agente `adversarial-reviewer` · **Tiempo:** 1 min 05 s de redacción (agente no ejecutado)

```
### Encargo

Revisa el ejercicio completo con mirada adversarial: intenta encontrar motivos concretos por los que no debería darse por bueno.

### Qué revisar

- Contrasta la tarea con el README y las instrucciones del repositorio; consulta las especificaciones de OpenSpec si las hay.
- Revisa la barra y su integración, el hook y su registro, la regla de componentes nuevos, `HALLAZGOS.md` y `prompts.md`.
- Comprueba si el prompt literal de la Parte A está registrado, si las mediciones y conclusiones de hallazgos se sostienen, y si los prompts distinguen lo ejecutado de los borradores.
- Busca fallos de comportamiento, casos límite, falsas alarmas o colores que se escapen del hook, conflictos entre la configuración y las reglas escritas, y cualquier requisito de entrega que falte.
- Si una comprobación requiere Git, ejecutar código o acceder a un servicio y no puedes hacerla, indícala como no verificada en vez de asumir el resultado.

### Límites

Haz una revisión de solo lectura: no edites, formatees ni arregles nada. No suavices un hallazgo para hacer que el ejercicio parezca completo.

### Qué necesito de vuelta

Devuelve solo hallazgos priorizados como crítico, alto o medio, cada uno con evidencia concreta (archivo y línea), el requisito afectado y el escenario que lo demuestra. Si no encuentras ninguno, sigue buscando y explica qué verificaste.
```

**Qué salió:** Guardé un prompt para revisar adversarialmente el ejercicio completo; todavía no se lo he pasado al agente.
