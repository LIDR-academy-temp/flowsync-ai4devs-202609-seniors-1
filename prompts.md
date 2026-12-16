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

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Instrumenta el backend de FlowSync con el paquete oficial @adonisjs/otel,
instalándolo con `node ace add @adonisjs/otel` desde backend/ (no con npm install).
Añade a compose.yaml un servicio llamado `observability` con la imagen
grafana/otel-lgtm, publicando los puertos 3000, 4317 y 4318.
Configura APP_NAME=flowsync-api y OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318.
No toques el frontend.
```

**Qué salió:** funcionó (trazas de flowsync-api visibles en Tempo, 70/70 tests); tuvo que dejar opcionales las variables que el instalador puso obligatorias para no romper la CI, el puerto 3000 local estaba ocupado y se verificó con Grafana en el 3300, y el hook datos-que-no-salen bloqueó el commit por el correo del autor de glob en package-lock.json (sustituido por uno de example.com).

## Prompt 2

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Las trazas ya llegan a Tempo con service.name=flowsync-api, así que la Parte A funciona. Pero backend/.env.test no tiene APP_NAME, APP_VERSION ni APP_ENV, y el ejercicio pide que las tres variables estén en backend/.env, backend/.env.example y backend/.env.test. Añádelas a .env.test con los mismos valores que en .env.example. APP_ENV solo admite development, staging o production en start/env.ts: dime qué valor has puesto y por qué. Después comprueba que make test sigue en verde y que con NODE_ENV=test el SDK de OpenTelemetry sigue sin arrancar. No toques el frontend ni commitees todavía.
```

**Qué salió:** funcionó a la primera: APP_ENV=development (test no está en el enum y en test no hay trazas que etiquetar), 70/70 en verde; detectó que la suite ni carga otel.ts y lo verificó arrancando el servidor con NODE_ENV=test (sin log del SDK) frente a development (log "starting otel sdk").

## Prompt 3

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Escribe el objetivo de nivel de servicio (SLO) de la API en docs/slo/api.md, para las rutas de /api/v1/tasks, con estos números y no otros:

- Indicador (SLI): la fracción de peticiones a esas rutas contestadas con un código menor de 500 y en menos de 500 ms. Escríbelo como fracción, con numerador y denominador, a partir de lo que la instrumentación ya guarda de cada petición: su ruta, su código de respuesta y su duración. Comprueba en Tempo o en la configuración de @adonisjs/otel cómo se llaman realmente esos atributos y úsalos.
- Objetivo: 99 % de esa fracción, sobre una ventana móvil de 28 días.
- Presupuesto de error en peticiones, no solo en porcentaje, calculado para un volumen supuesto de 20.000 peticiones en la ventana. Escribe ese volumen como supuesto que se sustituye por el real.
- Una única alerta, escrita como síntoma que nota quien usa el producto y no como causa interna: se avisa cuando el ritmo al que se gasta el presupuesto lo agotaría antes de cerrar la ventana.

Deja fuera, diciéndolo explícitamente, la búsqueda de tareas por parecido, que llama a un proveedor externo y merece un objetivo aparte con su propio presupuesto.

No conectes el agente al destino, no escribas ningún subagente auditor y no toques la integración continua. No toques el frontend ni commitees todavía.
```

**Qué salió:** funcionó: leyó los atributos reales en Tempo y Prometheus generando tráfico contra la base de pruebas (http.route, http.response.status_code, http_server_request_duration_seconds con cubo en 0.5 s), presupuesto de 200 peticiones, alerta de burn rate > 1 sobre 24 h (ventana elegida por él y declarada), consultas probadas; avisó de que la búsqueda por parecido no existe aún en el código y de que una caída total no dispara la alerta.

## Prompt 4

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Rellena HALLAZGOS.md con mis tres líneas, respetando la plantilla que ya tiene. Estos son mis datos, no inventes otros:

1. Trazas: aparecieron 12 trazas con service.name=flowsync-api (7 GET /api/v1/tasks, 2 POST /api/v1/tasks, 1 POST /api/v1/auth/signup, 1 PATCH /api/v1/tasks/:id/status y 1 GET /). La más lenta fue POST /api/v1/auth/signup con 335 ms: las consultas a la base de datos suman unos 75 ms (select users 36, insert users 29, insert auth_access_tokens 10), así que el tiempo se fue en la petición y no en la base. Dos GET /api/v1/tasks rondaron los 290 ms, casi todo en un solo tramo de 218 ms. Di claramente que la causa del tramo lento del signup es una inferencia (probablemente el hash de la contraseña), porque la traza no tiene un tramo propio para eso.

2. Qué cambié para que llegaran: llegaron a la primera, no hubo que arreglar nada para que la traza apareciera. Lo que sí chocó fue otra cosa: el puerto 3000 estaba ocupado por otro proyecto mío, la instalación hizo obligatorias las tres variables y habría roto la CI y la imagen de producción (las dejamos opcionales en start/env.ts), backend/.env.test no las tenía y la suite seguía en verde sin ellas, APP_ENV=development en .env.test porque el enum no admite test, y el hook datos-que-no-salen bloqueó un commit por un correo real en un aviso deprecated de package-lock.json.

3. Presupuesto: 200 peticiones malas en 28 días sobre 20.000 supuestas, unas 7 al día. Dame tu opinión razonada de si es mucho o poco para este proyecto, apoyándote en que el tráfico que generé yo era de unas 30 peticiones por hora, pero marca que es un volumen supuesto, no medido.

Escríbelo sin maquillar. No commitees todavía y no toques el frontend.
```

**Qué salió:** funcionó a la primera: una línea por punto con los datos dados; añadió por su cuenta que el recuento se hizo en Tempo (no con el comando de la plantilla, por usar grafana/otel-lgtm) y opinó que el presupuesto equivale a ~6–7 h de caída total al mes (holgado en tiempo) pero frágil por latencia, con los GET /tasks a ~290 ms en local.
