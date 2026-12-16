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
**Herramienta:** Claude Code

```
Vamos a realizar el módulo 14 del máster AI4Devs sobre FlowSync: observabilidad, OpenTelemetry y objetivos de nivel de servicio.

Datos del proyecto:
- Fork: dsebastianlopezotero-cmd/flowsync-ai4devs.
- Upstream: LIDR-academy-temp/flowsync-ai4devs-202609-seniors-1.
- Rama de partida: upstream/s14/start.
- Rama de trabajo y entrega: slo-dslo.

Antes de implementar nada:

1. Lee las instrucciones del repositorio, incluyendo CLAUDE.md y las reglas aplicables.
2. Comprueba los remotos, la rama actual y el estado de Git.
3. Verifica que slo-dslo parte de upstream/s14/start y no contiene cambios de módulos anteriores.
4. Comprueba Docker, Node.js 24 o superior, npm, make y autenticación con GitHub.
5. Comprueba si están ocupados los puertos 3000, 3333, 5173, 4317, 4318, 54410 y 54411. No termines procesos ajenos sin autorización.
6. Descarga la imagen grafana/otel-lgtm.
7. Ejecuta make setup y make db-up.
8. Ejecuta make test para establecer una referencia de funcionamiento anterior a la instrumentación. Registra el número real de pruebas superadas y fallidas.
9. Analiza backend/bin/server.ts, backend/start/env.ts, compose.yaml, package.json, los archivos de entorno y las rutas del backend.
10. Registra este prompt literalmente en prompts.md siguiendo la plantilla existente, indicando el modelo real y Claude Code como herramienta.

Restricciones:
- No modifiques todavía la instrumentación.
- No modifiques archivos versionados del frontend.
- No modifiques la integración continua.
- No borres datos ni volúmenes existentes.
- No muestres secretos de los archivos de entorno.
- No hagas push ni abras el pull request todavía.
- No corrijas fallos preexistentes ajenos al módulo.

Devuélveme un informe breve con las comprobaciones realizadas, los resultados reales de las pruebas, el estado del entorno y cualquier impedimento.

Ejecuta las comprobaciones, no te limites a recomendar comandos.
```

**Qué salió:** comprobaciones hechas; hubo que arrancar Colima y usar Node 24 de Homebrew (el `node` del PATH, v22, estaba roto). `make test`: 70 superadas, 0 fallidas.

## Prompt 2

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code

```
Continúa con la parte A del módulo 14. Instrumenta el backend de FlowSync mediante OpenTelemetry utilizando el paquete oficial de AdonisJS.

Requisitos obligatorios:

1. Instala el paquete ejecutando desde backend/:

   node ace add @adonisjs/otel

   No sustituyas este procedimiento por npm install ni por una instalación manual equivalente.

2. Revisa los archivos generados por el instalador y asegúrate de que la primera línea de backend/bin/server.ts sea exactamente:

   import '../otel.js'

   No debe existir ninguna otra importación anterior.

3. Configura correctamente APP_NAME, APP_VERSION y APP_ENV en:
   - backend/.env
   - backend/.env.example
   - backend/.env.test

   El nombre del servicio debe ser flowsync-api. Utiliza valores coherentes con cada entorno y con la configuración del proyecto.

4. Configura la exportación OTLP mediante HTTP al destino:

   OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318

   Comprueba que el protocolo configurado sea compatible con este puerto.

5. Añade a compose.yaml un servicio llamado observability con la imagen grafana/otel-lgtm y publica los puertos 3000, 4317 y 4318. Al tratarse de un entorno local, limita la exposición a loopback.

6. Conserva los servicios PostgreSQL, sus configuraciones y sus volúmenes.

7. Comprueba que backend/.env permanece ignorado por Git.

8. Valida la configuración con docker compose config y levanta únicamente el nuevo servicio mediante:

   docker compose up -d observability

9. Comprueba el estado del contenedor, sus registros y la disponibilidad de Grafana.

10. Ejecuta nuevamente make test y compara los resultados con la referencia anterior a la instrumentación.

11. Comprueba que no existen cambios versionados en el frontend ni en la integración continua.

Registra literalmente este prompt en prompts.md, incluyendo modelo y herramienta reales.

No conectes ningún MCP a Grafana, no crees subagentes auditores, no añadas herramientas de seguridad y no amplíes el alcance del ejercicio.

No inventes resultados ni afirmes que llegan trazas sin haberlo comprobado.

Cuando termines, explícame qué archivos has modificado, qué pruebas has ejecutado y cómo debo arrancar la aplicación desde una terminal interactiva. Todavía no hagas push.
```

