# SLO de la API: rutas de tareas

**Al menos el 99 % de las peticiones a `/api/v1/tasks` responden con un código inferior a 500 en
menos de 500 milisegundos, medido sobre los últimos 28 días.**

| | |
|---|---|
| Indicador (SLI) | peticiones buenas / peticiones válidas |
| Objetivo | ≥ 99 % |
| Ventana | móvil, los últimos 28 días |
| Volumen supuesto | 20.000 peticiones en la ventana |
| Presupuesto de error | **200 peticiones** en la ventana |

## Indicador

```
        peticiones válidas con código < 500 Y duración < 500 ms
SLI = ───────────────────────────────────────────────────────────
                       peticiones válidas
```

- **Petición válida** (denominador): cualquiera que atienda una ruta de `/api/v1/tasks` o que cuelgue
  de ella, con cualquier método y salvo las [exclusiones](#qué-queda-fuera).
- **Petición buena** (numerador): la válida que cumple **las dos** condiciones. Un `200` que tarda
  500 ms o más es mala, y un `500` inmediato también. La que falla en las dos cosas cuenta una vez.
- **Los `4xx` cuentan como buenos** si llegan a tiempo: un `401`, un `404` o un `422` son la respuesta
  correcta a una petición incorrecta, no un fallo de la API.
- Se cuentan **peticiones**, no rutas: una ruta con mucho tráfico pesa más que una que apenas se usa.

## Presupuesto de error

El 1 % que el objetivo permite incumplir, en peticiones:

```
20.000 peticiones × (1 − 0,99) = 200 peticiones malas en 28 días
```

- Con 200 malas el objetivo se cumple justo (19.800 buenas, 99 %). Con 201, se incumple.
- Repartido por igual son unas 7 al día, sobre unas 714 peticiones diarias.
- Errores y lentitud gastan **el mismo** presupuesto: 150 respuestas `5xx` y 50 lentas lo agotan.
- La ventana es móvil: el presupuesto no se renueva a primeros de mes. Cada petición mala deja de
  contar a los 28 días de haber ocurrido.

> **Los 20.000 son una suposición, no una medición.** Cuando haya 28 días de tráfico real se sustituye
> por el volumen medido y se recalcula: presupuesto = volumen × 0,01. El 99 % no cambia por ello.

## Qué entra

Las rutas del grupo `tasks` de [`backend/start/routes.ts`](../../backend/start/routes.ts). Hoy:

| Método | Ruta |
|---|---|
| `GET`, `POST` | `/api/v1/tasks` |
| `GET` | `/api/v1/tasks/trash` |
| `GET`, `DELETE` | `/api/v1/tasks/:id` |
| `POST` | `/api/v1/tasks/:id/restore` |
| `PATCH` | `/api/v1/tasks/:id/status` |
| `PUT` | `/api/v1/tasks/:id/due-date` |
| `GET`, `POST` | `/api/v1/tasks/:id/comments` |

Una ruta nueva bajo `/api/v1/tasks` entra sola, salvo que se excluya aquí.

## Qué queda fuera

- **La búsqueda de tareas por parecido.** Llama a un proveedor externo, así que su latencia y sus
  errores no dependen de nosotros, y una caída suya gastaría el presupuesto de rutas que funcionan.
  Queda fuera aunque su ruta cuelgue de `/api/v1/tasks`.
  **Todavía no existe en el código**: quien la añada tiene que anotar aquí su ruta y excluirla de las
  consultas de abajo en el mismo cambio, porque por su prefijo entraría sola.
- **Todo lo que no es `/api/v1/tasks`**: registro e inicio de sesión (`/api/v1/auth`), cuenta
  (`/api/v1/account`), `/health` y la documentación (`/api`).

Si alguna de ellas necesita un compromiso, tendrá su propio objetivo y su propio presupuesto.

## Cómo se mide

Con el tramo de servidor (`kind=server`) que `@adonisjs/otel` crea por cada petición:

| Dato | Atributo |
|---|---|
| Ruta | `http.route` (el patrón, `/api/v1/tasks/:id`, no la URL concreta) |
| Código | `http.response.status_code` |
| Duración | la del tramo: el tiempo en el servidor, sin la red hasta el navegador |

En Grafana (Explore → Tempo → TraceQL), peticiones válidas:

```
{ resource.service.name="flowsync-api" && kind=server && span.http.route=~"/api/v1/tasks(/.*)?" }
```

Peticiones malas, las que gastan presupuesto:

```
{ resource.service.name="flowsync-api" && kind=server && span.http.route=~"/api/v1/tasks(/.*)?" && (span.http.response.status_code>=500 || duration>=500ms) }
```

La búsqueda devuelve un número limitado de trazas: hay que subir el límite para contar con ella.

### Lo que falta para medirlo de verdad

Hoy el objetivo está **definido, pero no se puede evaluar**:

- Producción no exporta trazas: no tiene `OTEL_EXPORTER_OTLP_ENDPOINT`.
- El servicio `observability` es local y sin volumen, así que no conserva 28 días de datos.
- Si el proceso está caído no hay tramo, y esas peticiones no aparecen como malas.
- Si algún día se muestrean las trazas, contarlas dejará de dar el total de peticiones.
