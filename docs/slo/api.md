# SLO de la API de tareas (`/api/v1/tasks`)

Objetivo de nivel de servicio de las rutas de tareas de `flowsync-api`. Lo mide la instrumentación de `@adonisjs/otel` (ver `backend/config/otel.ts`); los nombres de atributos y métricas de este documento se han leído en Tempo y en Prometheus sobre peticiones reales, no se han supuesto.

## Qué entra y qué queda fuera

**Entra:** toda petición cuya ruta resuelta (`http.route`) empieza por `/api/v1/tasks`. Hoy son estas diez, de `backend/start/routes.ts`:

| Método | `http.route` |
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

Una ruta nueva bajo `/api/v1/tasks` entra sola en el SLO, porque el filtro es por prefijo.

**Queda fuera:**

- **Todo lo que no cuelga de `/api/v1/tasks`:** registro (`/api/v1/auth/signup`), inicio de sesión (`/api/v1/auth/login`), perfil y cierre de sesión (`/api/v1/account/*`), la documentación OpenAPI y la raíz `/`. Si hay que medirlas, necesitan su propio objetivo y su propio presupuesto.
- **La búsqueda de tareas por parecido.** Llama a un proveedor externo: su latencia y su disponibilidad dependen de un tercero, y si gastara el presupuesto de estas rutas taparía los fallos de FlowSync o se los achacaría. Merece un objetivo aparte, con su propio presupuesto. **Hoy no está implementada:** no hay ruta ni controlador para ella en el código. Cuando exista, si su ruta cuelga de `/api/v1/tasks`, hay que añadirla como exclusión explícita a las dos consultas de abajo (`http_route!="<su ruta>"` en Prometheus, `span.http.route != "<su ruta>"` en Tempo). Si no se añade, entra sola por el prefijo.
- **Las peticiones que no resuelven ninguna ruta**, por ejemplo un 404 a `/api/v1/tasks/x/y`. No llevan `http.route` y el filtro no las ve.

## Indicador (SLI)

Para cada petición, la instrumentación guarda tres cosas que lo deciden todo:

| Qué | En el tramo (Tempo) | En la métrica (Prometheus) |
|---|---|---|
| Ruta | atributo `http.route` (p. ej. `/api/v1/tasks/:id`) | etiqueta `http_route` |
| Código de respuesta | atributo `http.response.status_code` | etiqueta `http_response_status_code` |
| Duración | duración del tramo `Kind: Server` (fin − inicio) | histograma `http_server_request_duration_seconds` (en segundos) |

Un servicio se identifica por `service.name = flowsync-api` en el tramo y por la etiqueta `service_name="flowsync-api"` en la métrica.

**Definición:**

```
              peticiones a /api/v1/tasks* con código < 500  Y  duración < 500 ms
SLI  =  ─────────────────────────────────────────────────────────────────────────
                         peticiones a /api/v1/tasks*
```

- **Numerador (peticiones buenas):** `http.route` empieza por `/api/v1/tasks`, `http.response.status_code < 500` y la duración es menor de 500 ms.
- **Denominador (peticiones válidas):** `http.route` empieza por `/api/v1/tasks`, con cualquier código y cualquier duración.

Una petición que contesta 500 en 20 ms es mala. Una que contesta 200 en 800 ms también. Los 4xx (401 sin sesión, 404 de una tarea que no existe, 422 de validación) cuentan como **buenos**: son respuestas correctas a una petición equivocada, y no gastan presupuesto.

**En Prometheus** (la fuente para la alerta, porque la métrica cuenta todas las peticiones y no depende del muestreo de trazas):

```promql
# numerador
sum(rate(http_server_request_duration_seconds_bucket{
  service_name="flowsync-api",
  http_route=~"/api/v1/tasks(/.*)?",
  http_response_status_code!~"5..",
  le="0.5"
}[28d]))

# denominador
sum(rate(http_server_request_duration_seconds_count{
  service_name="flowsync-api",
  http_route=~"/api/v1/tasks(/.*)?"
}[28d]))
```

El histograma tiene una frontera exactamente en `0.5` s (sus cubos son 0.005 … 0.25, 0.5, 0.75 … 10), así que el umbral se mide sin interpolar. El cubo `le="0.5"` cuenta las peticiones de **hasta** 500 ms, incluida la que dure exactamente 500,0 ms. Esa diferencia con el «menos de 500 ms» del SLI se da por despreciable.

**En Tempo** (para investigar qué peticiones concretas fueron malas):

