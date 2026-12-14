# SLO de la API: rutas de tareas (`/api/v1/tasks`)

Objetivo de nivel de servicio (Service Level Objective, SLO) de la capability `tasks` de la API de FlowSync. Sale de la instrumentación con `@adonisjs/otel` (`backend/config/otel.ts`), que se exporta al servicio `observability` de `compose.yaml` (`grafana/otel-lgtm`).

## Alcance

**Entran** todas las rutas del grupo `/api/v1/tasks` de `backend/start/routes.ts`, con cualquier método:

| Método | Ruta (tal como la guarda la instrumentación en `http.route`) |
|---|---|
| GET, POST | `/api/v1/tasks` |
| GET | `/api/v1/tasks/trash` |
| GET, DELETE | `/api/v1/tasks/:id` |
| POST | `/api/v1/tasks/:id/restore` |
| PATCH | `/api/v1/tasks/:id/status` |
| PUT | `/api/v1/tasks/:id/due-date` |
| GET, POST | `/api/v1/tasks/:id/comments` |

**Queda fuera, a propósito: la búsqueda de tareas por parecido.** Llama a un proveedor externo, así que su latencia y sus fallos dependen de un tercero, y si entrara aquí gastaría el presupuesto de las rutas que sí dependen solo de FlowSync. Tendrá un objetivo aparte con su propio presupuesto. Hoy todavía no tiene ruta: cuando se añada, su `http.route` se excluye explícitamente del selector de este SLO (ver «Cómo se mide») en el mismo cambio que la crea.

Tampoco cuentan las peticiones que no casan con ninguna ruta (un 404 del router). No llevan `http.route` y no son de esta capability.

## Indicador (SLI)

Se mide a partir de lo que la instrumentación ya guarda de cada petición: su **ruta** (`http.route`), su **código de respuesta** (`http.response.status_code`) y su **duración** (`http.server.request.duration`).

```
          peticiones a /api/v1/tasks… con código < 500 y duración < 500 ms
SLI  =  ───────────────────────────────────────────────────────────────────
                       peticiones a /api/v1/tasks…
```

- **Denominador:** todas las peticiones cuya `http.route` está en la tabla de «Alcance».
- **Numerador:** las del denominador que cumplen **las dos** condiciones a la vez: código de respuesta menor de 500 y duración menor de 500 milisegundos.
- Un 4xx (401 sin token, 404 de una tarea que no existe, 422 de validación) cuenta como **buena**: la API contestó bien a una petición equivocada. Un 5xx o una respuesta de 500 ms o más cuenta como **mala**, aunque al final llegue a contestar.

## Objetivo

**El 99 % de las peticiones a las rutas de tareas son buenas, sobre una ventana móvil de 28 días.**

La ventana es móvil: en cada momento se miran los últimos 28 días, no un mes natural que se reinicia. 28 días son cuatro semanas completas, así que cada ventana tiene los mismos lunes que domingos.

## Presupuesto de error

El presupuesto es lo que el objetivo permite fallar: el 1 % de las peticiones de la ventana.

| | Valor |
|---|---|
| Volumen en la ventana | **20.000 peticiones (SUPUESTO)** |
| Presupuesto en porcentaje | 100 % − 99 % = **1 %** |
| Presupuesto en peticiones | 20.000 × 0,01 = **200 peticiones malas en 28 días** |
| Ritmo que lo agota justo al cerrar la ventana | 200 / 28 ≈ **7 peticiones malas al día** |

> **El volumen de 20.000 es un supuesto, no una medida.** Se sustituye por el volumen real de la ventana, que da la propia instrumentación:
>
> ```promql
> sum(increase(http_server_request_duration_seconds_count{service_name="flowsync-api", http_route=~"/api/v1/tasks(/.*)?"}[28d]))
> ```
>
> El porcentaje no cambia; las peticiones del presupuesto son siempre el 1 % de ese número.

## Alerta

Hay **una sola** alerta, y describe lo que nota quien usa el producto, no qué se ha roto por dentro:

> **Las tareas están fallando o tardando más de medio segundo a un ritmo que agotaría el presupuesto del SLO antes de que cierre la ventana de 28 días.**

Salta cuando la tasa de consumo del presupuesto (*burn rate*) pasa de 1. Una tasa de 1 gasta el presupuesto entero en exactamente 28 días; por encima de 1, se acaba antes de cerrar la ventana. Como el objetivo es el 99 %, una tasa mayor que 1 equivale a que **más del 1 % de las peticiones sean malas**.

Se exigen las dos ventanas a la vez:

- **24 horas**, para que no salte por una petición suelta. Con el volumen supuesto entran unas 700 peticiones al día, y una tasa mayor que 1 en 24 h son más de 7 malas: lo que el presupuesto permite gastar en un día.
- **1 hora**, para que deje de sonar en cuanto el problema para, en vez de seguir sonando hasta que el día malo salga de la ventana de 24 h.

La alerta no nombra ninguna causa (base de datos, memoria, despliegue). La causa se busca después, en las trazas de Tempo de las peticiones malas.

## Cómo se mide

En el Prometheus del contenedor `observability`, la duración de cada petición llega como histograma, `http_server_request_duration_seconds`, en segundos. Uno de sus cortes es exactamente `le="0.5"`, así que el umbral de 500 ms se lee sin interpolar. Ojo: `le` significa «menor **o igual** que»: una petición de 500 ms justos cuenta como buena. La diferencia con «menor de 500 ms» es despreciable y es el límite de lo que da el histograma.

Selector de las rutas del SLO (cuando exista la búsqueda por parecido, se le añade `http_route!="<su ruta>"`):

```promql
{service_name="flowsync-api", http_route=~"/api/v1/tasks(/.*)?"}
```

SLI sobre la ventana de 28 días:

```promql
  sum(increase(http_server_request_duration_seconds_bucket{service_name="flowsync-api", http_route=~"/api/v1/tasks(/.*)?", http_response_status_code!~"5..", le="0.5"}[28d]))
/
  sum(increase(http_server_request_duration_seconds_count{service_name="flowsync-api", http_route=~"/api/v1/tasks(/.*)?"}[28d]))
```

Regla de la alerta (fracción de peticiones malas mayor que el 1 %, en 24 h **y** en 1 h):

```promql
(
  1 - (
      sum(rate(http_server_request_duration_seconds_bucket{service_name="flowsync-api", http_route=~"/api/v1/tasks(/.*)?", http_response_status_code!~"5..", le="0.5"}[24h]))
    /
      sum(rate(http_server_request_duration_seconds_count{service_name="flowsync-api", http_route=~"/api/v1/tasks(/.*)?"}[24h]))
  )
) > 0.01
and
(
  1 - (
      sum(rate(http_server_request_duration_seconds_bucket{service_name="flowsync-api", http_route=~"/api/v1/tasks(/.*)?", http_response_status_code!~"5..", le="0.5"}[1h]))
    /
      sum(rate(http_server_request_duration_seconds_count{service_name="flowsync-api", http_route=~"/api/v1/tasks(/.*)?"}[1h]))
  )
) > 0.01
```

El `0.01` es `1 − 0,99`: el presupuesto en fracción. Si cambia el objetivo, cambia este número y el resto de la regla se queda igual.
