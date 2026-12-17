# Prompts

## Prompt 1

**Modelo:** Claude Sonnet 5.5
**Herramienta:** Claude Code

```text
Resuelve la Parte A del ejercicio del Módulo 14: instrumenta el backend de FlowSync con OpenTelemetry y prepara el destino local de observabilidad.

Haz únicamente los cambios de instrumentación y configuración necesarios:

1. Desde backend/, instala el paquete oficial con el comando del framework:
   node ace add @adonisjs/otel
   No uses npm install para instalarlo y no sustituyas el instalador por configuración manual.

2. Añade a compose.yaml un servicio llamado exactamente observability, con la imagen grafana/otel-lgtm, publicando:
   - 3000 para la interfaz de Grafana.
   - 4317 para OTLP gRPC.
   - 4318 para OTLP HTTP.
   Debe poder levantarse solo con:
   docker compose up -d observability

3. Asegúrate de que backend/bin/server.ts tiene import '../otel.js' como primera línea. Si el instalador la coloca en otro sitio, corrígelo para que quede la primera; no añadas ninguna otra importación antes.

4. El instalador añade APP_NAME, APP_VERSION y APP_ENV a la validación de entorno. Comprueba que las tres variables existen en backend/.env, backend/.env.example y backend/.env.test, con valores coherentes para cada entorno. APP_NAME debe ser flowsync-api en los tres.

5. Configura en backend/.env:
   OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318
   Usa el puerto 4318 de OTLP/HTTP, no el 4317 de gRPC.

Restricciones:
- No uses la skill backend-feature: esto es instrumentación y configuración, no una funcionalidad nueva de la API.
- No toques el frontend.
- No modifiques CI, no conectes ningún agente al destino y no escribas subagentes auditores.
- No hagas commit, git push ni abras un pull request.
- No arregles a mano una instrumentación que no funcione: si algo falla, diagnostica la causa y explícame qué has comprobado.
- No incluyas backend/.env en ningún commit.

Verificación:
- Revisa el diff y confirma que no hay cambios en frontend/.
- Desde backend/, ejecuta npm run typecheck, npm run lint y npm test.
- Enséñame la salida entera de node ace add y de esas tres verificaciones, sin resumirla ni quedarte solo con el final.
- Al terminar, resume los archivos creados o modificados y cualquier incidencia encontrada.
```

**Qué salió:** funcionó la instrumentación; el primer `lint` falló por cuatro detalles de formato del código generado, se corrigieron y después pasaron `typecheck`, `lint` y los 70 tests. Las trazas se verificaron aparte y llegaron a Tempo.

### Respuesta

#### Revisión previa

- Se partió de `upstream/s14/start` en la rama de trabajo `slo-dmartinezn`.
- Antes de instrumentar se ejecutó `make test`: 70 tests superados.
- `observability` se levantó después de instrumentar y quedó `healthy`; Grafana respondió HTTP 200 en el puerto 3000.

#### Qué se hizo

- Se instaló `@adonisjs/otel` con `node ace add @adonisjs/otel`, no con una instalación manual.
- Se crearon `backend/otel.ts` y `backend/config/otel.ts`.
- Se registró el provider en `backend/adonisrc.ts` y el middleware en `backend/start/kernel.ts`.
- `import '../otel.js'` quedó como primera línea de `backend/bin/server.ts`.
- Se añadieron `APP_NAME`, `APP_VERSION` y `APP_ENV` a la validación y a los tres ficheros de entorno. `APP_NAME=flowsync-api` y el endpoint OTLP/HTTP quedó en `backend/.env` como `http://localhost:4318`.
- Se añadió el servicio `observability` a `compose.yaml`, con `grafana/otel-lgtm` y los puertos 3000, 4317 y 4318 publicados solo en loopback.

#### Resultados y verificación de Claude Code

| Comprobación | Resultado |
|---|---|
| `node ace add @adonisjs/otel` | Exit 0; paquete instalado y configuración generada |
| `npm run typecheck` | Exit 0 |
| Primer `npm run lint` | Exit 1; cuatro errores de Prettier en ficheros generados |
| Formato y segundo `npm run lint` | Exit 0 |
| `npm test` | 70 tests superados en 5 s |
| `git diff --stat -- frontend` | Vacío: frontend sin cambios |

Salidas completas guardadas fuera del repositorio:

- `../salidas-m14/claude-node-ace-add.log`
- `../salidas-m14/claude-typecheck.log`
- `../salidas-m14/claude-lint-inicial.log`
- `../salidas-m14/claude-lint-final.log`
- `../salidas-m14/claude-npm-test.log`

#### Verificación posterior de las trazas

Se generaron peticiones reales contra la API: registro de una persona de prueba, creación de dos tareas y cambio de estado de una de ellas. Después se consultó Tempo buscando `service.name = flowsync-api`.

| Evidencia | Resultado |
|---|---|
| Trazas distintas recuperadas de Tempo | 6 |
| Traza más lenta | `POST /api/v1/tasks` |
| Duración total de la más lenta | 126,62 ms |
| Tramo más lento dentro de esa traza | `update flowsync.auth_access_tokens` |
| Duración de ese tramo | 71,31 ms |

La evidencia queda en `../salidas-m14/tempo-search.json` y `../salidas-m14/tempo-traza-mas-lenta-spans.tsv`.

#### Incidencias y estado

- El instalador dejó `adonisjs_app` como nombre inicial; se cambió a `flowsync-api`.
- `.env.test` usa `APP_ENV=development` porque el esquema solo admite `development`, `staging` o `production`.
- `.env` está ignorado por git y no forma parte del cambio.
- No se hizo commit, push ni pull request.
- La Parte B quedó registrada después como Prompt 2.

