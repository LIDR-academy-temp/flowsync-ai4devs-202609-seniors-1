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
# 1. CONTEXTO / ROLE

Eres un ingeniero de QA/backend que trabaja con desarrollo guiado por especificación (spec-driven development) y con la práctica de "contrato primero, rojo primero". Trabajas sobre un backend que consume una aplicación cliente por HTTP. Las reglas de negocio están escritas en OpenSpec (`openspec/specs/`) desde antes de que existiera el código, y esa especificación es la fuente de verdad. Si el código y la spec discrepan, tiene razón la spec.

El requisito «Cuándo una tarea está vencida», en `openspec/specs/tasks/spec.md`, hoy no tiene ningún test. Tu trabajo es cubrirlo y dejar a la vista, en rojo, lo que la implementación actual no cumple. No debes arreglarlo.

# 2. OBJETIVO / TAREA

Escribe tests funcionales que ejerzan, entrando por HTTP, el Requirement **«Cuándo una tarea está vencida»** de `openspec/specs/tasks/spec.md`. Escribe **un test por Scenario**. Esa es la única unidad de trabajo: no elijas otro Requirement.

Pasos:
1. Lee el Requirement completo y todos sus Scenarios. Los Scenarios son el enunciado: no inventes casos ni omitas ninguno.
2. Lee los tests existentes de `backend/tests/functional/` para copiar su forma de aislamiento (setup, teardown, base de datos, helpers, autenticación). Reutiliza esa forma y no inventes otra.
3. Escribe un único archivo de tests funcionales en `backend/tests/` (o en `backend/tests/functional/`, siguiendo la convención existente). Cada test:
   - crea la tarea por HTTP con los datos que fija el Scenario;
   - toma el identificador de la **respuesta de la creación**;
   - consulta la tarea por HTTP pasando en la petición el **día de referencia** que fija el Scenario;
   - comprueba el campo `isOverdue` del **cuerpo de la respuesta**.
4. Ejecuta `make test-e2e` y conserva la **salida completa**, sin resumir.
5. Verifica que cada test falla por la razón correcta: una aserción sobre `isOverdue` que no se cumple, no un error de configuración, de importación, de red o de datos. Si algún test falla por otra razón, corrige el test (nunca la implementación) hasta que el rojo sea el del contrato.

**Corte fijo:** el ejercicio termina con los tests escritos y en rojo. No arregles la implementación.

# 3. CRITERIOS DE ÉXITO EXPLÍCITOS

- [ ] Hay exactamente un test por cada Scenario del Requirement, nombrado de forma que se pueda rastrear al Scenario (cita el nombre o el título del Scenario).
- [ ] Todos los tests entran por HTTP y comprueban `isOverdue` en el cuerpo de la respuesta.
- [ ] `make test-e2e` se ha ejecutado y entrego su salida íntegra.
- [ ] Los tests fallan por la razón correcta, y para cada fallo indico qué Scenario incumple la implementación y por qué (valor esperado frente a valor recibido).
- [ ] Si algún test pasa en verde, lo señalo y explico por qué: una de dos, la implementación ya cumple ese Scenario, o el test no comprueba nada. Descarta la segunda posibilidad antes de dar la primera.
- [ ] `git status` / `git diff --stat` muestra cambios **solo** bajo `backend/tests/`.
- [ ] Ningún test depende de la fecha de hoy ni de un reloj.
- [ ] Ningún test tiene un identificador escrito a mano.

# 4. RESTRICCIONES / ANTIPATTERNS

Ninguna es decorativa:

