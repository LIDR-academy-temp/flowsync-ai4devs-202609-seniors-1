# SLO de la API de tareas de FlowSync

Objetivo de nivel de servicio de las rutas de `/api/v1/tasks` del servicio `flowsync-api`. Se mide con las trazas que exporta `@adonisjs/otel` (módulo 14).

## 1. Alcance

Entran las diez operaciones que la API declara hoy bajo `/api/v1/tasks` (`node ace list:routes`). Todas requieren autenticación.

| Método | `http.route` | Operación |
|---|---|---|
| GET | `/api/v1/tasks` | Listar tareas |
| POST | `/api/v1/tasks` | Crear tarea |
| GET | `/api/v1/tasks/trash` | Listar la papelera |
| GET | `/api/v1/tasks/:id` | Ver una tarea |
| DELETE | `/api/v1/tasks/:id` | Borrar (mandar a la papelera) |
| POST | `/api/v1/tasks/:id/restore` | Restaurar desde la papelera |
| PATCH | `/api/v1/tasks/:id/status` | Cambiar el estado |
| PUT | `/api/v1/tasks/:id/due-date` | Cambiar la fecha de vencimiento |
| GET | `/api/v1/tasks/:id/comments` | Listar comentarios |
| POST | `/api/v1/tasks/:id/comments` | Comentar |

Una operación nueva bajo `/api/v1/tasks` entra en el alcance por defecto, salvo que la sección 6 la excluya.

## 2. Indicador (SLI)

```
         peticiones del alcance con código HTTP < 500 y duración < 500 ms
SLI  =  ─────────────────────────────────────────────────────────────────
                  todas las peticiones del alcance en la ventana
```

- **Numerador:** peticiones del alcance cuyo código de respuesta es **estrictamente menor que 500** y cuya duración es **estrictamente inferior a 500 ms**. Las dos condiciones a la vez.
- **Denominador:** todas las peticiones del alcance en la ventana de observación, buenas o malas.

Un 4xx (validación, 401, 404 de una tarea que no existe) cuenta como bueno si es rápido: es una respuesta correcta del servicio a una petición incorrecta.

### Cómo se mide con la instrumentación instalada

Se verificó en el código de los paquetes instalados (`@adonisjs/otel` 2.0.0, `@opentelemetry/instrumentation-http` 0.301.2, que solo emite la convención semántica estable), no en trazas reales:

| Dato | Dónde está | Quién lo pone |
|---|---|---|
| Una petición | el span de **kind `SERVER`** con `service.name = flowsync-api` | `instrumentation-http`, uno por petición entrante |
| Ruta | atributo `http.route`, con el patrón de AdonisJS (`/api/v1/tasks/:id`, no el id concreto) | `otel_middleware` de `@adonisjs/otel`, también en el nombre del span (`PATCH /api/v1/tasks/:id/status`) |
| Método | `http.request.method` | `instrumentation-http` |
| Código HTTP | `http.response.status_code` | `instrumentation-http` al cerrar la respuesta, y también `otel_middleware` |
| Duración | `end time − start time` del span `SERVER`. No es un atributo | `instrumentation-http`: desde que llega la petición hasta que termina la respuesta |

Reglas de recuento:

- **Una petición, una vez.** Solo se cuentan spans `SERVER`. Las consultas a la base y los spans internos cuelgan de él en la misma traza y no se cuentan. Agrupar por `Trace ID` daría lo mismo, porque cada petición abre su propia traza.
- **Alcance por `http.route`, no por `url.path`.** Pertenece al alcance el span cuyo par (`http.request.method`, `http.route`) está en la tabla de la sección 1. Así entra `/api/v1/tasks/42` y queda fuera `/api/v1/tasksfoo`.
- **Sin código, es mala.** Si la conexión se corta y el span no tiene `http.response.status_code`, la petición cuenta en el denominador y no en el numerador.
- **Quedan fuera solas:** las peticiones `OPTIONS` de CORS, que responde `cors_middleware` antes del router y por eso no llevan `http.route`, y los caminos que no casan con ninguna ruta (404 del router).

Consulta orientativa en Tempo (TraceQL; no se ha ejecutado contra datos reales y sirve para buscar, no es la alerta):

```
{ resource.service.name = "flowsync-api" && kind = server
  && span.http.route =~ "/api/v1/tasks(/.*)?"
  && span.http.response.status_code < 500 && duration < 500ms }
```

Supuesto: hoy se muestrea el 100 % de las peticiones (el SDK usa su muestreador por defecto). Si se introduce muestreo, contar spans deja de ser contar peticiones y el SLI tendrá que salir de una métrica.

