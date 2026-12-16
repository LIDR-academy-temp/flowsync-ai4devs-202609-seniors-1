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

## Alerta

Una sola, y sobre el propio indicador: salta cuando demasiadas personas reciben un error o esperan de
más, sea cual sea la causa. CPU, memoria o conexiones a la base sirven para investigar, no para avisar.

**Presupuesto de tareas agotándose antes de tiempo.** Salta cuando se cumplen las dos condiciones:

| Ventana | Condición | Para qué |
|---|---|---|
| Últimos **3 días** | ritmo de consumo > 1 | el problema es sostenido, no un pico suelto |
| Últimas **6 horas** | ritmo de consumo > 1 | el problema sigue pasando; al arreglarlo, la alerta se apaga |

```
                      peticiones malas / peticiones válidas
ritmo de consumo  =  ───────────────────────────────────────
                                     0,01
```

Un ritmo de 1 gasta las 200 peticiones justo en 28 días. **Por encima de 1, si nada cambia, el
presupuesto se agota antes de que termine la ventana**: en 28 ÷ ritmo días. Superarlo equivale a que
falle más del 1 % de las peticiones.

Con 20.000 peticiones repartidas por igual, 3 días son unas 2.143, así que salta con **22 malas** (un
11 % del presupuesto) si además hay al menos 2 malas en las últimas 6 horas (unas 179 peticiones):

| Falla | Ritmo | El presupuesto duraría | La alerta salta a |
|---|---|---|---|
| el 1 % | 1 | 28 días | no salta |
| el 2 % | 2 | 14 días | las 36 horas |
| el 10 % | 10 | 2,8 días | unas 7 horas |
| el 100 % | 100 | 6,7 horas | unos 45 minutos |

Los tiempos suponen que antes no había fallos. Con un volumen mucho menor que el supuesto, dos o tres
peticiones malas bastan para superar el 1 %: al sustituir los 20.000 hay que revisar también la alerta.

**Al recibirla:** abrir las peticiones malas con la consulta de [Cómo se mide](#cómo-se-mide), ver si
son errores o lentitud y en qué ruta, y buscar en esas trazas el tramo que falla o que tarda.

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

Para la alerta, cada consulta se convierte en un recuento añadiendo `| count_over_time()` al final. Se
lanzan las dos, válidas y malas, sobre 3 días y sobre 6 horas, y se dividen. Sin peticiones malas el
recuento vuelve vacío, y hay que leerlo como 0.

## Cómo configurar la alerta en Grafana

Pasos para el servicio local `observability`. Probados con `grafana/otel-lgtm:0.43.0`, creando la regla
por la API: el nombre de algún botón puede variar.

### 1. Permitir consultas de 3 días en Tempo

Tempo rechaza por defecto los recuentos de más de 24 horas. Desde la raíz del repositorio:

```bash
mkdir -p observability
docker compose exec -T observability cat /otel-lgtm/tempo-config.yaml > observability/tempo-config.yaml
```

En ese archivo, dentro del bloque `query_frontend` que ya existe:

```yaml
query_frontend:
  metrics:
    max_duration: 168h
```

Y en el servicio `observability` de `compose.yaml`:

```yaml
    volumes:
      - ./observability/tempo-config.yaml:/otel-lgtm/tempo-config.yaml:ro
```

Se aplica con `docker compose up -d observability`, que recrea el contenedor y **borra las trazas que
hubiera**.

### 2. Crear la regla

En **Alerting → Alert rules → New alert rule**, con **Advanced options** activado, cuatro consultas a la
fuente **Tempo**, pestaña **TraceQL** y tipo de métrica **Instant**:

| Consulta | Qué cuenta | Rango |
|---|---|---|
| `A` | válidas | `now-3d` a `now` |
| `B` | malas | `now-3d` a `now` |
| `C` | válidas | `now-6h` a `now` |
| `D` | malas | `now-6h` a `now` |

Válidas (`A` y `C`):

```
{ resource.service.name="flowsync-api" && kind=server && span.http.route=~"/api/v1/tasks(/.*)?" } | count_over_time()
```

Malas (`B` y `D`):

```
{ resource.service.name="flowsync-api" && kind=server && span.http.route=~"/api/v1/tasks(/.*)?" && (span.http.response.status_code>=500 || duration>=500ms) } | count_over_time()
```

### 3. Añadir las expresiones

1. Cuatro **Reduce**, con función **Last** y modo **Drop non-numeric**: `RA` sobre `A`, `RB` sobre `B`,
   `RC` sobre `C` y `RD` sobre `D`. Sin ellas la regla da error, porque Grafana no alerta sobre series.
2. Una **Math**, marcada como **alert condition**:

```
($RB / $RA / 0.01 > 1) && ($RD / $RC / 0.01 > 1)
```

### 4. Evaluación y aviso

| Ajuste | Valor | Por qué |
|---|---|---|
| Evaluación | cada 5 minutos, *pending period* 0 | las dos ventanas ya filtran los picos |
| No data | **Normal** | sin peticiones malas, `B` y `D` vuelven vacías |
| Error | **Error** | para enterarse de que la consulta falla |
| Contact point | un webhook, por ejemplo | el correo necesita un servidor SMTP configurado |

### 5. Comprobar que salta

Cambiar temporalmente `500ms` por `5ms` en `B` y `D`, usar la aplicación y esperar a la siguiente
evaluación: la regla debe pasar a **Firing**. Después, **restaurar `500ms`**.

### A tener en cuenta

- **No valen las métricas `traces_spanmetrics_*` de Prometheus.** Clasifican por el estado del tramo, y
  aquí los `401` salen como error, cuando este SLO los cuenta como buenos.
- La regla y las trazas se pierden al borrar el contenedor, también con `make db-down`: no hay volumen.
- En local salta enseguida: con 50 peticiones, una sola lenta ya es el 2 %.

## Lo que falta para medirlo de verdad

Hoy el objetivo está **definido, pero no se puede evaluar**:

- Producción no exporta trazas: no tiene `OTEL_EXPORTER_OTLP_ENDPOINT`.
- El servicio `observability` es local y sin volumen, así que no conserva 28 días de datos.
- La alerta no está dada de alta en ninguna herramienta: no avisa a nadie. Los pasos
  están en [Cómo configurar la alerta en Grafana](#cómo-configurar-la-alerta-en-grafana).
- Si el proceso está caído no hay tramo: esas peticiones no aparecen como malas **y la alerta no salta**.
- Si algún día se muestrean las trazas, contarlas dejará de dar el total de peticiones.
