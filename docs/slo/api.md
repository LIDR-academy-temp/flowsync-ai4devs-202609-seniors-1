# SLO de la API de tareas (`/api/v1/tasks`)

Objetivo de nivel de servicio para las rutas de tareas de FlowSync. Cubre solo
`/api/v1/tasks` y todo lo que cuelga de esa ruta (`/api/v1/tasks/...`). Las rutas
que quedan fuera están al final.

## 1. Indicador (SLI)

Fracción de peticiones a las rutas de tareas que cumplen las dos condiciones a la vez:
código de respuesta menor de 500 y duración menor de 500 ms.

```
SLI = peticiones buenas / peticiones totales
```

- **Peticiones totales (denominador):** todas las peticiones cuyo `http.route` empieza por
  `/api/v1/tasks`, con cualquier código y cualquier duración.
- **Peticiones buenas (numerador):** de ese conjunto, las que tienen
  `http.response.status_code` menor de 500 y cuya duración es menor de 500 ms.

Los datos salen de lo que la instrumentación ya guarda de cada petición, en el span
de servidor de la petición (`SPAN_KIND_SERVER`): la ruta (`http.route`), el código de
respuesta (`http.response.status_code`) y la duración del span. Un código 4xx cuenta como
bueno, porque es el cliente el que se equivoca y no el servicio.

## 2. Objetivo y ventana

- **Objetivo:** el 99 % del SLI.
- **Ventana:** móvil de 28 días.

## 3. Presupuesto de error

El presupuesto es el número de peticiones que pueden no cumplir el indicador dentro de la
ventana sin incumplir el objetivo.

```
presupuesto = (1 − 0,99) × peticiones totales en la ventana
```

Con el volumen **supuesto** de 20.000 peticiones en la ventana:

```
presupuesto = 0,01 × 20.000 = 200 peticiones
```

> **Supuesto, no medido:** los 20.000 son un volumen de ejemplo. Se sustituye por el
> volumen real de peticiones a `/api/v1/tasks` en 28 días en cuanto haya datos, y el
> presupuesto se recalcula con la misma fórmula. Con 2.000 peticiones, por ejemplo, el
> presupuesto sería de 20.

El presupuesto restante en cada momento es `presupuesto − peticiones malas en la ventana`.

## 4. Alerta

Una única alerta, sobre el síntoma que nota quien usa el producto: las acciones sobre tareas
van lentas o fallan. No avisa por causas internas (CPU, conexiones a la base de datos,
reinicios).

Se dispara cuando el **ritmo de consumo** del presupuesto lo agotaría antes de cerrar la
ventana de 28 días:

```
ritmo de consumo = peticiones malas en el periodo de evaluación
                   / (presupuesto × duración del periodo / 28 días)
```

La alerta salta cuando el ritmo de consumo es mayor que 1: a ese ritmo, el presupuesto se
agota antes de que termine la ventana. El periodo de evaluación concreto se fija en la
implementación de la alerta; este documento no lo fija.

## 5. Fuera del objetivo

- **Rutas de autenticación y cuenta:** `/api/v1/auth/*` (registro, inicio de sesión) y
  `/api/v1/account/*` (perfil, cierre de sesión). No cuentan para este SLO. Si hace falta
  medirlas, necesitan su propio objetivo y su propio presupuesto.
- **Búsqueda de tareas por parecido:** queda fuera explícitamente, porque llamaría a un
  proveedor externo. Hoy no existe en el código: el análisis de amenazas de
  `docs/seguridad/analisis-de-amenazas-2026-09-25.md` (LLM08) la marca como fuera de
  alcance. Si se añade, necesita su propio objetivo, por la dependencia externa.
- **Documentación y comprobación de vida:** `/api`, `/health` y la raíz `/`, que no son
  rutas de tareas.