- **No toques nada fuera de `backend/tests/`.** Ni el modelo, ni el transformer, ni el controlador, ni la spec, ni el Makefile ni la configuración. Si cambias implementación mientras escribes el test, el test nace verde y no comprueba nada. Si crees que hace falta tocar algo fuera, para y repórtalo (ver sección 6).
- **Prohibido llamar a métodos internos** (modelo, servicio, helper de dominio) para comprobar la regla. Se comprueba lo que sale en la respuesta HTTP, en el campo `isOverdue`.
- **El día de referencia se pasa en la petición.** Prohibido `now()`, `Date.now()`, `new Date()` sin argumentos, `today()`, mocks de reloj, fake timers o cualquier dependencia del tiempo real. Usa fechas fijas y explícitas.
- **No inventes otra forma de aislamiento.** Usa la de `backend/tests/functional/` (mismo setup, mismo teardown, mismos helpers). No crees fixtures globales, bases de datos paralelas ni mocks nuevos.
- **No des por hecho ningún identificador.** Nada de `id = 1`, `/tasks/1` ni UUIDs fijos. Usa el que devuelva la creación.
- **No elijas otro Requirement** ni amplíes el alcance con tests extra "ya que estás".
- **No relajes un test para que pase** ni lo marques como `skip`, `todo` o `xfail`. Un test en rojo es el resultado esperado.
- **No resumas la salida de `make test-e2e`** ni la reduzcas a "pasó / no pasó".
- **No inventes Scenarios** que no estén en la spec, ni reinterpretes los que hay para que encajen con el comportamiento actual del código.

# 5. RECURSOS

- `openspec/specs/tasks/spec.md`: Requirement «Cuándo una tarea está vencida» y sus Scenarios (fuente de verdad).
- `backend/tests/functional/`: tests existentes, que sirven de modelo de estructura y de aislamiento.
- `make test-e2e`: comando para ejecutar los tests funcionales.
- Lectura del código de la aplicación (rutas, controlador, transformer): permitida **solo para descubrir cómo se pasa el día de referencia y cuál es el contrato HTTP** (rutas, parámetros, forma del cuerpo). No se modifica.

# 6. CLARIFICACIÓN

Antes de escribir, comprueba lo siguiente. Si algo no se resuelve leyendo la spec y los tests existentes, **pregunta** antes de seguir en vez de adivinar:

- Si no encuentras el Requirement «Cuándo una tarea está vencida» tal como se nombra, o hay varios candidatos, para y pregunta.
- Si la spec no dice cómo se pasa el día de referencia a la petición (parámetro de consulta, cabecera, campo del cuerpo), léelo en las rutas y el controlador sin modificarlos. Si sigue sin quedar claro, pregunta.
- Si un Scenario es ambiguo o contradice a otro, no elijas una interpretación en silencio: cítalo y pregunta.
- Si hay dos formas de aislamiento distintas en `backend/tests/functional/`, pregunta cuál seguir.
- Si `make test-e2e` falla por entorno (servicio caído, dependencia ausente) y no por los tests, repórtalo con la salida completa en vez de improvisar un workaround.
- Si para que el test compile o se ejecute parece imprescindible tocar algo fuera de `backend/tests/`, no lo hagas: describe qué y por qué.

Si el espacio de decisiones es claro, no preguntes: empieza.

**Entrega final:** (1) la ruta del archivo de tests creado, (2) la tabla Scenario → test → resultado (rojo/verde) con el motivo del fallo.
```

**Qué salió:** (opcional, una línea) funcionó a la primera / tuve que insistir / me inventó una ruta que no existe.
```
# Tests del Requirement «Cuándo una tarea está vencida»

Los 7 tests están escritos, uno por Scenario. 3 fallan en rojo por la razón correcta (una aserción sobre `isOverdue`). Los otros 4 pasan, pero solo porque la implementación devuelve `isOverdue: false` en todos los casos.

## 1. Archivo

`backend/tests/functional/tasks/overdue.spec.ts`

Copia el aislamiento de `assignee.spec.ts` y `trash.spec.ts`: `withGlobalTransaction()` en cada test, y la cuenta con `User.create` más login por HTTP. Cada test sigue siempre el mismo camino, todo por HTTP:

- crea la tarea con `POST /api/v1/tasks` y toma el `id` de esa respuesta;
- pone la fecha con `PUT /api/v1/tasks/:id/due-date`, porque la creación no la admite;
- cuando el Scenario lo pide, cambia el estado con `PATCH /api/v1/tasks/:id/status`;
- lee `isOverdue` en `GET /api/v1/tasks/:id?today=…`.

