# SLO de la API de FlowSync: rutas de `/api/v1/tasks`

Objetivo de nivel de servicio (SLO) de las rutas de tareas. Los números de este documento son los acordados; todo lo que **no esté medido** va marcado como **SUPUESTO** y se sustituye por el dato real cuando exista.

## Qué rutas cubre

Las diez rutas del grupo `tasks` de `backend/start/routes.ts` (prefijo `/api/v1/tasks`, todas con `auth`). El valor de `http.route` es la plantilla de la ruta, no la URL concreta:

| Método | `http.route` | Controlador |
|---|---|---|
| GET | `/api/v1/tasks` | `Tasks.index` |
| POST | `/api/v1/tasks` | `Tasks.store` |
| GET | `/api/v1/tasks/trash` | `TaskTrash.index` |
| GET | `/api/v1/tasks/:id` | `Tasks.show` |
| DELETE | `/api/v1/tasks/:id` | `Tasks.destroy` |
| POST | `/api/v1/tasks/:id/restore` | `TaskTrash.restore` |
| PATCH | `/api/v1/tasks/:id/status` | `TaskStatuses.update` |
| PUT | `/api/v1/tasks/:id/due-date` | `TaskDueDates.update` |
| GET | `/api/v1/tasks/:id/comments` | `TaskComments.index` |
| POST | `/api/v1/tasks/:id/comments` | `TaskComments.store` |

Quedan fuera `/health`, la documentación OpenAPI (`/api`, `/api.json`, `/api.yaml`), `/api/v1/auth/*` y `/api/v1/account/*`.

## 1. Indicador (SLI)

Fracción de peticiones a esas rutas contestadas con un código menor de 500 y en menos de 500 ms.

```
SLI = peticiones buenas / peticiones válidas
```

Se calcula con lo que la instrumentación (`@adonisjs/otel`) ya guarda en el **span de servidor** de cada traza:

- `http.route`: decide si la petición cuenta (debe ser una de las diez de la tabla).
- `http.response.status_code`: decide el éxito por código.
- duración del span: decide el éxito por latencia.

**Denominador (peticiones válidas):** todos los spans de servidor cuyo `http.route` es una de las diez rutas, con **cualquier** código de respuesta.

**Numerador (peticiones buenas):** los del denominador con `http.response.status_code < 500` **y** duración del span `< 500 ms`. Si una petición falla en cualquiera de las dos condiciones, es mala.

**Los 4xx:** entran en el denominador y, si responden en menos de 500 ms, también en el numerador. Un 401, un 404 o un 422 son la API haciendo bien su trabajo ante una petición incorrecta de quien la llama: no son fallo del servicio. Un 4xx que tarde 500 ms o más sí es mala, porque la lentitud es del servicio, no de quien llama.

Precisiones:

- Una petición que no casa con ninguna ruta no tiene `http.route` y no entra en el denominador.
- La duración es la del servidor: no incluye la red entre el navegador y la API.
- Un 5xx es siempre mala, tarde lo que tarde.

## 2. Objetivo

**El 99 % de las peticiones válidas son buenas, sobre una ventana móvil de 28 días.**

```
SLI ≥ 0,99 sobre los últimos 28 días (ventana móvil)
```

## 3. Presupuesto de error

El presupuesto es lo que sobra hasta el 100 %: el 1 % de las peticiones válidas puede ser mala.

**SUPUESTO:** 20.000 peticiones válidas en la ventana de 28 días. No es un dato medido; se sustituye por el volumen real de las diez rutas en 28 días.

```
presupuesto = 20.000 peticiones × (1 − 0,99)
            = 20.000 × 0,01
            = 200 peticiones malas en 28 días
```

La petición 201 mala de la ventana incumple el objetivo. Con el mismo supuesto, el ritmo medio es 20.000 / 672 h ≈ **29,8 peticiones por hora** (28 días × 24 h = 672 h), y el consumo «normal» (1×, el que agota el presupuesto justo al cerrar la ventana) es 200 / 672 h ≈ **0,30 peticiones malas por hora**.