**Qué salió:** el instalador puso un comentario antes de `import '../otel.js'` y dejó `APP_NAME=adonisjs_app`; corregidos. Su enum de `APP_ENV` no admitía `test` y se amplió. `observability` levantado y sano, Grafana responde. `make test` sigue en 70/70. Trazas aún sin comprobar.

## Prompt 3

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code

```
Realiza exclusivamente la parte B del módulo 14: redacta el objetivo de nivel de servicio de la API de FlowSync en docs/slo/api.md.

Inspecciona previamente las rutas reales del backend y los atributos HTTP disponibles mediante la instrumentación instalada.

El documento debe estar redactado en español, ser conciso, técnicamente riguroso y contener:

1. Alcance:
   Las rutas de /api/v1/tasks y sus operaciones asociadas.

2. Indicador de nivel de servicio (SLI):
   Exprésalo como una fracción matemática con numerador y denominador explícitos.

   Numerador: peticiones dentro del alcance cuyo código de respuesta HTTP sea estrictamente menor de 500 y cuya duración sea estrictamente inferior a 500 milisegundos.

   Denominador: todas las peticiones dentro del alcance durante la ventana de observación.

   Explica cómo identificar ruta, código HTTP y duración mediante los atributos disponibles en la instrumentación. No inventes atributos que no hayas verificado.

   Cada petición debe contabilizarse una sola vez, no una vez por cada span.

3. Objetivo de nivel de servicio (SLO):
   El SLI debe alcanzar al menos el 99 % durante una ventana móvil de 28 días.

4. Presupuesto de error:
   Utiliza un volumen supuesto de 20.000 peticiones durante la ventana.
   Calcula el presupuesto tanto en porcentaje como en número de peticiones.
   Diferencia explícitamente el volumen supuesto del volumen real, que deberá sustituirlo cuando exista información de uso.

5. Una única alerta:
   Redacta una alerta basada en el síntoma experimentado por los usuarios cuando el ritmo de consumo del presupuesto de error indique que se agotará antes de finalizar la ventana.

   No redactes alertas por CPU, memoria, errores internos de PostgreSQL, contenedores caídos ni otras causas técnicas.

6. Exclusiones:
   Excluye explícitamente la búsqueda de tareas por parecido, puesto que depende de un proveedor externo y requiere un objetivo independiente con su propio presupuesto de error.

   Si esa operación no existe todavía como ruta independiente en la rama actual, documenta igualmente la exclusión conceptual sin inventar endpoints.

No implementes alertas ejecutables, dashboards, integraciones MCP, subagentes ni cambios de infraestructura adicionales.

No modifiques la lógica de negocio.

Registra literalmente este prompt en prompts.md indicando el modelo y la herramienta reales.

Comprueba finalmente que el documento contiene todas las piezas exigidas y explica brevemente el cálculo del presupuesto de error.
```

**Qué salió:** `docs/slo/api.md` escrito con los atributos verificados en el código de `@adonisjs/otel` 2.0.0 e `instrumentation-http` 0.301.2 (no en trazas reales). Presupuesto: 1 % = 200 peticiones sobre 20.000. La búsqueda por parecido no existe en la rama: exclusión conceptual.

## Prompt 4

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code

```
Finaliza la entrega del módulo 14 de FlowSync sobre la rama slo-dslo.

Estos son los resultados observados personalmente durante la comprobación en Grafana:

- Número de trazas: 10
- Intervalo consultado: Últimos 15 minutos
- Duración de la traza más lenta: 14
- Tramo que concentra el tiempo: api/v1/task
- Problemas encontrados y correcciones: llegó a la primera
- Valoración personal del presupuesto: ninguna 

Crea HALLAZGOS.md en la raíz con exactamente tres puntos: resultados reales de las trazas, dificultades y correcciones, y presupuesto de 200 peticiones con mi valoración. No inventes datos que no he aportado.

Registra este prompt literalmente en prompts.md, con el modelo y la herramienta utilizados. Comprueba que todos los prompts realmente ejecutados están registrados individualmente, incluyendo los fallidos.

Ejecuta make test y las comprobaciones de calidad del backend que correspondan. Compara los resultados con las pruebas iniciales.

Verifica:
- Rama slo-dslo basada en upstream/s14/start.
- Importación de otel.js en la primera línea de backend/bin/server.ts.
- Variables APP_NAME, APP_VERSION y APP_ENV en los tres archivos de entorno.
- Exportación OTLP HTTP al puerto 4318.
- Servicio observability y sus tres puertos.
- SLO correcto en docs/slo/api.md.
- HALLAZGOS.md y prompts.md completos.
- Frontend e integración continua sin cambios.
- backend/.env y secretos fuera de Git.

Inspecciona git diff upstream/s14/start...HEAD y los cambios pendientes. Si el agente trabajó en otra rama, integra únicamente sus commits correspondientes al módulo 14.

Crea los commits necesarios, ejecuta git push -u origin slo-dslo y abre un pull request no borrador hacia LIDR-academy-temp/flowsync-ai4devs-202609-seniors-1, rama s14/start, verificando previamente que sigue siendo el padre del fork.

No utilices force push, no desactives hooks y no hagas merge del pull request.

Devuélveme la URL y número del PR, origen y destino, commit final, archivos modificados, resultados reales de las pruebas y cualquier punto pendiente. Si hay un impedimento para abrir el PR, informa de él sin afirmar que está entregado.
```

