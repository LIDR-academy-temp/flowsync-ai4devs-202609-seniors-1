# SLO de la API de tareas (`/api/v1/tasks`)

Objetivo de nivel de servicio de las rutas de tareas de la API de FlowSync. Se mide con lo que el backend ya registra en cada petición desde que lleva `@adonisjs/otel`, y sirve para decidir con números cuándo una degradación merece que alguien deje lo que está haciendo.

## Alcance

Entran todas las peticiones a las rutas con prefijo `/api/v1/tasks` (`backend/start/routes.ts`):

| Método | Ruta |
|---|---|
| GET, POST | `/api/v1/tasks` |
| GET | `/api/v1/tasks/trash` |
| GET, DELETE | `/api/v1/tasks/:id` |
| POST | `/api/v1/tasks/:id/restore` |
| PATCH | `/api/v1/tasks/:id/status` |
| PUT | `/api/v1/tasks/:id/due-date` |
| GET, POST | `/api/v1/tasks/:id/comments` |

### Exclusión: búsqueda de tareas por parecido

La búsqueda de tareas por parecido **queda fuera de este SLO**, aunque cuelgue de `/api/v1/tasks`. Llama a un proveedor externo, de modo que su latencia y sus fallos dependen de un servicio que no controlamos: si contara aquí, una mala tarde del proveedor gastaría el presupuesto del resto de rutas de tareas, que no dependen de él. Merece un objetivo aparte, con su propio SLI, su propio umbral de latencia y su propio presupuesto de error.

Hoy esa ruta aún no existe en `backend/start/routes.ts`. Cuando se añada, se excluye por su `http.route` en el filtro del SLI (ver abajo) en el mismo cambio, y se escribe su SLO en un documento propio.

## SLI

Fracción de peticiones buenas sobre peticiones válidas, calculada a partir de los spans de servidor HTTP que exporta cada petición:

- `http.route`: la ruta tal como está declarada (`/api/v1/tasks/:id`, no el identificador concreto).
- `http.response.status_code`: el código de respuesta.
- La duración del span: el tiempo que tardó la API en responder.

```
                 peticiones a /api/v1/tasks con código < 500 y duración < 500 ms
SLI  =  ───────────────────────────────────────────────────────────────────────────
                            peticiones a /api/v1/tasks
```

- **Denominador:** toda petición cuyo `http.route` empiece por `/api/v1/tasks`, menos la búsqueda por parecido.
- **Numerador:** las del denominador que cumplen las dos condiciones a la vez: `http.response.status_code < 500` **y** duración `< 500 ms`.

Una petición mala es, por tanto, la que falla por culpa nuestra (5xx) o la que funciona pero tarda medio segundo o más. Los 4xx (validación, 401 sin sesión, 404) cuentan como buenas: la API respondió bien a una petición incorrecta.

Para comprobarlo a mano en Grafana (Explore → Tempo, TraceQL):

```
denominador:  { resource.service.name = "flowsync-api" && span.http.route =~ "/api/v1/tasks.*" }
malas:        { resource.service.name = "flowsync-api" && span.http.route =~ "/api/v1/tasks.*"
                && (span.http.response.status_code >= 500 || duration >= 500ms) }
```

## Objetivo

**99 %** de peticiones buenas sobre una **ventana móvil de 28 días**.

La ventana es móvil: en cada momento se mira hacia atrás 28 días, no un mes natural. Así el objetivo no se «resetea» el día 1 y una mala semana pesa lo mismo esté al principio o al final del mes. 28 días son cuatro semanas exactas, así que la ventana siempre contiene el mismo número de lunes que de sábados.

## Presupuesto de error

El presupuesto es el 1 % que el objetivo deja fuera: las peticiones que pueden salir mal en 28 días sin incumplir el SLO.

| | Peticiones en 28 días |
|---|---|
| Volumen total (**supuesto**) | 20.000 |
| Buenas exigidas (99 %) | 19.800 |
| **Presupuesto de error (1 %)** | **200** |

> **El volumen de 20.000 peticiones es un supuesto**, no un dato medido. Hay que sustituirlo por el tráfico real de `/api/v1/tasks` en una ventana de 28 días (el denominador del SLI) en cuanto haya datos suficientes, y recalcular el presupuesto: siempre es el 1 % de ese volumen.

Con el supuesto, gastar el presupuesto a ritmo constante son unas 7 peticiones malas al día (200 / 28). Ese ritmo es el que define una **tasa de consumo de 1**: a tasa 1 el presupuesto se acaba justo al cerrar la ventana; por encima de 1, antes.

## Alerta

Hay **una sola alerta**, y se redacta como lo nota quien usa FlowSync, no como lo vemos por dentro:

> **Las tareas están fallando o tardando para quien usa FlowSync.** Demasiadas personas ven errores o esperas de medio segundo o más al abrir, crear, mover o comentar tareas. A este ritmo se agota antes de 28 días el margen de fallos que nos hemos dado.

- **Cuándo salta:** cuando la tasa de consumo del presupuesto, sostenida, lo agotaría antes de que cierre la ventana de 28 días (tasa de consumo > 1).
- **Qué no dice:** la causa. No habla de la base de datos, de la CPU ni de un despliegue. Esas son hipótesis para quien la atienda, no el motivo de la alerta. Una base lenta que nadie nota no alerta; una API que responde 500 aunque todo «parezca sano» sí.
- **No hay más alertas sobre este SLO.** Si hace falta otra, se discute primero si mide algo que note quien usa el producto.
