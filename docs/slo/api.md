# SLO de la API de FlowSync: rutas de tareas

Objetivo de nivel de servicio de la API de FlowSync, **solo para las rutas de `/api/v1/tasks`**.

## Alcance

Entran todas las peticiones cuya ruta empieza por `/api/v1/tasks`:

| Método | Ruta |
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

### Rutas fuera del objetivo

Queda fuera **toda ruta que no pertenezca a `/api/v1/tasks`**. Por ejemplo:

- `POST /api/v1/auth/signup` (registro)
- `POST /api/v1/auth/login` (inicio de sesión)
- `GET /api/v1/account/profile` y `POST /api/v1/account/logout`
- `/health`, `/api`, `/api.json`, `/api.yaml` y `/`

Sus peticiones no cuentan ni en el numerador ni en el denominador. Si hubiera que medirlas, necesitarían **su propio objetivo y su propio presupuesto de error**: no se suman a este.

## Indicador (SLI)

Fracción de peticiones a las rutas de `/api/v1/tasks` que responden con un código inferior a 500 y tardan menos de 500 milisegundos.

Cada petición se evalúa con tres datos de su tramo de servidor (`Kind: Server`): la ruta (`http.route`), el código de respuesta (`http.response.status_code`) y la duración (hora de fin menos hora de inicio).

```
                peticiones con ruta en /api/v1/tasks, código < 500 y duración < 500 ms
SLI = ---------------------------------------------------------------------------------
                          peticiones con ruta en /api/v1/tasks
```

- **Numerador (peticiones buenas):** ruta en `/api/v1/tasks`, código de respuesta **< 500** y duración **< 500 ms**.
- **Denominador (peticiones válidas):** todas las peticiones con ruta en `/api/v1/tasks`.

Una petición es **mala** si devuelve un código 5xx **o** si tarda 500 ms o más, aunque acabe bien. Un 4xx (por ejemplo, un 401 sin sesión o un 422 de validación) cuenta como buena si responde en menos de 500 ms: es un error de quien llama, no del servicio.

## Objetivo (SLO)

**Al menos el 99 % de las peticiones a `/api/v1/tasks` cumplen el indicador durante una ventana móvil de 28 días.**

La ventana es móvil: en cada momento se miran los últimos 28 días, no un mes natural.

## Presupuesto de error

El presupuesto es la parte de peticiones que puede incumplir el indicador sin romper el objetivo: el 1 %.

Con un volumen **supuesto** de 20.000 peticiones en la ventana:

```
presupuesto = (1 − 0,99) × 20.000 = 0,01 × 20.000 = 200 peticiones
```

En 28 días pueden fallar o ir lentas como mucho **200 peticiones**.

> **El volumen de 20.000 es una suposición.** Cuando haya datos reales, se sustituye por el número real de peticiones a `/api/v1/tasks` en la ventana de 28 días, y el presupuesto se recalcula como `0,01 × peticiones reales`.

## Alerta

Hay **una única alerta**, basada en lo que percibe el usuario (peticiones a sus tareas que fallan o van lentas), no en una causa interna (CPU, memoria, conexiones a la base de datos…).

**Se dispara cuando el ritmo de consumo del presupuesto indica que se agotará antes de terminar la ventana de 28 días.**

El ritmo de consumo compara la fracción de peticiones malas con la que permite el objetivo:

```
ritmo de consumo = (peticiones malas / peticiones válidas) / (1 − 0,99)
```

- Ritmo = 1: el presupuesto se gasta justo en 28 días.
- Ritmo > 1: a ese paso, el presupuesto se agota antes de que acabe la ventana.

**Condición:** ritmo de consumo **> 1**, medido sobre las peticiones a `/api/v1/tasks` de las **últimas 24 horas**.

Con el volumen supuesto (20.000 en 28 días, unas 714 al día), equivale a más de unas 7 peticiones malas en 24 horas: a ese paso se superarían las 200 antes de los 28 días.