**Qué salió:** PR #156 abierto. `make test` falló en `db-up` por disco de Docker lleno; la suite, lanzada directamente contra `db-test`, dio 70/70. El hook bloqueó un correo real en `package-lock.json` y se sustituyó.

## Prompt 5

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code

```
Vamos a cerrar definitivamente el módulo 14 y resolver el problema de almacenamiento de Docker.

La entrega ya está realizada mediante el PR #156.

Autorizaciones y restricciones:

- No modifiques la integración continua. El enunciado lo prohíbe expresamente.
- No añadas subagentes auditores, conectores MCP ni nuevas instrumentaciones.
- Conserva documentadas las limitaciones de PostgreSQL y el tratamiento de datos personales en las trazas.

Respecto al almacenamiento:

1. Analiza el espacio disponible en macOS, Colima y Docker.
2. Ejecuta docker system df -v y determina qué recursos ocupan más espacio.
3. Identifica los recursos pertenecientes a otros proyectos.
4. Puedes liberar caché de compilación prescindible e imágenes dangling, siempre que no estén siendo utilizadas.
5. No elimines volúmenes, bases de datos, contenedores de otros proyectos ni imágenes necesarias para ellos.
6. No ejecutes docker system prune -a --volumes.
7. Si la limpieza resulta insuficiente, estudia la ampliación del almacenamiento de Colima sin destruir la máquina virtual.
8. Una vez recuperado el espacio, comprueba que la base de desarrollo arranca y ejecuta make test.
9. Comprueba nuevamente que las 70 pruebas funcionan.

Respecto a HALLAZGOS.md:

- Conserva las 10 trazas realmente observadas.
- Comprueba la unidad de duración de la traza original si todavía existe evidencia suficiente. Si no puedes verificarla, mantén la incertidumbre.
- No inventes una valoración personal del presupuesto de error. Déjala pendiente de mi confirmación.

Registra literalmente este prompt en prompts.md, incluyendo modelo y herramienta.

Si existen modificaciones documentales, crea un nuevo commit y realiza push normal sobre slo-dslo, actualizando el PR existente.

No abras otro PR ni hagas merge.

Devuélveme el espacio recuperado, los recursos eliminados, el resultado de make test y el estado final del proyecto.
```

**Qué salió:** liberados unos 9 GB (imágenes dangling sin uso y caché de build), la base de desarrollo se recuperó sola y `make test` dio 70/70. Tempo confirmó que el 14 eran milisegundos, pero de la traza más rápida, no de la más lenta.

## Prompt 6

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code

```
Vamos a cerrar definitivamente el módulo 14.

Corrige HALLAZGOS.md con los siguientes datos:

1. En la observación inicial aparecieron 10 trazas. En la revisión posterior aparecen 11. La traza más lenta identificada en esta segunda observación corresponde a POST /api/v1/auth/login, con 254 ms. La petición GET /api/v1/tasks de 14 ms era la más rápida, no la más lenta.

Inspecciona la distribución temporal de los spans de la traza de 254 ms para identificar dónde se concentra el tiempo. No atribuyas la latencia a PostgreSQL si no existe instrumentación que permita demostrarlo.

2. Las trazas llegaron al primer intento, sin necesidad de correcciones posteriores para conseguir su exportación.

3. El presupuesto de error es de 200 peticiones sobre 20.000 durante 28 días. Considero que es razonable para la madurez actual de FlowSync: suficientemente exigente sin imponer requisitos de infraestructura desproporcionados. El presupuesto deberá reevaluarse conforme aumenten el uso y la criticidad del servicio.

Mantén el formato de tres hallazgos concisos y diferencia las dos observaciones temporales.

Registra este prompt literalmente en prompts.md como Prompt 6, indicando modelo y herramienta reales.

No modifiques la implementación, la integración continua ni el frontend. No realices nuevas limpiezas de Docker.

Crea el commit documental correspondiente y haz push sobre slo-dslo, actualizando el PR #156.

Comprueba que el árbol de trabajo queda limpio. No hagas merge.

Devuélveme el resultado final.
```

**Qué salió:** la traza de 254 ms tiene tres spans y dos son consultas registradas por `instrumentation-knex`, lo que desmiente que no hubiera tramos de base de datos; se corrigió la sección 7 del SLO.