El día de referencia es siempre una fecha fija (`2026-08-13`) y no hay ningún identificador escrito a mano.

## 2. Scenario → test → resultado

| Scenario | Resultado | Motivo |
|---|---|---|
| «Fecha del día anterior» | 🔴 rojo | `isOverdue`: se esperaba `true` y llega `false` (`overdue.spec.ts:103`) |
| «Vencer hoy todavía no es estar vencida» | 🟢 verde | sale `false`, pero la API lo devuelve siempre (ver abajo) |
| «Fecha futura» | 🟢 verde | igual que el anterior |
| «Sin fecha no se vence nunca» | 🟢 verde | aquí sí cumple: si no hay fecha, el modelo devuelve `false` |
| «Darla por hecha la deja de vencer» | 🔴 rojo | antes de pasarla a `done`, la tarea de ayer ya llega con `isOverdue: false` en vez de `true` (`:160`) |
| «Una tarea hecha con la fecha pasada» | 🟢 verde | sale `false`, pero porque la API lo devuelve siempre, no porque mire el estado |
| «Aplazar resuelve el vencimiento» | 🔴 rojo | antes de aplazarla, la tarea de ayer llega con `isOverdue: false` en vez de `true` (`:195`) |

## Por qué los tests verdes no prueban que se cumpla

Cada uno comprueba `strictEqual(isOverdue, false)`, así que se pondría en rojo con `true` o si faltara el campo. La aserción es real. Pero el primer test demuestra que la API también devuelve `false` para una tarea que sí está vencida, así que esos tres verdes son casuales.

La causa más probable: `isOverdueOn` (`app/models/task.ts:74`) compara `this.dueDate < referenceDay`, y la fecha llega del driver de pg como un `Date`, no como el texto que declara `database/schema.ts`. Al comparar un `Date` con un texto el resultado es siempre `false`. Además, el método no comprueba el estado `done`: cuando se arregle la comparación, «Una tarea hecha con la fecha pasada» se pondrá en rojo.

## Una corrección del test por el camino

En la primera ejecución, 4 tests fallaban por otra razón. Comprobaban que `dueDate` llegara como `2026-08-12`, y la API lo devuelve como `2026-08-12T00:00:00.000Z`. Ese formato es de otro Requirement («La fecha es un día, no un instante»), así que se cambió por `assert.isNotNull(dueDate)`. Así cada rojo es el de `isOverdue`. Ese incumplimiento queda fuera del alcance, pero existe.

## Salida de `make test-e2e`

Resultado de la última ejecución: `Tests 44 passed, 3 failed (47)`. La salida completa se entregó en la sesión.

## `git status`

