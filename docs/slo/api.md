# SLO de la API de FlowSync: rutas de tareas

Objetivo de nivel de servicio de la API para las rutas de `/api/v1/tasks`. Los números del indicador, el objetivo y la ventana son fijos: se comparan con los del resto de la clase.

| Elemento | Valor |
|---|---|
| Alcance | Rutas de `/api/v1/tasks` (ver [Alcance](#alcance)) |
| Indicador | Fracción de peticiones con código < 500 **y** duración < 500 ms |
| Objetivo | 99 % |
| Ventana | Móvil, de 28 días |
| Presupuesto de error | 1 % = **200 peticiones** en la ventana, con un volumen **supuesto** de 20.000 |
| Alerta | Una sola: el presupuesto se gasta a un ritmo que lo agotaría antes de que termine la ventana |

## Alcance

Entran las diez rutas del grupo `tasks` de `backend/start/routes.ts`. En las trazas, son los valores de `http.route` que empiezan por `/api/v1/tasks`:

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

### Lo que queda fuera

Este objetivo **no cubre ninguna ruta que no sea de `/api/v1/tasks`**:

- registro: `POST /api/v1/auth/signup`;
- inicio de sesión: `POST /api/v1/auth/login`;
- perfil: `GET /api/v1/account/profile`;
- cierre de sesión: `POST /api/v1/account/logout`;
- salud: `GET /health`;
- documentación OpenAPI: `/api`, `/api.json`, `/api.yaml`;
- la raíz: `GET /`;
- y las peticiones que no casan con ninguna ruta (404). Esas no llegan al middleware del router, así que su tramo no lleva `http.route`.

Si alguna de estas rutas se quiere medir, necesita **su propio objetivo y su propio presupuesto de error**. No se suma a este, porque su volumen y lo que espera de ellas quien usa FlowSync son distintos. Un fallo en el inicio de sesión, por ejemplo, no debe gastar el presupuesto de las tareas, ni quedar escondido entre muchas peticiones de tareas que van bien.

## Indicador (SLI)

Sale de lo que la instrumentación (`@adonisjs/otel`) ya guarda en el tramo de tipo **Server** (`Kind: Server`) de cada petición HTTP:

| Dato | De dónde sale en el tramo Server |
|---|---|
| Ruta | Atributo `http.route`. Es el patrón de la ruta, no la URL concreta: `/api/v1/tasks/:id`, no `/api/v1/tasks/42`. Lo pone `otel_middleware` al resolver la ruta, y el nombre del tramo queda `MÉTODO patrón` (por ejemplo, `GET /api/v1/tasks/:id`). |
| Código de respuesta | Atributo `http.response.status_code`. Lo pone `otel_middleware` al terminar la petición, con `ctx.response.getStatus()`. |
| Duración | **No es un atributo.** Es `End time − Start time` del propio tramo Server, las dos horas que registra cualquier tramo. |

Definición, sobre la ventana:

```
            nº de tramos Server con http.route que empieza por /api/v1/tasks
               Y http.response.status_code < 500
               Y (End time − Start time) < 500 ms
SLI  =  ───────────────────────────────────────────────────────────────────────
            nº de tramos Server con http.route que empieza por /api/v1/tasks
```

- **Denominador:** todas las peticiones válidas a rutas de tareas, sea cual sea el resultado.
- **Numerador:** las que han ido bien para quien las hace. Tienen que cumplir **las dos** condiciones: no son un error del servidor y responden en menos de medio segundo.
- Una petición que contesta 200 en 800 ms **cuenta como mala**: para quien usa FlowSync, una lista de tareas que tarda casi un segundo también ha fallado.
- Los 4xx (401 sin sesión, 404 de una tarea que no existe, 422 de validación) **cuentan como buenos** si son rápidos. Son respuestas correctas del servidor a una petición incorrecta, y no dependen de la fiabilidad de la API.

## Objetivo (SLO)

**Al menos el 99 % de las peticiones a las rutas de `/api/v1/tasks` cumplen el indicador, sobre una ventana móvil de 28 días.**

La ventana es móvil: en cada momento se miran los últimos 28 días. No se reinicia al empezar el mes. 28 días son cuatro semanas exactas, así que cada ventana tiene los mismos días laborables y los mismos fines de semana.

## Presupuesto de error

El presupuesto es lo que el objetivo permite incumplir: `100 % − 99 % = 1 %` de las peticiones de la ventana.

En peticiones, con el volumen **supuesto** de **20.000 peticiones** a rutas de tareas en 28 días:

```
presupuesto = 20.000 × (1 − 0,99) = 20.000 × 0,01 = 200 peticiones
```

En 28 días caben **200 peticiones malas** (5xx o 500 ms o más) sin incumplir el objetivo.

> ⚠️ **20.000 es un supuesto, no una medida.** Se ha elegido para poder calcular el presupuesto antes de tener tráfico real. En cuanto haya 28 días de trazas, **se sustituirá por el volumen real** de peticiones a `/api/v1/tasks` en la ventana, y el presupuesto en peticiones se recalculará: siempre el 1 % de ese volumen. El porcentaje no cambia; el número de peticiones, sí.

Como referencia, el mismo supuesto repartido por igual: 20.000 / 28 ≈ **714 peticiones al día**, y un presupuesto de 200 / 28 ≈ **7 peticiones malas al día**.

## Alerta

Hay **una sola alerta**. Describe lo que nota quien usa FlowSync, no una causa interna: aquí no hay alertas de CPU, memoria, conexiones a la base ni nada parecido. Esas cosas sirven para investigar cuando salta la alerta, no para dispararla.

**Qué dice la alerta:**

> **Las tareas de FlowSync están fallando o tardando demasiado para quienes las usan, tan a menudo que, a este ritmo, el margen de fallos del mes se acaba antes de que terminen los 28 días.**

**Cuándo salta.** Se calcula el ritmo de gasto del presupuesto (*burn rate*) sobre las últimas 24 horas:

```
ritmo de gasto  =  fracción de peticiones malas en las últimas 24 h  /  1 %
```

- Un ritmo de **1** gasta exactamente el presupuesto en 28 días: se agota justo al terminar la ventana.
- Un ritmo **mayor que 1** lo agota **antes** de que termine la ventana. Con un ritmo de 2, por ejemplo, se acaba en 14 días.

La alerta salta cuando **el ritmo de gasto de las últimas 24 horas es mayor que 1**. Es decir, cuando más del 1 % de las peticiones a rutas de tareas del último día han sido malas. Con el volumen supuesto, eso son más de unas 7 peticiones malas de unas 714.

Se mira un día entero y no la última hora porque, con el volumen supuesto, una hora tiene unas 30 peticiones. Ahí una sola petición lenta ya supera el 1 % y la alerta saltaría por ruido. Cuando se conozca el volumen real, se revisa también este periodo.

**Qué hace quien la recibe.** Mira en las trazas qué valores de `http.route` concentran las peticiones malas y si son 5xx o lentitud. De ahí pasa a la causa.
