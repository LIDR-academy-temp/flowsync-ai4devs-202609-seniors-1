# Objetivo de nivel de servicio (SLO) de la API de tareas

Alcance: las rutas bajo `/api/v1/tasks`, todas con autenticación:

| Método | Ruta |
|---|---|
| GET, POST | `/api/v1/tasks` |
| GET | `/api/v1/tasks/trash` |
| GET, DELETE | `/api/v1/tasks/:id` |
| POST | `/api/v1/tasks/:id/restore` |
| PATCH | `/api/v1/tasks/:id/status` |
| PUT | `/api/v1/tasks/:id/due-date` |
| GET, POST | `/api/v1/tasks/:id/comments` |

Fuera de alcance: `auth` y `account`.

## Indicador (SLI)

Fracción de peticiones a esas rutas que se contestan **con un código menor de 500 y en menos de 500 ms**:

```
SLI = peticiones buenas / peticiones totales

buena = código de respuesta < 500  Y  duración < 500 ms
```

- Un 4xx cuenta como **buena**, siempre que sea rápida: un 401, un 404 o un 422 son respuestas correctas del servicio a una petición incorrecta.
- Una respuesta 2xx de 500 ms o más cuenta como **mala**: el fallo es de latencia.
- Una respuesta 5xx cuenta como **mala**, sea cual sea su duración.
- Una petición sin respuesta (conexión cortada, tiempo agotado) cuenta como **mala**.

## Objetivo (SLO)

**SLI ≥ 99 %** sobre una **ventana móvil de 28 días**.

## Presupuesto de error

El presupuesto es lo que sobra hasta el 100 %: **1 %** de las peticiones puede ser mala sin incumplir el objetivo. En peticiones, para un volumen **supuesto** de 20.000 peticiones en la ventana:

```
presupuesto = 20.000 × (1 − 0,99) = 200 peticiones malas
```

| | Peticiones |
|---|---|
| Volumen supuesto en 28 días | 20.000 |
| Buenas necesarias (99 %) | 19.800 |
| **Malas permitidas (presupuesto)** | **200** |
| Equivalente por día | ≈ 7,1 |

La regla es la misma con otro volumen: presupuesto = volumen × 1 %. Con 10.000 peticiones serían 100, y con 50.000, 500. El volumen de 20.000 es una suposición para dimensionarlo, no una medida: hay que sustituirlo por el real cuando haya tráfico.

## Cómo se mide

El backend exporta trazas y métricas por OpenTelemetry al servicio `observability` (ver «Observabilidad» en `CLAUDE.md`). El código de respuesta y la duración de cada petición salen de ahí, filtrando por la ruta `/api/v1/tasks*`.
