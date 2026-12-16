# SLO de la API — rutas de tareas

**Alcance:** `/api/v1/tasks` y todo lo que cuelga de ella · **Ventana:** 28 días, móvil · **Objetivo:** 99 % · **Estado:** volumen supuesto, pendiente del real

Qué promete la API a quien trabaja con sus tareas, cómo se mide con lo que ya guardan las trazas y cuándo se avisa. Los números de este documento son estos y no otros. Si alguno cambia, se cambia aquí.

## Qué rutas entran

Entran todas las rutas que [`backend/start/routes.ts`](../../backend/start/routes.ts) declara bajo `/api/v1/tasks`. Hoy son estas:

| Método y ruta (`http.route`) |
|---|
| `GET /api/v1/tasks` |
| `POST /api/v1/tasks` |
| `GET /api/v1/tasks/trash` |
| `GET /api/v1/tasks/:id` |
| `DELETE /api/v1/tasks/:id` |
| `POST /api/v1/tasks/:id/restore` |
| `PATCH /api/v1/tasks/:id/status` |
| `PUT /api/v1/tasks/:id/due-date` |
| `GET /api/v1/tasks/:id/comments` |
| `POST /api/v1/tasks/:id/comments` |

Los comentarios entran porque su ruta cuelga de `/api/v1/tasks`. Las rutas de `auth` y de `account` no entran.

## Qué queda fuera

**La búsqueda de tareas por parecido.** Llama a un proveedor externo, así que su latencia y sus fallos dependen en parte de alguien que no es esta API. Si entrara aquí, cada caída del proveedor gastaría el presupuesto de las rutas que no dependen de él, y la alerta sonaría por algo que no se arregla en la API. **Merece un objetivo aparte, con su propio indicador, su propio umbral de latencia y su propio presupuesto.** No se escribe en este documento.

Hoy esa ruta todavía no existe en `routes.ts`. Cuando se añada, y más aún si se añade bajo `/api/v1/tasks`, hay que excluirla **por su `http.route` exacto** del denominador de abajo, en el mismo cambio que la crea. Si no se excluye, entra en este SLO sin que nadie lo decida.

## El indicador

```
                peticiones buenas
SLI  =  ─────────────────────────────────
                peticiones válidas
```

Se calcula con lo que la instrumentación ([`backend/config/otel.ts`](../../backend/config/otel.ts)) ya guarda de cada petición. Cada petición produce un span de servidor del servicio `flowsync-api`, y de él se usan tres datos:

| Dato | De dónde sale |
|---|---|
| Ruta | atributo `http.route`: el patrón declarado (`/api/v1/tasks/:id`), no la URL concreta |
| Código de respuesta | atributo `http.response.status_code` |
| Duración | la duración del span de servidor, desde que entra la petición hasta que sale la respuesta |

**Denominador: peticiones válidas.** Todo span de servidor de `flowsync-api` cuyo `http.route` sea `/api/v1/tasks` o empiece por `/api/v1/tasks/`, menos la búsqueda por parecido cuando exista.

**Numerador: peticiones buenas.** Las del denominador que cumplen **las dos** condiciones:

- `http.response.status_code` **menor de 500**;
- duración **menor de 500 milisegundos**.

Una petición que contesta `200` en 600 ms es mala. Una que contesta `500` en 20 ms también. Los `4xx` (`401`, `404`, `422`…) cuentan como buenos si llegan a tiempo: la API ha hecho bien su trabajo al rechazar algo incorrecto.

Las mismas dos selecciones, escritas en TraceQL para buscarlas en Tempo (Grafana → Explore → Tempo):

```
# denominador
{ resource.service.name = "flowsync-api" && kind = server
  && span.http.route =~ "/api/v1/tasks(/.*)?" }

# numerador
{ resource.service.name = "flowsync-api" && kind = server
  && span.http.route =~ "/api/v1/tasks(/.*)?"
  && span.http.response.status_code < 500 && duration < 500ms }
```

Una petición a una URL que no coincide con ninguna ruta declarada no lleva `http.route`, así que no entra en el denominador.

> ⚠️ Antes de medir con esto la ventana completa, hay que comprobar cuánto tiempo guarda las trazas el destino. Si las borra antes de 28 días, el recuento de la ventana tiene que salir de contadores derivados de estos mismos spans, no de buscar trazas.

## El objetivo

**SLI ≥ 99 %**, medido sobre los **últimos 28 días**. La ventana es móvil: cada día entra el más reciente y sale el más antiguo. No hay un primero de mes en el que el contador vuelva a cero.

## El presupuesto de error

El presupuesto es lo que el objetivo deja fallar: el **1 %** de las peticiones válidas de la ventana.

> **Volumen supuesto: 20.000 peticiones válidas en 28 días.** Es un supuesto, no una medida. **Hay que sustituirlo por el volumen real** en cuanto se sepa, contando el denominador de arriba sobre una ventana completa, y rehacer las cuentas de esta sección.

| | Peticiones en 28 días |
|---|---|
| Válidas (supuesto) | 20.000 |
| Buenas, como mínimo (99 %) | 19.800 |
| **Presupuesto de error: malas, como máximo (1 %)** | **200** |

Gastado a ritmo constante, el presupuesto da para 200 / 28 ≈ **7 peticiones malas al día**. Con 20.000 en 28 días entran unas 714 peticiones al día, unas 30 a la hora. Si el volumen real es otro, cambian las 200 y las 7, pero no el 1 %.

## La alerta

Hay una sola alerta.

> **Quien usa FlowSync está viendo fallar o tardar demasiado sus operaciones con tareas, a un ritmo que agota el presupuesto de los 28 días antes de que cierre la ventana.**

La alerta describe lo que nota quien usa el producto: abrir la lista, crear una tarea o cambiarle el estado falla o tarda más de medio segundo. No describe una causa interna. No es «la base va lenta», ni «hay excepciones en los registros», ni «la CPU está alta». La causa se busca después, en las trazas de las peticiones malas.

**Condición.** El ritmo de gasto es la fracción de peticiones malas observada, dividida entre la que el objetivo permite:

```
                     peticiones malas / peticiones válidas   (en el periodo observado)
ritmo de gasto  =  ─────────────────────────────────────────
                                     0,01
```

- **Ritmo 1:** el presupuesto se acaba justo al cerrar los 28 días. Es el límite.
- **Ritmo mayor que 1:** a ese ritmo, las 200 peticiones malas se gastan antes de que cierre la ventana. **Se avisa.**
- **Ritmo menor que 1:** sobra presupuesto. No se avisa.

**Pendiente: cuánto tiempo se observa para calcular el ritmo.** Este documento no fija ese periodo porque no estaba entre los números acordados, y hay que decidirlo antes de configurar la alerta. Al elegirlo, conviene tener en cuenta que con el volumen supuesto entran unas 30 peticiones a la hora. En un periodo corto, una sola petición mala ya pasa del 1 % y haría sonar la alerta. Cuanto más largo el periodo, menos ruido, pero más tarde se avisa.