Lo único nuevo es `backend/tests/functional/tasks/overdue.spec.ts`. `git diff --stat` también lista `backend/.adonisjs/*` y `prompts.md`, pero esos ya estaban modificados al empezar la sesión y no se tocaron. No se hizo commit.
```

---

## Prompt 2

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
# 1. CONTEXTO / ROLE

Eres un ingeniero de QA/backend que trabaja con desarrollo guiado por especificación y con la práctica de "contrato primero, rojo primero". Ya existe la Parte A: un archivo de tests funcionales por HTTP (`backend/tests/functional/tasks/overdue.spec.ts`) que cubre el Requirement «Cuándo una tarea está vencida» de `openspec/specs/tasks/spec.md`. Su resultado fue 3 tests en rojo y 4 en verde, y los verdes lo son por casualidad: la API devuelve `isOverdue: false` en todos los casos.

La sospecha de la Parte A es que `isOverdueOn` (`backend/app/models/task.ts`) compara `this.dueDate < referenceDay` cuando `dueDate` llega del driver de pg como objeto `Date` y no como texto, y que tampoco comprueba el estado `done`. Eso es una hipótesis, no un hecho: tu trabajo es dejarla a la vista con tests, no darla por buena ni corregirla.

# 2. OBJETIVO / TAREA

Baja la regla al nivel donde vive. Crea `backend/tests/unit/` (hoy no existe) y escribe ahí tests unitarios que llamen directamente a `isOverdueOn`, **sin servidor y sin base de datos**.

Casos obligatorios (sus bordes):
1. Fecha anterior al día de referencia y tarea sin hacer → vencida.
2. Fecha exactamente igual al día de referencia → no vencida.
3. Fecha posterior al día de referencia → no vencida.
4. Sin fecha → no vencida.
5. Tarea ya hecha, con la fecha pasada → no vencida.

Caso adicional que no sale de la spec:
6. La regla se comporta igual si la fecha le llega como **texto** o como **objeto de fecha**. No lo pide ningún requisito de producto: sale de preguntarse cómo llega el dato de verdad (el driver de pg entrega un `Date`). Cubre al menos los casos 1, 2 y 3 en las dos representaciones, de modo que quede demostrado si el comportamiento es el mismo o no.

Pasos:
1. Lee `isOverdueOn` y el modelo `Task` (firma, tipos, campos, valores de estado, tipo declarado de `dueDate` en `database/schema.ts`). Averigua qué parámetros recibe y cómo se marca una tarea como hecha.
2. Lee la configuración de tests (`package.json`, `adonisrc.ts`, `tests/bootstrap.ts`, `Makefile`) para saber cómo se ejecuta una suite unitaria y si ya existe una.
3. Escribe los tests unitarios, instanciando la tarea en memoria, sin persistirla.
4. Ejecútalos y conserva la **salida completa**.
5. Verifica que cada fallo sea una aserción sobre el resultado de la regla, y no un error de arranque, de importación o de conexión a base de datos.

**Corte fijo:** el ejercicio termina con los tests escritos y a la vista, en rojo donde corresponda. No arregles la implementación.

# 3. CRITERIOS DE ÉXITO EXPLÍCITOS

- [ ] Existe `backend/tests/unit/` con tests para los 5 bordes y para el caso del texto frente al objeto de fecha.
- [ ] Cada test llama directamente a `isOverdueOn`, sin HTTP, sin servidor y sin base de datos. Ejecutarlos con la base de datos apagada debe dar el mismo resultado.
- [ ] Los tests usan fechas fijas y explícitas, nunca la fecha de hoy ni un reloj.
- [ ] Cada fallo es una aserción sobre el valor devuelto (esperado frente a recibido), no un error de configuración.
- [ ] Entrego la salida completa de la ejecución, sin resumir.
- [ ] Entrego una tabla caso → test → resultado (rojo/verde) con el motivo de cada fallo, y contrasto cada resultado con la hipótesis de la Parte A (comparación `Date` frente a texto; falta de comprobación de `done`), diciendo si se confirma o se refuta.
- [ ] Si algún test pasa en verde, explico por qué: o la regla ya lo cumple, o el test no comprueba nada. Descarto lo segundo antes de afirmar lo primero (por ejemplo, comprobando que la aserción fallaría con el valor contrario).
- [ ] `git status` / `git diff --stat` muestra solo archivos nuevos o modificados bajo `backend/tests/`.

# 4. RESTRICCIONES / ANTIPATTERNS

- **No arregles la implementación.** No toques `isOverdueOn`, el modelo, el transformer ni el controlador. Si el test nace verde porque cambiaste la regla, no comprueba nada.
- **Sin servidor ni base de datos.** Prohibido arrancar la aplicación, abrir conexiones, usar `withGlobalTransaction()`, `Task.create`, `User.create`, el cliente HTTP o cualquier helper funcional que dependa de ellos.
- **No uses mocks de la regla** ni sustituyas `isOverdueOn` por una copia en el test. Se prueba la función real.
- **No uses la fecha de hoy ni un reloj**: nada de `now()`, `Date.now()`, `new Date()` sin argumentos, `today()`, fake timers ni mocks de reloj. El día de referencia se pasa como argumento.
- **Cuidado con las zonas horarias.** Construye los objetos `Date` de forma determinista (por ejemplo, con `Date.UTC` o con una cadena ISO con `Z`), de modo que el resultado no dependa de la zona del equipo que ejecuta el test.
- **No relajes ni adaptes un test para que pase**, ni uses `skip`, `todo` o `xfail`. Un test en rojo es un resultado válido y esperado.
- **No inventes casos de producto** fuera de los seis indicados. El sexto es el único que no sale de la spec.
- **No elimines ni modifiques** los tests funcionales de la Parte A.
- **No escribas fuera de `backend/tests/`** (la excepción posible, el registro de la suite, se trata en la sección 6).
- No resumas la salida de la ejecución ni la reduzcas a "pasó / no pasó".

# 5. RECURSOS

- `backend/app/models/task.ts`: `isOverdueOn`, el modelo `Task` y sus campos (solo lectura).
- `backend/database/schema.ts`: tipo declarado de `dueDate`.
- `openspec/specs/tasks/spec.md`: Requirement «Cuándo una tarea está vencida» (para los nombres y la intención de los casos).
- `backend/tests/functional/tasks/overdue.spec.ts`: tests de la Parte A, para mantener coherencia de nombres y para contrastar resultados.
- `package.json`, `adonisrc.ts`, `tests/bootstrap.ts`, `Makefile`: para descubrir cómo se declara y se ejecuta una suite de tests.

# 6. CLARIFICACIÓN

Si algo no se resuelve leyendo el código y la configuración, **pregunta antes de seguir** en vez de adivinar:

- **Suite unitaria no registrada.** Si el runner no tiene una suite `unit` y registrarla exige tocar un archivo fuera de `backend/tests/` (por ejemplo `adonisrc.ts`), no lo hagas en silencio: repórtalo y pregunta si lo autorizo. Mientras tanto, comprueba si puedes ejecutar el archivo de tests por ruta sin tocar nada fuera.
- **Instanciación del modelo.** Si `Task` (un modelo Lucid) no se puede instanciar sin arrancar la aplicación o sin conexión a base de datos, describe el problema y propón opciones (por ejemplo, instanciar con el booteo mínimo del modelo, o invocar el método con un `this` mínimo) antes de elegir una.
- **Firma de `isOverdueOn`.** Si el día de referencia puede recibirse como texto, como `Date` o como otro tipo, y no queda claro cuál es el contrato, pregunta qué representaciones debe aceptar.
- **Cómo se marca "hecha".** Si el estado `done` se representa de más de una forma (campo, enumeración, fecha de finalización), usa la que usa la aplicación y dilo; si hay dudas, pregunta.
- **Qué resultado esperar en el caso 6.** Si no está claro si "se comporta igual" significa el mismo booleano o el mismo comportamiento ante errores, interpreta lo primero (mismo resultado para la misma fecha en las dos representaciones) y deja escrita esa interpretación en tu reporte.
- Si la ejecución falla por entorno (dependencia ausente, error de arranque) y no por los tests, repórtalo con la salida completa en vez de improvisar un workaround.

Si el espacio de decisiones es claro, no preguntes: empieza.

**Entrega final:** (1) las rutas de los archivos creados bajo `backend/tests/unit/`, (2) la tabla caso → test → resultado con el motivo del fallo y el veredicto sobre la hipótesis de la Parte A.
```

