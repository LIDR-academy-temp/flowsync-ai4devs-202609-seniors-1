# SLO de la API: `/api/v1/tasks`

Qué fiabilidad se promete a quien usa la lista de tareas, cómo se mide y cuántos fallos caben antes
de incumplirla.

| | |
|---|---|
| **Indicador (SLI)** | fracción de peticiones contestadas con un código menor de 500 **y** en menos de 500 ms |
| **Objetivo (SLO)** | al menos el 99 % |
| **Ventana** | 28 días, móvil |
| **Presupuesto de error** | **200 peticiones** por ventana, para un volumen supuesto de 20.000 |

## Alcance

Entran todas las rutas que cuelgan de `/api/v1/tasks`, declaradas en
[`backend/start/routes.ts`](../../backend/start/routes.ts), y se miden juntas, con un solo indicador:

| Método | Ruta |
|---|---|
| `GET`, `POST` | `/api/v1/tasks` |
| `GET` | `/api/v1/tasks/trash` |
| `GET`, `DELETE` | `/api/v1/tasks/:id` |
| `POST` | `/api/v1/tasks/:id/restore` |
| `PATCH` | `/api/v1/tasks/:id/status` |
| `PUT` | `/api/v1/tasks/:id/due-date` |
| `GET`, `POST` | `/api/v1/tasks/:id/comments` |

Queda fuera todo lo demás: el registro y el inicio de sesión (`/api/v1/auth`), la cuenta
(`/api/v1/account`), `/health`, la documentación (`/api`) y `/`. Sus fallos no gastan este
presupuesto. Si hay que comprometerse con alguna de esas rutas, necesita su propio objetivo.

## Indicador

```
        peticiones a /api/v1/tasks con código < 500 y duración < 500 ms
SLI = ───────────────────────────────────────────────────────────────────
                   todas las peticiones a /api/v1/tasks
```

Las dos condiciones se exigen a la vez:

| Respuesta | ¿Cumple? | Por qué |
|---|---|---|
| `200` en 80 ms | sí | |
| `404` o `422` en 80 ms | sí | la API ha contestado bien a una petición incorrecta |
| `200` en 900 ms | **no** | llega, pero tarde |
| `500` en 80 ms | **no** | falla, aunque sea rápido |
| `500` en 900 ms | **no** | incumple las dos condiciones, pero gasta **una** petición, no dos |

Los tres datos los registra la instrumentación del backend en cada petición:

| Dato | Atributo de OpenTelemetry |
|---|---|
| Ruta | `http.route` |
| Código de respuesta | `http.response.status_code` |
| Duración | la del tramo de la petición (`kind` = `server`) |

La duración se mide en el servidor: no incluye la red ni lo que tarda el navegador en pintar.

## Objetivo

**SLI ≥ 99 %, sobre una ventana móvil de 28 días.**

Móvil quiere decir que en cada momento se miran los últimos 28 días. El presupuesto no se repone de
golpe a primeros de mes: cada petición fallida deja de contar cuando cumple 28 días.

## Presupuesto de error

Es lo que el objetivo permite fallar:

```
presupuesto = volumen de la ventana × (1 − objetivo)
            = 20.000 × (1 − 0,99)
            = 200 peticiones
```

Con 20.000 peticiones en 28 días, **hasta 200 pueden incumplir el indicador**. Con 200 el objetivo se
cumple justo; con 201, no.

> **El volumen es un supuesto, no una medida.** 20.000 sirve para poder dar el presupuesto en
> peticiones antes de tener tráfico real. Cuando se conozca el volumen de una ventana completa, se
> sustituye en la fórmula y se recalcula. El objetivo y la ventana no cambian por eso.

## Lo que falta para poder medirlo

Hoy no se puede comprobar si el objetivo se cumple:

- En producción la API no exporta telemetría: no tiene configurado `OTEL_EXPORTER_OTLP_ENDPOINT`.
- En desarrollo sí, pero el servicio `observability` de [`compose.yaml`](../../compose.yaml) no tiene
  volumen y pierde los datos al borrar el contenedor. Sirve para mirar peticiones sueltas, no para
  acumular 28 días.
