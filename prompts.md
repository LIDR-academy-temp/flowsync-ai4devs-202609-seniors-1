# Prompts

Aquí van **todos los prompts que lanzaste** para hacer el ejercicio, en el orden en que los
lanzaste, con el modelo y la herramienta de cada uno.

Esto no es papeleo. Lo que se revisa es **cómo pediste las cosas**, no solo lo que salió: un
resultado flojo con un prompt bueno y un resultado flojo con un prompt vago necesitan feedback
distinto, y sin este archivo no se distinguen.

## Cómo rellenarlo

- Un apartado `## Prompt N` por cada prompt.
- **Pega el prompt tal cual lo lanzaste**, dentro del bloque de código, aunque ocupe diez líneas
  y aunque tenga faltas. No lo reescribas para que quede bien: el que arreglaste mentalmente
  después no es el que lanzaste.
- Incluye también los que **no funcionaron**. Suelen ser los más útiles de leer.
- `Modelo` y `Herramienta` en todos. Si cambiaste de una a otra a mitad, se nota aquí.

Borra el ejemplo de abajo cuando escribas el primero.

---

## Prompt 1

**Modelo:** Opus 1M xHigh
**Herramienta:** Claude Code

```
# 1. CONTEXTO / ROLE
Actúas como ingeniero de plataforma/backend sénior con experiencia en Docker Compose y PostgreSQL. Trabajas sobre un proyecto que hoy usa SQLite y que debe pasar a PostgreSQL 17 con pgvector, ejecutándose en Docker. Se necesitan dos bases separadas: una para desarrollo y otra para pruebas. Trabaja de forma autónoma sobre el repositorio. Antes de modificar nada, inspecciona la estructura: framework, herramienta de migraciones, configuración de base de datos, Makefile y suite de pruebas.

# 2. OBJETIVO / TAREA
Migrar el proyecto de SQLite a PostgreSQL en Docker, con:
- Un `compose.yaml` con dos servicios: `db` (desarrollo) y `db-test` (pruebas).
- La suite de pruebas conectada a `db-test` mediante su propio archivo de entorno, que el framework carga solo en ese entorno.
- Atajos en el `Makefile` para: arrancar las bases, detenerlas, ejecutar las migraciones en ambas y lanzar las pruebas.

# 3. CRITERIOS DE ÉXITO EXPLÍCITOS
Da la tarea por terminada solo si compruebas cada punto con un comando y muestras su salida:
1. `compose.yaml` define exactamente los servicios `db` y `db-test`, ambos con la imagen `pgvector/pgvector:pg17`.
2. `db` publica el puerto **54410** y `db-test` el **54411** (host → 5432 del contenedor).
3. `db-test` no tiene volumen persistente: sus datos van en memoria (p. ej. `tmpfs` en el directorio de datos). `db` conserva su volumen nombrado.
4. Ambos servicios tienen `healthcheck` (p. ej. `pg_isready`) con intervalo, timeout, reintentos y `start_period` razonables. El arranque espera a que las dos bases acepten conexiones (p. ej. `docker compose up -d --wait`).
5. `compose.yaml` no contiene la clave `version:` y `docker compose config` no emite avisos.
6. Las pruebas leen su conexión de un archivo de entorno propio, que el framework carga solo en el entorno de pruebas. Debe apuntar a `db-test` (puerto 54411), nunca a `db`.
7. El `Makefile` incluye atajos (con `.PHONY`) para arrancar, detener, migrar en ambas bases y lanzar las pruebas. `make migrate` aplica las migraciones a dev (54410) y a test (54411).
8. Flujo end-to-end verificado desde cero: levantar, esperar a `healthy`, migrar en ambas, ejecutar pruebas en verde.
9. Persistencia verificada: tras reiniciar `db-test`, sus datos han desaparecido; tras reiniciar `db`, se conservan.
10. `git diff` sobre el directorio de migraciones existentes no muestra ningún cambio.

# 4. RESTRICCIONES / ANTIPATTERNS
- **Migraciones existentes intactas.** No las edites, renombres ni borres. Si crees que alguna hay que modificar (p. ej. sintaxis exclusiva de SQLite como `AUTOINCREMENT` o tipos no compatibles), **detente en ese punto** y regístralo como hallazgo con: archivo, línea, motivo y cambio propuesto. No lo apliques.
- No uses el puerto 5432 ni etiquetas flotantes (`latest`). La imagen es `pgvector/pgvector:pg17`.
- No incluyas `version:` en `compose.yaml`.
- No añadas volumen a `db-test`. No compartas volumen ni datos entre `db` y `db-test`.
- No arranques las pruebas sin que ambos servicios estén `healthy`. No sustituyas la comprobación de salud por `sleep` fijos.
- No apuntes las pruebas a la base de desarrollo, ni mezcles las URLs de conexión de ambos entornos.
- No pongas credenciales reales en archivos versionados. Usa valores locales de desarrollo y, si procede, añade el archivo de entorno a `.gitignore` y ofrece un `.env.example`.
- No amplíes el alcance: no refactorices código de la aplicación ni cambies de ORM o herramienta de migraciones salvo lo estrictamente necesario para conectar a PostgreSQL.
- Si una comprobación falla, corrige la causa y vuelve a ejecutar la verificación. No declares éxito sin evidencia.

# 5. RECURSOS
- Imagen: `pgvector/pgvector:pg17` (PostgreSQL 17 + extensión pgvector).
- Archivos: `compose.yaml` (nuevo), `Makefile`, archivo de entorno de pruebas, configuración de base de datos del proyecto, directorio de migraciones (solo lectura).
- Herramientas: Docker y Docker Compose, `make`, `git`, la herramienta de migraciones y el runner de pruebas del propio proyecto.
- Puertos: 54410 (desarrollo), 54411 (pruebas).

# 6. CLARIFICACIÓN
Resuelve primero lo que puedas leyendo el repositorio. Pregunta solo si, tras inspeccionar, sigue ambiguo:
- ¿Qué framework y herramienta de migraciones usa el proyecto, y cómo se llama su archivo de entorno de pruebas (`.env.test` u otro)?
- ¿Hay un `Makefile` previo cuyos objetivos deba respetar?
- ¿Qué nombres de base, usuario y contraseña locales prefieres?

Si no hay respuesta, asume valores locales sencillos (p. ej. `app_dev` / `app_test`), indica qué asumiste y continúa.
Entrega al final un resumen con: archivos creados o modificados, salida de las verificaciones y, aparte, la lista de **hallazgos** (si no hay, indícalo).
```

