# SLO de la API: rutas de `/api/v1/tasks`

Objetivo de nivel de servicio (Service Level Objective, SLO) de las rutas de tareas de la API de FlowSync.

## Alcance

Dentro: todas las rutas bajo `/api/v1/tasks` (definidas en `backend/start/routes.ts`), con cualquier método: listado, creación, detalle, borrado, papelera y restauración, estado, fecha de vencimiento y comentarios.

Fuera, de forma explícita: **la búsqueda de tareas por parecido**. Esa búsqueda llama a un proveedor externo, así que su latencia y sus fallos no dependen de FlowSync y no deben gastar el presupuesto de este SLO ni esconderse dentro de él. Tendrá su propio objetivo y su propio presupuesto, que se escribirán aparte cuando exista la ruta (hoy no existe). Mientras tanto, si se publica bajo `/api/v1/tasks`, hay que excluirla de las dos cuentas del indicador (numerador y denominador).

## El indicador (SLI)

> La fracción de peticiones a `/api/v1/tasks` contestadas con un código HTTP **menor de 500** y en **menos de 500 milisegundos**.

```
SLI = peticiones buenas / peticiones totales
```

Se calcula con los datos que la instrumentación (OpenTelemetry, servicio `flowsync-api`, ver `backend/otel.ts`) ya guarda de cada petición: la ruta, el código de respuesta y la duración. No hace falta registrar nada más.

| | Qué cuenta | Dato de la instrumentación |
|---|---|---|
| **Denominador** (totales) | Toda petición recibida cuya ruta empieza por `/api/v1/tasks` | `http.route` |
| **Numerador** (buenas) | Las del denominador con código `< 500` **y** duración `< 500 ms` | `http.response.status_code` y duración de la petición |

Una petición es mala si falla cualquiera de las dos condiciones: responde 5xx, o tarda 500 ms o más. También es mala la que no llega a tener código de respuesta (conexión cortada). Los 4xx cuentan como buenas: la API contestó bien a una petición incorrecta del cliente.

## El objetivo

| | |
|---|---|
| Objetivo | **99 %** de peticiones buenas |
| Ventana | **móvil de 28 días** |

## Presupuesto de error

El presupuesto de error es lo que el objetivo permite fallar: `100 % − 99 % = 1 %`.

Expresado en peticiones, para un **volumen supuesto de 20.000 peticiones** en la ventana de 28 días:

```
presupuesto = 20.000 × (1 − 0,99) = 200 peticiones malas
```

| Concepto | Valor |
|---|---|
| Volumen en la ventana (**supuesto**) | 20.000 peticiones |
| Peticiones buenas necesarias (99 %) | 19.800 |
| **Presupuesto de error** | **200 peticiones malas** |
| Equivalente por día (200 / 28) | ≈ 7,1 peticiones malas al día |

Cada petición 5xx o de 500 ms o más gasta una unidad. Con 200 malas en la ventana el SLI queda justo en el 99 %; la petición 201 incumple el objetivo.

> **El 20.000 es un supuesto y hay que sustituirlo por el volumen real.** Con el tráfico medido de `/api/v1/tasks` en una ventana de 28 días, el presupuesto es `volumen real × 0,01`. El 1 % no cambia; el número de peticiones permitidas sí. Por ejemplo, con 100.000 peticiones serían 1.000.

Una ventana móvil se recalcula a cada momento: las malas de hace más de 28 días dejan de contar y devuelven presupuesto.

## Alerta

Una sola alerta, escrita como lo que nota quien usa el producto y no como una causa interna (no se alerta por CPU, por la base de datos ni por un despliegue):

> **Quien usa FlowSync está viendo fallos o lentitud al trabajar con sus tareas, a un ritmo que agotará el presupuesto de error antes de que acabe la ventana.**

Se activa por el **ritmo de consumo del presupuesto** (burn rate):

```
ritmo de consumo = (malas / totales en las últimas 6 h) / (1 − 0,99)
```

- Un ritmo de **1** gasta el presupuesto justo en los 28 días: se agota al llegar el final de la ventana.
- **Se activa cuando el ritmo es ≥ 6 durante 6 horas seguidas.** A ese ritmo el presupuesto se agota en 28 / 6 ≈ 4,7 días, mucho antes de que termine la ventana, y todavía queda tiempo de reaccionar.

Con el volumen supuesto (≈ 30 peticiones a la hora, unas 180 en 6 h), el umbral equivale a unas 11 peticiones malas en esas 6 horas. Como el umbral es una proporción, sigue valiendo al cambiar el volumen real; lo que cambia es cuántas peticiones malas hacen falta para alcanzarlo.

Solo hay esta alerta. Si resulta demasiado ruidosa o demasiado lenta, se ajusta el umbral o la duración aquí, sin añadir otras.