## 3. Objetivo (SLO)

**SLI ≥ 99 % en una ventana móvil de 28 días.** Se evalúa en cada momento sobre los 28 días anteriores, no por mes natural. 28 días son cuatro semanas exactas, con los mismos días laborables y de fin de semana en cada ventana.

## 4. Presupuesto de error

```
presupuesto (%)          = 100 % − 99 %     = 1 % de las peticiones del alcance
presupuesto (peticiones) = 1 % × volumen de la ventana
```

| Volumen | Peticiones en 28 días | Presupuesto |
|---|---|---|
| **Supuesto** (en vigor hasta tener datos) | 20.000 | 20.000 × 0,01 = **200 peticiones malas** |
| **Real** (pendiente) | el denominador medido en los últimos 28 días | 1 % de ese denominador |

Con el volumen supuesto, al menos 19.800 de las 20.000 peticiones deben cumplir el indicador. 20.000 es una hipótesis de trabajo, no una medida. En cuanto haya 28 días de tráfico real se sustituye por el denominador observado y el presupuesto se recalcula. El objetivo del 99 % no cambia.

## 5. Alerta (única)

**«Más del 1 % de las operaciones sobre tareas están fallando o tardando 500 ms o más: a este ritmo, el presupuesto de error de 28 días se agota antes de que termine la ventana.»**

Se basa en la **tasa de consumo** del presupuesto:

```
tasa de consumo = (malas / total en el periodo) ÷ (1 − 0,99)
```

Una tasa de 1 gasta exactamente el presupuesto en 28 días. Por encima de 1 se agota antes: con una tasa de 2, en 14 días.

**Condición:** tasa de consumo **> 1 en las últimas 24 h y también en la última hora**, con al menos 100 peticiones del alcance en esas 24 h.

- Las 24 h evitan que avise un pico aislado. Con el volumen supuesto (unas 714 peticiones al día) hacen falta unas 8 peticiones malas en un día.
- La última hora confirma que el problema sigue ocurriendo, para que la alerta se apague sola cuando se resuelve.
- El mínimo de peticiones evita que, con poco tráfico, una sola petición mala dispare la alerta.

La alerta describe lo que percibe quien usa FlowSync: operaciones sobre tareas que fallan o van lentas. No hay otras alertas en este SLO: ni por CPU, ni por memoria, ni por errores de PostgreSQL, ni por contenedores caídos. Esas son causas, y si afectan a los usuarios ya aparecen en este indicador.

## 6. Exclusiones

- **Búsqueda de tareas por parecido.** Depende de un proveedor externo cuya latencia y disponibilidad no controla FlowSync, así que necesita **su propio SLO y su propio presupuesto de error**. **En esta rama todavía no existe:** no hay ruta, ni dependencia, ni especificación. La exclusión es conceptual. Cuando se añada, su ruta se incorporará aquí por su `http.route` y saldrá del denominador de este SLO, aunque cuelgue de `/api/v1/tasks`.
- **El resto de la API**, que no pertenece a `/api/v1/tasks`: el registro (`POST /api/v1/auth/signup`), el inicio de sesión (`POST /api/v1/auth/login`), `GET /api/v1/account/profile`, `POST /api/v1/account/logout`, `GET /health`, `GET /` y la documentación OpenAPI (`/api`, `/api.json`, `/api.yaml`). Si hace falta medirlas, cada una necesitará su propio objetivo y presupuesto.

## 7. Limitaciones conocidas de la medición

- **Consultas a la base, solo vistas desde el cliente.** `@adonisjs/otel` 2.0.0 desactiva `@opentelemetry/instrumentation-pg`, pero `@opentelemetry/instrumentation-knex` sí está activa: cada consulta de Lucid aparece como un span `CLIENT` (por ejemplo, `insert flowsync.auth_access_tokens`). Ese span mide desde que se lanza la consulta hasta que llega el resultado, así que no separa la espera de conexión, la red y la ejecución en PostgreSQL. El trabajo que no es una consulta (por ejemplo, verificar la contraseña) no tiene span propio. El SLI no depende de nada de esto, porque mide el span `SERVER` entero.
- **Datos personales en las trazas.** El middleware de `@adonisjs/otel` llama a `setUser` con el `id`, el `email` y el `role` de la persona autenticada y los guarda en el span `SERVER`. Con el destino local (`observability`, solo en loopback) no salen de la máquina; antes de enviar trazas a un servicio externo hay que desactivarlo (`userContext`) o quitar el correo.