**Qué salió:** (opcional, una línea) funcionó a la primera / tuve que insistir / me inventó una ruta que no existe.

```
La migración a PostgreSQL está hecha y los 10 criterios pasan, pero **rompe la detección de tareas vencidas** y las 23 pruebas no lo ven (hallazgo H1). Quedó en el commit `aaaa743`, en `motor-cgll`.

## Archivos

| Archivo | Cambio |
|---|---|
| `compose.yaml` (nuevo) | `db` y `db-test`, con healthchecks y puertos solo en `127.0.0.1` |
| `backend/config/database.ts`, `backend/start/env.ts` | Conexión `pg` por variables `DB_*` |
| `backend/.env.test`, `backend/.env.example` | Conexión de pruebas y de desarrollo |
| `backend/package.json` y su lockfile | Entra `pg`, sale `better-sqlite3` |
| `Makefile` | `db-up`, `db-down`, `migrate` y `test`; `start` levanta las bases y `setup` completa los `DB_*` que falten |
| `CLAUDE.md` | Comandos y notas de la base de pruebas al día |

## Verificaciones

El recorrido desde cero y las pruebas de persistencia se hicieron en un proyecto Compose aislado (`flowsync-e2e`), ya borrado. Después se levantó, migró y probó el proyecto real.

| # | Comprobación | Salida |
|---|---|---|
| 1 | `docker compose config --services` / `--images` | `db`, `db-test`; `pgvector/pgvector:pg17` en ambos |
| 2 | `docker compose ps` | `127.0.0.1:54410->5432`, `127.0.0.1:54411->5432` |
| 3 | `docker inspect` y `df` | `db`: volumen `…_pg-dev-data`; `db-test`: sin montajes de volumen, `tmpfs` |
| 4 | `make db-up` (`up -d --wait`) | Ambos `Healthy` en 7 s; intervalo 2 s, timeout 3 s, 30 reintentos, `start_period` 10 s |
| 5 | `docker compose config` y `grep '^version'` | 0 bytes de avisos; sin clave `version:` |
| 6 | `NODE_DEBUG=adonisjs:env` | Prioridad `.env.test.local`, `.env.test`, `.env`; puerto `54411` |
| 6 | `npm test` con `db` parada | `Tests 23 passed (23)` |
| 7 | `make migrate` y consulta a `adonis_schema` | Las 4 migraciones en las dos bases |
| 8 | `make db-up`, `make migrate`, `make test` | `Tests 23 passed (23)`, `exit=0` |
| 9 | Marca en ambas y `docker compose restart` | `db`: `sigo aqui`; `db-test`: `relation "marca" does not exist`, 0 tablas |
| 10 | `git diff` sobre las migraciones | 0 líneas |

También pasan `typecheck` (tras quitar un import sin usar), `lint` y `openapi:check`. `database/schema.ts` no cambió.

## Hallazgos

Ninguna migración necesita cambios. H1 y H2 se reprodujeron con una prueba temporal contra `db-test`, borrada después. No se corrigieron porque exceden lo necesario para conectar.

### H1. Las tareas vencidas dejan de verse como vencidas (grave)

- **Dónde:** `backend/app/models/task.ts:55`, la comparación `this.dueDate < referenceDay` de `isOverdueOn`.
- **Causa:** `pg` devuelve las columnas `date` como `Date`, aunque `schema_rules.ts` las declare `string`. Comparar `Date` con texto da siempre `false`.
- **Medido** con fecha `2020-01-15` y hoy `2026-11-28`:

  | Petición | `dueDate` | `isOverdue` |
  |---|---|---|
  | `PUT /tasks/:id/due-date` | `2020-01-15` | `true` |
  | `GET /tasks/:id` | `2020-01-15T00:00:00.000Z` | `false` |

- **Efecto:** además cambia el formato que entrega la API.
- **Cambio propuesto:** `pg.types.setTypeParser(1082, (v) => v)` en `config/database.ts`, con una prueba que relea una tarea vencida.

### H2. Un id inválido da 500

- **Medido:** `GET /tasks/abc` y `GET /tasks/99999999999` fallan con un error de PostgreSQL que incluye la consulta SQL en el mensaje.
- **Sin probar:** los otros dos endpoints con `:id`, que usan la misma búsqueda.
- **Cambio propuesto:** validar que el id sea un entero dentro de rango y responder 404.

## Qué se asumió y qué queda

- **Credenciales:** usuario y contraseña `flowsync`, con las bases `flowsync` y `flowsync_test`, en vez de `app_dev` / `app_test`. Es lo que ya traía `backend/.env`, que no se modificó.
- **Intento anterior:** los contenedores parados se recrearon. Su volumen `flowsync-ai4devs_db-data` sigue intacto y sin usar.
- **Datos de SQLite:** no se copiaron. `backend/tmp/db.sqlite3` sigue ahí, con 1 usuario, 1 token y 1 tarea.
- **Pruebas:** usar `make test`. `npm test` a secas no levanta ni migra las bases, y respeta cualquier `DB_*` exportada en la shell.
- **Sin actualizar:** `docs/architecture.md`, un comentario en `signup.spec.ts` y `make clean` siguen hablando de SQLite. `backend/.env` menciona `make db-readonly`, que no existe en este `Makefile`.
- **Estado al cerrar la migración:** las dos bases quedaron levantadas; `make db-down` las para.
- **Entrega:** no se tocó `HALLAZGOS.md` ni se incluyó `prompts.md` en el commit. No se hizo push ni se abrió el PR, porque la parte B del ejercicio sigue pendiente.
```