---

## Prompt 2

**Modelo:** Claude Sonnet 5.5
**Herramienta:** Claude Code

```text
Resuelve la Parte B del ejercicio del Módulo 14: escribe el objetivo de nivel de servicio de la API en docs/slo/api.md.

Crea el directorio docs/slo si no existe y redacta el documento en castellano. No modifiques la instrumentación, el backend, el frontend ni compose.yaml.

El documento debe contener exactamente estos elementos:

1. Alcance e indicador (SLI), escrito como una fracción con numerador y denominador:
   - Aplica a las peticiones de las rutas bajo /api/v1/tasks.
   - El denominador es el total de peticiones a esas rutas.
   - El numerador es el número de esas peticiones que cumplen las dos condiciones a la vez: respuesta con código HTTP menor de 500 y duración menor de 500 ms.
   - Explica que el cálculo usa lo que ya guarda la instrumentación de cada petición: su ruta, su código de respuesta y su duración.
   - Deja claro que una respuesta con código mayor o igual que 500, o una petición que tarda 500 ms o más, queda fuera del numerador.

2. Objetivo (SLO):
   - El 99 % de la fracción definida por el SLI.
   - Ventana móvil de 28 días.
   - Explica la ventana con claridad; no la sustituyas por un mes natural.

3. Presupuesto de error:
   - Calculado en peticiones, no solo en porcentaje.
   - Usa un volumen supuesto de 20.000 peticiones durante la ventana de 28 días.
   - Con un SLO del 99 %, el presupuesto es el 1 % de 20.000: 200 peticiones.
   - Escribe explícitamente que 20.000 es un volumen supuesto para hacer el cálculo, no una medición real, y que debe sustituirse por el volumen real cuando se conozca.
   - Relaciona el presupuesto con las peticiones que no cumplen el SLI, tanto por código como por duración.

4. Una única alerta:
   - Descríbela como un síntoma que nota quien usa el producto, no como una causa interna.
   - La condición es que el ritmo al que se está consumiendo el presupuesto de error lo agotaría antes de que termine la ventana de 28 días.
   - Explica esa condición de forma que se pueda comprobar leyendo el documento.
   - No añadas una segunda alerta ni alertas por causas internas como CPU, memoria o una consulta concreta.

5. Fuera del alcance, dicho explícitamente:
   - La búsqueda de tareas por parecido queda fuera de este SLO porque llama a un proveedor externo.
   - Indica que necesita un objetivo separado con su propio presupuesto de error.

No conviertas el documento en una propuesta genérica de observabilidad: usa los números y las rutas anteriores, sin cambiarlos.

Restricciones de proceso:
- No uses la skill backend-feature.
- No modifiques código, configuración, tests, frontend ni CI.
- No conectes ningún agente al destino ni escribas subagentes auditores.
- No hagas commit, git push ni abras un pull request.

Verificación:
- Enséñame el contenido entero de docs/slo/api.md.
- Ejecuta git diff --check y git diff --stat.
- Comprueba que el único cambio nuevo de esta petición es docs/slo/api.md.
- Enséñame la salida entera de esas comprobaciones y resume cualquier incidencia.
```

**Qué salió:** creó `docs/slo/api.md` con los cuatro elementos y la exclusión; `git diff --check` quedó limpio y no modificó código ni configuración.

### Respuesta

#### Qué se hizo

Se creó `docs/slo/api.md`, en castellano, como único cambio nuevo de esta petición. No se modificaron la instrumentación, el backend, el frontend, `compose.yaml`, los tests ni CI.

#### Comprobación de los requisitos

| Requisito | Cómo quedó |
|---|---|
| SLI como fracción | Numerador de peticiones con HTTP `< 500` **y** duración `< 500 ms`, sobre el total de peticiones a `/api/v1/tasks` |
| Datos del SLI | Se apoya en ruta, código de respuesta y duración que ya guarda OpenTelemetry |
| SLO y ventana | 99 % sobre una ventana móvil de 28 días, distinguiéndola de un mes natural |
| Presupuesto | 1 % de un volumen supuesto de 20.000 peticiones: **200 peticiones** |
| Volumen supuesto | Dice expresamente que no es una medición real y debe sustituirse por el volumen real |
| Alerta | Una sola, por el síntoma de peticiones que fallan o van lentas, cuando el ritmo de consumo agotaría el presupuesto antes de cerrar la ventana |
| Exclusión | La búsqueda de tareas por parecido queda fuera por llamar a un proveedor externo y necesita un objetivo y presupuesto propios |

#### Decisiones de redacción

- El ritmo de consumo de la alerta se evalúa con las peticiones de las últimas 24 horas; el enunciado no fijaba esa ventana.
- Se aclara que los códigos 4xx sí cuentan como peticiones buenas, por ser menores de 500.
- Se aclara que una petición lenta y con error gasta una sola unidad del presupuesto.
- Se incluye un ejemplo numérico con el volumen supuesto: unas 714 peticiones diarias y 14 peticiones malas en un día dan un ritmo aproximado de 2.

#### Verificación y estado

- `git diff --check`: exit 0, sin errores de formato.
- `git status`: el documento aparece como `?? docs/slo/`; al ser nuevo no sale en `git diff --stat` hasta añadirlo al índice.
- El resto del diff corresponde a la Parte A y a los documentos ya escritos; Claude Code no lo modificó en esta petición.
- No se hizo commit, push ni pull request.

---