```
{ resource.service.name = "flowsync-api" && span.http.route =~ "/api/v1/tasks.*"
  && (span.http.response.status_code >= 500 || duration >= 500ms) }
```

## Objetivo (SLO)

**El 99 % de las peticiones válidas son buenas, sobre una ventana móvil de 28 días.**

`SLI ≥ 0,99`, calculado en cada momento sobre los 28 días inmediatamente anteriores. La ventana es móvil, no un mes natural: no hay un día 1 en que el contador vuelva a cero.

## Presupuesto de error

El presupuesto es lo que el objetivo deja fallar: `1 − 0,99 = 1 %` de las peticiones de la ventana.

> **Supuesto que hay que sustituir:** 20.000 peticiones a `/api/v1/tasks*` en 28 días. Es un volumen supuesto, no medido. En cuanto haya tráfico real se sustituye por el denominador de arriba sobre los últimos 28 días, y se recalculan las cifras de esta sección.

| | Con el supuesto de 20.000 |
|---|---|
| Presupuesto en la ventana | 20.000 × 1 % = **200 peticiones malas en 28 días** |
| Volumen medio diario | 20.000 / 28 ≈ 714 peticiones/día (≈ 30 por hora) |
| Gasto diario sostenible | ≈ 7 peticiones malas al día |

Cada petición mala, sea un 5xx o una respuesta de 500 ms o más, gasta una de esas 200.

## Alerta

Hay **una sola alerta**. Habla de lo que nota la persona que usa FlowSync, no de lo que pasa dentro.

> **«Quienes usan FlowSync están recibiendo errores o esperas largas al trabajar con sus tareas, a un ritmo que agota el presupuesto de error de 28 días antes de que acabe la ventana.»**

No se avisa por CPU, por memoria, por conexiones a la base ni por la latencia de una consulta concreta. Todo eso son causas posibles; se buscan después, desde Tempo, cuando la alerta ya ha saltado.

**Cuándo salta:** cuando el **ritmo de gasto** (*burn rate*) supera 1.

```
                 fracción de peticiones malas en las últimas 24 h
burn rate  =  ──────────────────────────────────────────────────────
                         1 − 0,99   (= 0,01)
```

Un ritmo de 1 gasta el presupuesto exactamente en 28 días. Por encima de 1, a ese paso el presupuesto se acaba antes de que cierre la ventana. Con el supuesto de 20.000 peticiones, eso equivale a más de unas 7 peticiones malas en 24 horas.

```promql
(
  1 - (
    sum(rate(http_server_request_duration_seconds_bucket{
      service_name="flowsync-api", http_route=~"/api/v1/tasks(/.*)?",
      http_response_status_code!~"5..", le="0.5"}[24h]))
  /
    sum(rate(http_server_request_duration_seconds_count{
      service_name="flowsync-api", http_route=~"/api/v1/tasks(/.*)?"}[24h]))
  )
) / 0.01 > 1
```

**Por qué 24 horas de observación.** Es una decisión de este documento, no uno de los números del SLO. Con unas 30 peticiones por hora, una ventana de una hora haría saltar la alerta con una sola petición lenta. En 24 horas hay unas 700, lo bastante para que el 1 % signifique algo. Además, la misma regla cubre los dos casos que importan:

- **Caída fuerte** (todas las peticiones fallan): el ritmo es 100, y la fracción de malas del día pasa del 1 % en cuanto falla el 1 % del tráfico diario, unos 15 minutos.
- **Degradación lenta** (por ejemplo, un 2 % de peticiones lentas sostenido): el ritmo es 2 y la alerta salta al acumular el día, antes de que el presupuesto se haya ido.

Si el volumen real resulta mucho mayor que el supuesto, se puede acortar la ventana de observación sin tocar el SLO.

## Límites conocidos

- **Si la API no contesta en absoluto** (el proceso caído, el contenedor parado), no hay peticiones que medir. El denominador cae a cero y esta alerta no salta. Es una limitación de medir desde el propio servidor. Detectarlo pide una sonda externa o una alerta de ausencia de datos, que quedan fuera de este documento.
- **El SLI se mide en el servidor:** no incluye la red ni lo que tarda el navegador. Una persona puede percibir más espera de la que se cuenta aquí.
- **La métrica se exporta por lotes periódicos**, con el intervalo por defecto del SDK, porque `config/otel.ts` no fija ninguno. En la prueba tardó en torno a un minuto en aparecer en Prometheus: la alerta va siempre algo por detrás del tráfico.
