# SLO de la API de tareas

Estado: **definido y con la medición probada en local; el SLO no se ha
medido.** Este documento fija qué se mide y con qué objetivo. La cadena
instrumentación → Prometheus → consulta PromQL funciona en una prueba local
de minutos. No hay detrás ninguna medición de 28 días, y nada de lo
observado permite decir si el SLO se cumple (ver
[Limitaciones](#5-limitaciones-lo-comprobado-y-lo-que-no)).

## Alcance

Todas las rutas del grupo `tasks` de `backend/start/routes.ts`, que exigen
token (`middleware.auth()`):

| Método | Patrón de ruta (`http.route`) |
|---|---|
| GET | `/api/v1/tasks` |
| POST | `/api/v1/tasks` |
| GET | `/api/v1/tasks/trash` |
| GET | `/api/v1/tasks/:id` |
| DELETE | `/api/v1/tasks/:id` |
| POST | `/api/v1/tasks/:id/restore` |
| PATCH | `/api/v1/tasks/:id/status` |
| PUT | `/api/v1/tasks/:id/due-date` |
| GET | `/api/v1/tasks/:id/comments` |
| POST | `/api/v1/tasks/:id/comments` |

Quedan fuera `/api/v1/auth/*`, `/api/v1/account/*`, `/health` y la
documentación OpenAPI (`/api`, `/api.json`, `/api.yaml`).

## 1. SLI

> **Proporción de peticiones HTTP a `/api/v1/tasks` y sus subrutas que
> responden con un código **menor que 500** y en **menos de 500 ms**.**

```
SLI = peticiones buenas / peticiones válidas
```

- **Petición válida:** cualquier petición que el servidor asocia a una de las
  rutas de la tabla. Se cuentan todos los métodos.
- **Petición buena:** una válida que cumple las dos condiciones a la vez:
  `http.response.status_code < 500` **y** duración `< 0,5 s`.
- **Petición mala:** una válida que incumple al menos una de las dos. Un 500
  rápido es mala; un 200 que tarda 800 ms también.

Los 4xx (401 sin token, 404 de una tarea inexistente, 422 de validación)
**cuentan como buenas** si llegan a tiempo: son respuestas correctas del
servicio a una petición incorrecta del cliente.

La duración es la que mide el servidor: desde que Node recibe la petición
hasta que termina de enviar la respuesta. No incluye la red hasta el cliente
ni el tiempo de renderizado del frontend.

## 2. Objetivo

| | |
|---|---|
| **SLO** | 99 % de peticiones buenas |
| **Ventana** | móvil de 28 días (se evalúa en todo momento sobre los últimos 28 días, no por mes natural) |

## 3. Presupuesto de error

El presupuesto es la fracción de peticiones que pueden ser malas sin
incumplir el SLO:

```
presupuesto = (1 − SLO) × peticiones válidas en la ventana
            = (1 − 0,99) × 20.000
            = 0,01 × 20.000
            = 200 peticiones
```

Suponiendo **20.000 peticiones** en 28 días:

- Con **200** peticiones malas (lentas, 5xx o ambas cosas) el presupuesto
  queda **consumido por completo**: 19.800 / 20.000 = 99,0 %, justo en el
  objetivo, que todavía se cumple, pero sin margen.
- La petición mala **201** **supera** el presupuesto y el SLO **se
  incumple**: 19.799 / 20.000 = 98,995 %, por debajo del 99 %.
- Repartido de forma uniforme, son unas **7 peticiones malas al día**
  (200 / 28 ≈ 7,1). Es una referencia, no un límite diario: un incidente
  de una hora puede gastar el presupuesto de varias semanas.

El presupuesto escala con el tráfico: siempre es el 1 % de las peticiones
válidas de la ventana. Con 10.000 peticiones serían 100; con 40.000, 400.
Las 20.000 son una suposición para el cálculo, no un dato medido.

## 4. Cómo medirlo con OpenTelemetry

### Lo que ya emite el backend

La instrumentación (`backend/otel.ts`, `backend/config/otel.ts`,
`@adonisjs/otel` 2.0 sobre el SDK de OpenTelemetry 0.301) exporta por OTLP
al destino de `OTEL_EXPORTER_OTLP_ENDPOINT`. Lo que importa para este SLI:

- **Métrica** `http.server.request.duration`, de
  `@opentelemetry/instrumentation-http`. Es un histograma en **segundos**
  con estos límites de cubeta: `0.005, 0.01, 0.025, 0.05, 0.075, 0.1, 0.25,
  0.5, 0.75, 1, 2.5, 5, 7.5, 10`. El 0.5 es un límite de cubeta, así que
  el umbral se lee sin interpolar. Pero la cubeta es **`≤ 0,5 s`**, no
  `< 0,5 s`: es una aproximación, explicada en
  [Matices](#matices-de-la-medición). La duración se registra en
  milisegundos con decimales (`hrTimeToMilliseconds`, sin redondeo) y se
  divide entre 1000. Agregación por cubetas explícitas y temporalidad
  acumulativa: son los valores por defecto del exportador OTLP, porque ni
  `OTEL_EXPORTER_OTLP_METRICS_TEMPORALITY_PREFERENCE` ni la agregación por
  defecto del histograma están cambiadas en el proyecto.
- **Atributos de la métrica:**
  - `http.route`: el patrón de la ruta, no la URL (`/api/v1/tasks/:id`, no
    `/api/v1/tasks/42`). Lo pone el middleware de `@adonisjs/otel` en el
    contexto RPC y la instrumentación HTTP lo copia a la métrica.
  - `http.response.status_code`
  - `http.request.method`
  - `error.type`: el código como texto cuando es un 5xx.
- **Recurso:** `service.name = flowsync-api` (de `APP_NAME`),
  `service.version` y `deployment.environment.name` (de `APP_VERSION` y `APP_ENV`).
- **Trazas:** el span HTTP de cada petición lleva los mismos atributos, con
  los spans de `knex` y `pg` anidados. Sirven para investigar *por qué* una
  petición fue mala. Para *contar* son peores que la métrica, porque dependen
  del muestreo y de la retención del backend de trazas.

### Filtros

| Qué | Filtro |
|---|---|
| Servicio | `service.name = "flowsync-api"` y el entorno que toque (`deployment.environment.name = "production"`) |
| Rutas de tareas | `http.route` es `/api/v1/tasks` o empieza por `/api/v1/tasks/` |
| Buenas | `http.response.status_code < 500` **y** cubeta `le = 0.5` |
| Válidas | todas las que pasan los dos primeros filtros (el `_count` del histograma) |

Las dos condiciones se pueden combinar sin trazas porque el histograma
está **partido por código de estado**: cada combinación de
ruta + método + código tiene su propia serie. Las peticiones buenas son la
cubeta `≤ 0,5 s` de las series con código menor que 500.

### Consulta PromQL (probada en local)

> **Se ha ejecutado contra el Prometheus local de `grafana/otel-lgtm`
> (Prometheus 3.16.0, receptor OTLP)**, con una ventana de 30 minutos en
> lugar de 28 días. Funciona cuando hay incrementos observables en las
> series; ver [Verificación local](#verificación-local-de-la-medición). En
> otro backend (otra versión de Prometheus, Mimir, un colector con otra
> configuración) hay que volver a confirmar los nombres.

Correspondencia observada en ese Prometheus:

| En OpenTelemetry | En Prometheus (observado) |
|---|---|
| histograma `http.server.request.duration`, unidad `s` | `http_server_request_duration_seconds_bucket` y `_count` |
| `http.route` | etiqueta `http_route` |
| `http.response.status_code` (entero) | etiqueta `http_response_status_code` (texto: `"200"`, `"201"`) |
| `service.name` del recurso | etiquetas `job` y `service_name` (las dos con `flowsync-api`) |
| `service.instance.id` del recurso | etiquetas `instance` y `service_instance_id` |
| `deployment.environment.name` del recurso | etiqueta `deployment_environment_name` |
| límite de cubeta 0.5 | `le="0.5"`, confirmado de forma indirecta: el numerador de la consulta devolvió datos |

```promql
# SLI: peticiones buenas / peticiones válidas en los últimos 28 días
  sum(increase(http_server_request_duration_seconds_bucket{
        job="flowsync-api",
        http_route=~"/api/v1/tasks(/.*)?",
        http_response_status_code!~"5..",
        le="0.5"
  }[28d]))
/
  sum(increase(http_server_request_duration_seconds_count{
        job="flowsync-api",
        http_route=~"/api/v1/tasks(/.*)?"
  }[28d]))
```

Por qué es coherente con la instrumentación:

- Es un **histograma clásico** de cubetas explícitas y **acumulativo**, así
  que `_bucket{le="0.5"}` es un contador de peticiones con duración ≤ 0,5 s
  y `_count` el total. `increase()` es la función correcta para contadores.
  No es inmune a los reinicios del backend: ver
  [primer intervalo y reinicios](#matices-de-la-medición).
- Numerador y denominador filtran las mismas rutas. Las series sin
  `http_route` (peticiones que no llegaron al router) quedan fuera de los
  dos.
- `http_route=~"/api/v1/tasks(/.*)?"` cubre `/api/v1/tasks` y sus
  subrutas, sin dejar entrar una ruta hipotética como `/api/v1/tasksfoo`.
  PromQL ancla las expresiones regulares de etiqueta por los dos extremos.
- `!~"5.."` deja fuera los 5xx comparando el código como texto, que es como
  llega la etiqueta.

Lo que hay que tener en cuenta al usarla:

- `[28d]` exige que Prometheus **guarde al menos 28 días** y es una
  consulta cara. En un entorno real lo normal es precalcular con *recording
  rules* (por ejemplo, ratios por hora) y agregarlas.
- **Si la retención es menor que la ventana, la consulta no da error:**
  calcula en silencio sobre los datos que haya. El Prometheus local guarda
  15 días (`storage.tsdb.retention.time = 15d`), así que allí `[28d]`
  devolvería como mucho 15 días presentados como si fueran 28.
- Sin incrementos en la ventana, el denominador es 0 y el resultado `NaN`,
  no un 100 %.
- El entorno se filtra con `deployment_environment_name="production"`. El
  Prometheus local promociona ese atributo del recurso a etiqueta; en otro
  backend hay que comprobarlo.
- `increase()` **extrapola** a los bordes de la ventana: da una estimación,
  no un recuento exacto, y puede salir con decimales. En el cociente del
  SLI la extrapolación se compensa en gran parte entre numerador y
  denominador, pero no del todo si las series cubren tramos distintos de la
  ventana.

El presupuesto que queda sale de la misma consulta:
`1 − (1 − SLI) / (1 − 0.99)`.

### Matices de la medición

- **`≤` frente a `<`: la métrica no calcula el SLI de forma exacta.** El
  requisito es estricto y no cambia: una petición es buena si dura **menos
  de** 500 ms. La cubeta `le="0.5"` cuenta las de **hasta** 500 ms
  inclusive. Por eso la consulta puede contar como buena una petición que
  dure exactamente 0,5 s (con la resolución de reloj del SDK), que según el
  SLI es mala.
  - **Dirección del error:** **sobre las peticiones que la métrica
    observa**, este efecto solo puede sobreestimar el SLI, nunca
    infravalorarlo: cuenta como buenas las que duran exactamente 0,5 s. Es
    una cota superior del SLI **de esas peticiones**, no del SLI real de
    todas, porque hay peticiones que la métrica no observa (ver el punto
    siguiente) y pueden empujar el resultado en cualquier dirección.
  - **Tamaño:** como la duración se registra con decimales y sin redondear
    a milisegundos enteros, el número de peticiones afectadas debería ser
    despreciable. No se ha medido.
  - **Qué haría falta para el cálculo exacto:** la duración de cada
    petición, no su cubeta. Se podría sacar de las trazas: el span de
    servidor guarda la duración y el código de cada petición. Para eso hace
    falta muestrear el 100 % de las trazas de `/api/v1/tasks` y retenerlas
    28 días. Añadir otro límite de cubeta justo por debajo de 0,5 s (con
    una *View* del SDK) solo acotaría el error por los dos lados, sin
    eliminarlo.
  - **Decisión:** se acepta la cubeta `le="0.5"` como aproximación del
    SLI, y se informa como tal.
- **Primer intervalo de exportación y reinicios del backend: peticiones que
  la consulta no ve.** Observado en la prueba local:
  - El SDK exporta las métricas cada 60 s (valor por defecto de
    `OTEL_METRIC_EXPORT_INTERVAL`), en temporalidad acumulativa. Una serie
    (ruta + método + código + instancia) no existe hasta su primera
    petición, y Prometheus la recibe por primera vez **ya con todo lo
    acumulado** en ese intervalo. `increase()` no tiene una muestra
    anterior con la que comparar, así que **las peticiones anteriores al
    primer punto de cada serie no cuentan**.
  - `@adonisjs/otel` asigna `service.instance.id = HOSTNAME` o, si esa
    variable no está exportada (lo normal en macOS), un UUID aleatorio
    **en cada arranque**. Cada reinicio crea series nuevas, con otra
    `instance`, y vuelve a perder su primer intervalo.
  - En local se vio el caso extremo: ráfagas de tráfico que cabían en un
    solo intervalo y procesos reiniciados. Cada serie nacía con su valor
    final y no volvía a cambiar; `increase()` y `changes()` daban 0 y el
    SLI, `NaN`, aunque había habido peticiones y sus trazas estaban en
    Tempo.
  - **Efecto en el SLI: sesgo en cualquier dirección.** Las peticiones
    perdidas no entran ni en el numerador ni en el denominador, así que el
    SLI se calcula sobre una muestra incompleta, y no aleatoria. El sesgo
    depende de cómo fueran las omitidas:
    - si entre ellas había más malas que en el resto, el SLI medido
      **sobreestima** el real;
    - si había más buenas, lo **infravalora**.

    Sin las peticiones omitidas no se puede saber cuál de los dos casos se
    da. Hay motivos para sospechar que el sesgo va hacia arriba: la
    muestra pierde justo el primer minuto tras cada despliegue o reinicio
    (arranque en frío, conexiones nuevas a la base), cuando más probable
    es que haya lentitud o errores. Es una sospecha; no se ha medido.
  - **Cómo reducirlo (sin aplicar):** un `service.instance.id` estable por
    entorno (`OTEL_RESOURCE_ATTRIBUTES`), un intervalo de exportación más
    corto, o que el backend de métricas use la hora de inicio que manda
    OTLP para fijar el 0 de cada serie. En el Prometheus local esa función
    no está activada; no se ha probado si eliminaría la pérdida.
- **Peticiones que no llegan al router.** Si una petición falla antes de
  que el router la case con una ruta (en un middleware de servidor, o con
  un 404 de una ruta que no existe), la métrica no lleva `http.route` y el
  filtro la deja fuera. Un fallo global del servidor en esa fase no restaría
  del SLI. Que el servidor no responda en absoluto (caído, sin red) tampoco
  genera ninguna métrica: este SLI mide el servidor desde dentro, no la
  disponibilidad vista desde fuera.
- **Peticiones excluidas por `@adonisjs/otel`.** No se instrumentan las
  `OPTIONS` (preflight CORS) ni `/health`. Ninguna de las dos es del grupo
  `tasks`, así que no afectan.
- **Un `5xx` provocado por la base** (PostgreSQL caído o lento) cuenta como
  malo, que es lo que queremos: el SLI es el de la API completa, base
  incluida.

## 5. Limitaciones: lo comprobado y lo que no

### Verificación local de la medición

Prueba manual en una máquina de desarrollo, con
`docker compose up -d observability` (`grafana/otel-lgtm`) y el backend en
`npm run dev`:

1. **Trazas.** Las peticiones a la API de tareas aparecen en Grafana Tempo
   como trazas del servicio `flowsync-api`: un span HTTP con spans de Knex y
   PostgreSQL anidados.
2. **Métricas.** Prometheus recibe `http_server_request_duration_seconds_count`
   y `http_server_request_duration_seconds_bucket`, con las etiquetas de
   ruta (`http_route`) y de código (`http_response_status_code`).
3. **Primer intento: `NaN`.** La consulta del SLI devolvió `NaN`
   (denominador 0). Las peticiones habían llegado antes del primer punto de
   cada serie, y después los contadores no volvieron a cambiar. Además
   aparecieron varias `instance`, una por cada reinicio del backend. La
   explicación está en
   [primer intervalo y reinicios](#matices-de-la-medición).
4. **Segundo intento, con incrementos observables.** Con el backend estable
   y tráfico enviado **después** de su primera exportación:
   - `sum(changes(http_server_request_duration_seconds_count{http_route="/api/v1/tasks"}[10m]))`
     devolvió **1**: un cambio del contador dentro de la ventana.
   - `sum(increase(http_server_request_duration_seconds_count{http_route="/api/v1/tasks"}[10m]))`
     devolvió **≈ 13,33**. No es un número entero porque `increase()`
     extrapola; es una estimación, no el número exacto de peticiones.
   - La consulta completa del SLI, con `[30m]` en lugar de `[28d]`,
     devolvió **1** (100 % de peticiones buenas según la aproximación de la
     cubeta `le="0.5"`).

**Conclusión de la prueba:** la consulta PromQL es correcta para las
métricas que exporta el backend, y calcula el SLI cuando las series tienen
incrementos observables dentro de la ventana.

### Lo que la prueba NO demuestra

- **El 100 % no dice nada del cumplimiento del SLO.** Sale de unos minutos
  de tráfico generado a mano, en local, contra datos de desarrollo, en una
  ventana de 30 minutos. El SLO se evalúa sobre 28 días de tráfico real.
  Por volumen, origen y duración, esta prueba no es una muestra de eso.
  **No se puede afirmar que el SLO se cumpla ni que se incumpla.**
- **Ese 100 % no es una cota del SLI real, ni siquiera de esa media
  hora.** Mezcla dos efectos distintos:
  - **Sobre las peticiones observadas**, la cubeta inclusiva (`≤ 0,5 s`
    frente al `< 500 ms` del SLI) solo puede sobreestimar. Para ellas, el
    100 % es una cota superior.
  - **Las peticiones anteriores al primer punto de cada serie no están
    observadas.** Pueden ser buenas o malas. En general, el SLI de *todas*
    puede quedar por encima o por debajo del SLI de la muestra observada, y
    no hay forma de acotarlo sin ellas. En este caso concreto el SLI real no
    puede superar el 100 %, pero esa cota es trivial (vale para cualquier
    SLI) y no informa de nada: no permite decir cuántas peticiones fueron
    malas.

  Lo correcto es decir: **el 100 % es el SLI aproximado de las peticiones
  que la métrica vio en esa ventana**, nada más.
- **El entorno local no puede medir 28 días.** El Prometheus de
  `grafana/otel-lgtm` retiene **15 días**. El servicio `observability` no
  tiene volumen, así que se pierde todo al recrear el contenedor. Corre en
  una máquina de desarrollo y recibe tráfico de una sola persona, sobre los
  datos de `make seed`.
- **No hay telemetría de producción.** En el repositorio no hay ningún
  destino OTLP de producción configurado, así que no existe una ventana de
  28 días con datos reales de la que sacar el SLI.
- **Las 20.000 peticiones son una suposición.** El tráfico real de la API de
  tareas no se ha medido.
- **El objetivo del 99 % y el umbral de 500 ms no salen de datos.** Son una
  propuesta inicial. Habrá que revisarlos cuando haya al menos una ventana
  completa medida, para ver si son alcanzables y si reflejan lo que nota
  quien usa la aplicación.
- **No se ha medido cuántas peticiones se pierden** por el primer intervalo
  de exportación y por los reinicios en un despliegue real, ni cuántas
  caen justo en 0,5 s.

### Qué falta para medirlo de verdad

1. Un destino OTLP persistente para el entorno que se quiera medir
   (`OTEL_EXPORTER_OTLP_ENDPOINT` en su despliegue), con una retención de
   métricas de **al menos 28 días**.
2. Volver a confirmar en ese backend los nombres de la métrica y de las
   etiquetas. En local ya están vistos; en otro backend pueden cambiar.
3. Resolver o acotar la pérdida del primer intervalo y de los reinicios:
   un `service.instance.id` estable y la hora de inicio de OTLP en el
   backend de métricas. Después, comprobar con `changes()` que las series
   de un despliegue real cambian dentro de la ventana.
4. Dejar pasar una ventana completa de 28 días con tráfico real antes de
   dar por buena la primera lectura del SLI.
5. Decidir qué se hace cuando se agota el presupuesto (política de
   presupuesto de error). Las alertas por ritmo de consumo y el panel quedan
   fuera de este documento.