**Qué salió:** (opcional, una línea) funcionó a la primera / tuve que insistir / me inventó una ruta que no existe.
```
# Tests unitarios de `isOverdueOn` (Parte B)

Los tests unitarios confirman las dos partes de la hipótesis de la Parte A. Resultado: 2 tests en rojo y 6 en verde, igual con la base de datos disponible que inalcanzable.

## 1. Archivo creado

`backend/tests/unit/tasks/is_overdue_on.spec.ts`

- **Suite:** la suite `unit` ya estaba registrada en `adonisrc.ts` y el servidor HTTP solo arranca para `functional`, así que no hubo que tocar nada fuera de `backend/tests/`.
- **Sin base de datos:** la tarea se crea en memoria con `new Task()`, sin guardarla ni consultarla, y se llama directamente a `isOverdueOn(HOY)` con `HOY = '2026-08-13'`.
- **Fechas:** los `Date` se construyen con `Date.UTC`, así que no dependen de la zona horaria del equipo.
- **«Hecha»:** es `status: 'done'`, la única forma que usa la aplicación.
- **Caso 6:** se interpreta como «el mismo booleano para el mismo día, llegue la fecha como texto o como `Date`».

## Cómo se ejecutó

Con `node ace test unit` y no con `make test-unit`, porque ese target depende de `migrate` y necesita la base de datos. Primero con la base disponible y después con `DB_PORT=1`, un puerto cerrado. Eso equivale a tenerla apagada sin parar los contenedores. Las dos ejecuciones dan lo mismo: `Tests 6 passed, 2 failed (8)`. La salida completa de ambas se entregó en la sesión.

## 2. Caso → test → resultado

| Caso | Test | Resultado | Motivo |
|---|---|---|---|
| 1 | «Fecha del día anterior» (texto) | 🟢 | la regla lo cumple: devuelve `true` |
| 2 | «Vencer hoy todavía no es estar vencida» (texto) | 🟢 | la regla lo cumple: el `<` es estricto |
| 3 | «Fecha futura» (texto) | 🟢 | la regla lo cumple |
| 4 | «Sin fecha no se vence nunca» | 🟢 | la regla lo cumple: `dueDate === null` devuelve `false` |
| 5 | «Una tarea hecha con la fecha pasada» | 🔴 | se esperaba `false` y llega `true` (`:54`) |
| 6 · borde 1 | fecha anterior, texto y `Date` | 🔴 | se esperaba `{texto: true, objeto: true}` y llega `{texto: true, objeto: false}` (`:73`) |
| 6 · borde 2 | fecha igual, texto y `Date` | 🟢 | coincide por casualidad (ver abajo) |
| 6 · borde 3 | fecha posterior, texto y `Date` | 🟢 | coincide por casualidad |

## Veredicto sobre la hipótesis de la Parte A

- **Falta la comprobación de `done`: confirmada.** El caso 5 devuelve `true` para una tarea hecha. El método solo mira la fecha.
- **Se compara un `Date` con un texto: confirmada.** Con un `Date`, la regla devuelve `false` incluso con una fecha anterior al día de referencia. JavaScript convierte el `Date` en número y `'2026-08-13'` en `NaN`, y cualquier comparación con `NaN` es `false`. Se comprobó aparte con Node: `Date < "2026-08-13"` y `Date < "2099-01-01"` dan los dos `false`. Con texto, la regla funciona bien.
- **Juntando las dos partes:** con texto, la regla falla solo en el caso 5; con un `Date`, devuelve siempre `false`. Eso explica el resultado de la Parte A. Por HTTP, «Fecha del día anterior» llega `false`. Y los tests de `done` salen verdes por HTTP aunque aquí el caso 5 esté en rojo, porque el `false` del `Date` tapa la falta de esa comprobación.

## Por qué los verdes comprueban algo

- **Casos 1 a 4:** el mismo método devuelve `true` en el caso 1 y `false` en los casos 2 a 4. La aserción con `strictEqual` fallaría con el valor contrario, así que distingue de verdad.
- **Caso 6, bordes 2 y 3:** el `deepEqual` sí fallaría si `objeto` saliera `true`. Pero el borde 1 demuestra que con un `Date` sale `false` siempre. Esos dos verdes no prueban que la regla funcione con un `Date`: coinciden porque lo esperado ya era `false`.

## `git status`

Lo único nuevo es `backend/tests/unit/` y el `overdue.spec.ts` de la Parte A. Los `backend/.adonisjs/*` y `prompts.md` ya estaban modificados al empezar la sesión y no se tocaron. No se cambió la implementación ni se hizo commit.
```