Si el volumen real es otro, el presupuesto es `volumen × 0,01`; el porcentaje no cambia.

## 4. Alerta (una sola)

**Síntoma que nota quien usa el producto:** «las peticiones a las tareas están fallando o tardando más de lo permitido a un ritmo que agotaría el presupuesto antes de cerrar la ventana». Se avisa por lo que ve quien usa FlowSync (errores y lentitud al trabajar con sus tareas), no por la CPU ni por la base de datos.

**Condición que la dispara:** ritmo de consumo (*burn rate*) **≥ 6×** medido en una ventana de observación de **6 horas**.

```
ritmo de consumo = fracción de peticiones malas en la ventana / 0,01
se dispara si:  malas / válidas  (últimas 6 h)  ≥  6 × 0,01 = 6 %
```

### Por qué ese umbral tiene sentido con el presupuesto

Con el supuesto de 20.000 peticiones y 200 de presupuesto:

- **Cuándo agotaría el presupuesto:** a 6× se gasta en 28 días / 6 ≈ 4,7 días (112 h). Hay margen para actuar antes de incumplir, y a la vez el aviso es útil: en esas 112 h la ventana se quemaría entera.
- **Qué parte del presupuesto se ha gastado cuando salta:** 6 h a 6× = 6 × 6 / 672 ≈ **5,4 % del presupuesto**, unas **10,7 peticiones malas** de las 200.
- **Con qué volumen salta:** 6 h a 29,8 peticiones/hora son ≈ 179 peticiones; el 6 % son ≈ 10,7, así que hacen falta **unas 11 peticiones malas en 6 h**.
- **No es ruidosa:** una petición mala suelta es el 0,5 % del presupuesto (1 de 200) y no dispara nada; hace falta una racha sostenida. Un consumo normal (1×, 0,3 malas por hora, ≈ 1,8 en 6 h) queda seis veces por debajo.
- **No llega tarde:** un fallo total (100 % malas, ritmo 100×) con ese tráfico supera las 11 malas en unos 22 minutos (11 / 29,8 por hora ≈ 0,37 h).
- **Por qué 6 h y no 1 h:** con ≈ 30 peticiones por hora, una ventana de 1 h tiene muy pocas peticiones y 2 o 3 malas ya serían un 6–10 %. Seis horas dan una muestra de cientos de peticiones.

**Limitación asumida:** una sola alerta no distingue entre un fallo total y uno lento; el fallo total se detecta en minutos por el mismo umbral, pero un consumo entre 1× y 6× (agotaría el presupuesto en más de 4,7 días) no avisa y se ve en la revisión del presupuesto. Los números dependen del supuesto de volumen: con tráfico real mucho menor, el umbral de ≈ 11 peticiones malas se revisa.

Este documento **no configura** la alerta en ninguna herramienta: solo la define.

## Fuera de este SLO

**La búsqueda de tareas por parecido queda fuera.** Llama a un proveedor externo, cuya latencia y fallos no controlamos, y merece un objetivo aparte, con su propio indicador y su propio presupuesto. Mezclarla aquí gastaría el presupuesto de las tareas con causas ajenas al servicio propio.

**Esa ruta todavía no existe en el backend:** `backend/start/routes.ts` no la define (las diez rutas de la tabla son todas las de `tasks`). Cuando se cree, no entrará en este SLO por el filtro de `http.route`, y su objetivo se escribirá en otro documento.

## Qué se sustituye cuando haya datos reales

| Dato | Estado | Sustituir por |
|---|---|---|
| 20.000 peticiones en 28 días | **SUPUESTO** | volumen real de las diez rutas |
| ≈ 29,8 peticiones/hora | derivado del supuesto | volumen real / 672 h |
| 200 peticiones de presupuesto | derivado del supuesto | volumen real × 0,01 |
| ≈ 10,7 malas para disparar la alerta | derivado del supuesto | 6 h × volumen/hora × 0,06 |
| 99 %, 28 días, 500 ms, código < 500 | acordado | — |
