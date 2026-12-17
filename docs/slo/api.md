# SLO de la API: rutas de `/api/v1/tasks`

Objetivo de nivel de servicio (Service Level Objective, SLO) de las rutas de tareas de la API de FlowSync.

## Alcance

Todas las rutas bajo `/api/v1/tasks` (definidas en `backend/start/routes.ts`), con cualquier método: listado, creación, detalle, borrado, papelera y restauración, estado, fecha de vencimiento y comentarios. No se mide ninguna otra ruta.

## El indicador (SLI)

> La fracción de peticiones a `/api/v1/tasks` contestadas con un código HTTP **menor de 500** y en **menos de 500 milisegundos**.

```
SLI = peticiones buenas / peticiones totales

buena = código de respuesta < 500  Y  duración < 500 ms
```

Una petición es mala si falla por cualquiera de las dos condiciones: responde 5xx, o tarda 500 ms o más. Los 4xx cuentan como buenas (la API contestó bien a una petición incorrecta del cliente).

Se mide en el servidor, con la duración de la petición completa. La telemetría sale por OpenTelemetry (`flowsync-api`, ver `backend/otel.ts`).

## El objetivo

| | |
|---|---|
| Objetivo | **99 %** de peticiones buenas |
| Ventana | **móvil de 28 días** |

## Presupuesto de error

El presupuesto de error es lo que el objetivo permite fallar: `100 % − 99 % = 1 %`.

Para un volumen supuesto de **20.000 peticiones** en la ventana de 28 días:

```
presupuesto = 20.000 × (1 − 0,99) = 200 peticiones malas
```

| Concepto | Valor |
|---|---|
| Peticiones en la ventana (supuesto) | 20.000 |
| Peticiones buenas necesarias (99 %) | 19.800 |
| **Presupuesto de error** | **200 peticiones malas** |
| Equivalente por día (200 / 28) | ≈ 7,1 peticiones malas al día |

Cada petición 5xx o de 500 ms o más gasta una unidad de ese presupuesto. Con 200 malas en la ventana el SLI queda justo en el 99 %; la petición 201 incumple el objetivo.

### Cómo leerlo

- Una ventana móvil se recalcula a cada momento: las malas de hace más de 28 días dejan de contar y devuelven presupuesto.
- El volumen de 20.000 es un supuesto para dimensionar el presupuesto, no una medida. Si el tráfico real es otro, el porcentaje (1 %) se mantiene y el número de peticiones permitidas escala con él: por ejemplo, 100.000 peticiones darían 1.000.
