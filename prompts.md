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

---

## Prompt 1 — Parte A: la imagen

**Modelo:** Sonnet 5.5 (`claude-sonnet-5-5`)
**Herramienta:** Claude Code

```
Parte A del Módulo 13 (está en el README.md de la raíz). Escribe en una sola pasada:
1. backend/Dockerfile multietapa, con dos etapas:
   - Construcción: Node 24, la misma línea que exige el proyecto; npm ci con todas las dependencias y npm run build, que en AdonisJS deja la aplicación compilada en build/.
   - Final: la imagen base de Node 24 más pequeña posible. Solo build/, y dentro de build/ las dependencias de producción con npm ci --omit=dev, que es como AdonisJS documenta su despliegue. Ni el código fuente, ni las dependencias de desarrollo, ni ningún .env viajan a la imagen final.
   - Corre como usuario sin privilegios, expone el 3333 y arranca con node bin/server.js.
   - Ninguna variable de entorno con valor dentro del Dockerfile: la configuración entra al arrancar el contenedor, no al construir la imagen.
2. backend/.dockerignore que deje fuera node_modules, build, tmp y cualquier .env.
3. Tres atajos en el Makefile de la raíz, con estos nombres y no otros:
   - image: construye la imagen con la etiqueta flowsync-api:local.
   - image-run: la arranca en segundo plano con el nombre de contenedor flowsync-api-local, publicando el puerto IMAGE_PORT (por defecto 3334) sobre el 3333 del contenedor, pasándole backend/.env como fichero de entorno y forzando encima HOST=0.0.0.0, DB_HOST=host.docker.internal y APP_URL=http://localhost:<IMAGE_PORT>; termina con un curl -s a la raíz del puerto publicado.
   - image-stop: para y borra el contenedor.
Restricciones:
- No ejecutes make image, docker run, make image-run ni make image-stop: los corro yo y te traigo la salida.
- No toques nada fuera de esos tres archivos. Nada de .railway/ ni de ci.yml todavía.
- Sigue el estilo del Makefile que ya hay.
- Commitea en la rama actual, pipeline-dmartinezn, sin crear otra.
- Esto es empaquetado, no una funcionalidad del backend: no uses la skill backend-feature.
- No hagas push ni abras pull request.
- Al terminar, enséñame el contenido completo de los tres cambios y dime qué añadiste por tu cuenta que no estuviera en esta lista.
```

**Qué salió:** la imagen se construyó y arrancó a la primera, pero `make image-run` terminó con `Error 52` por una carrera entre Colima y el arranque de Node. Hizo falta una corrección (Prompt 2).

### Respuesta

#### Revisión previa del agente

- Antes de escribir nada cargó **por su cuenta** la skill `builder-security` del plugin de Claude Code instalado en esta máquina (no del repositorio). De ahí sale la decisión de publicar el puerto solo en `127.0.0.1`.
- Leyó el `Makefile`, la Parte A del `README.md`, `backend/package.json` (scripts, dependencias, `engines`) y el listado de `backend/`, y comprobó la rama (`pipeline-dmartinezn`).
- Buscó dependencias nativas (`argon2`, `bcrypt`...) para decidir la imagen base. No hay ninguna.
- No usó la skill `backend-feature`, no hizo push ni abrió PR. Commiteó con la skill `/commit` del repositorio.

#### Qué escribió

Commit `fecb4c2` `chore(backend): Dockerfile multietapa, .dockerignore y atajos image, image-run e image-stop`: 3 archivos, +57 / −1.

| Archivo | Contenido |
|---|---|
| `backend/Dockerfile` | Etapa `build`: `node:24-alpine`, `npm ci`, `COPY . .`, `npm run build`. Etapa `final`: `node:24-alpine`, `/app` propiedad de `node`, `USER node`, `COPY --from=build --chown=node:node /app/build ./`, `npm ci --omit=dev`, `EXPOSE 3333`, `CMD ["node", "bin/server.js"]`. Sin `ENV` ni `ARG`. |
| `backend/.dockerignore` | `node_modules`, `build`, `tmp`, `.env`, `.env.*` |
| `Makefile` | `IMAGE_PORT ?= 3334` y los atajos `image`, `image-run` e `image-stop`, con su `## ...` para `make help` y añadidos a `.PHONY` |

#### Lo que añadió por su cuenta (según su propia respuesta)

| Añadido | Su motivo |
|---|---|
| `-p 127.0.0.1:$(IMAGE_PORT):3333` | Un `-p` sin prefijo publica en todas las interfaces (skill `builder-security`) |
| `--add-host=host.docker.internal:host-gateway` | Sin esa línea, `host.docker.internal` no resuelve en Linux |
| `curl -s --retry 10 --retry-delay 1 --retry-connrefused` | Que el `curl` no corra antes de que Node escuche |
| `echo ""` tras el `curl` | Que la respuesta no quede pegada al prompt |
| `.env.*` en `.dockerignore` | Que tampoco entre `.env.test` |
| `node:24-alpine` en las dos etapas | No hay dependencias nativas |
| `docker rm -f` en `image-stop` | Para y borra en un paso |
| `mkdir /app && chown node:node /app` antes de `USER node` | Que `npm ci --omit=dev` pueda escribir sin privilegios |

#### Resultados (los comandos los corrí yo, no el agente)

| Paso | Comando | Resultado |
|---|---|---|
| 1 | `make image` | ✔ construye |
| 1 | `docker images flowsync-api:local` | ✔ **432 MB** en disco (DISK USAGE), **100 MB** comprimida (CONTENT SIZE) |
| 2 | `docker run --rm flowsync-api:local` | ✔ muere al instante con `EnvValidationException` y **12 variables** (literal abajo) |
| 3 | `make image-run` | ✖ `make: *** [image-run] Error 52` |

Salida literal del paso 2:

```
ℹ EnvValidationException: Validation failed for one or more environment variables

◉ - Missing environment variable "NODE_ENV"
- Missing environment variable "PORT"
- Missing environment variable "HOST"
- Missing environment variable "LOG_LEVEL"
- Missing environment variable "APP_KEY"
- Missing environment variable "APP_URL"
- Missing environment variable "SESSION_DRIVER"
- Missing environment variable "DB_HOST"
- Missing environment variable "DB_PORT"
- Missing environment variable "DB_USER"
- Missing environment variable "DB_PASSWORD"
- Missing environment variable "DB_DATABASE"

 ⁃ at new EnvValidator (node_modules/@adonisjs/env/build/index.js:127:17)
 ⁃ at Env.rules (node_modules/@adonisjs/env/build/index.js:221:10)
 ⁃ at Env.create (node_modules/@adonisjs/env/build/index.js:205:23)
 ⁃ (async file://start/env.js:2:16)
```

#### Diagnóstico del `Error 52`, sin tocar nada

| Comando | Salida |
|---|---|
| `docker ps -a --filter name=flowsync-api-local` | `Up About a minute`, `127.0.0.1:3334->3333/tcp` |
| `docker logs flowsync-api-local` | `"msg":"started HTTP server on 0.0.0.0:3333"` |
| `curl -s http://localhost:3334/` | `{"hello":"world"}`, `exit=0` |

La imagen funciona. El fallo es de la receta: con Colima, el puerto publicado acepta la conexión antes de que Node escuche, `curl` recibe una respuesta vacía (código 52) y `--retry-connrefused` no reintenta ese error.

#### Verificación de la imagen (contenedor arriba)

| Comprobación | Resultado |
|---|---|
| Usuario | ✔ `uid=1000(node) gid=1000(node)` |
| Contenido de `/app` | `.adonisjs`, `ace.js`, `adonisrc.js(.map)`, `app`, `bin`, `commands`, `config`, `database`, `node_modules` (307 entradas), `package.json`, `package-lock.json`, `providers`, `start`, `tests` |
| Algún `.env*` en todo el sistema de ficheros | ✔ ninguno |
| `Config.Env` de la imagen | ✔ solo `PATH`, `NODE_VERSION=24.23.0` y `YARN_VERSION=1.22.22`, que vienen de `node:24-alpine` |
| Llega a la base de desarrollo | ✔ `POST /api/v1/auth/login` con un usuario inventado → `{"errors":[{"message":"Invalid user credentials"}]}` |
| Código fuente `.ts` fuera de `node_modules` | ✔ ninguno |
| `tests/` | ✖ viaja a la imagen: 15 `*.spec.js` compilados y sus `.map` (82 `.map` en total, ninguno con `sourcesContent`) |
| Dependencias de desarrollo | ✖ siguen `typescript@6.0.3`, `@adonisjs/assembler@8.4.0` y `@japa/runner@5.3.0`, transitivas de producción: `@adonisjs/auth` → `@adonisjs/assembler` → `typescript`, y `@japa/api-client` (en `dependencies`) → `@japa/runner`. `eslint` y `prettier` no están. `node_modules` ocupa 115,4 MB |

#### Estado

Imagen válida y arrancable. `make image-run` falla por la carrera del `curl`: se pide una corrección en el Prompt 2.

---

## Prompt 2 — Parte A: corrección de `image-run`

**Modelo:** Sonnet 5.5 (`claude-sonnet-5-5`)
**Herramienta:** Claude Code

```
Corrección de la Parte A, una sola: make image-run falla aunque la imagen funciona.
Salida de make image-run:
1c3f1e908929d302579dc0c72c03d4bed2bbd33ecb946318535f3706e78b7420
make: *** [image-run] Error 52
Justo después, sin tocar nada:
- docker ps -a: flowsync-api-local está Up, con 127.0.0.1:3334->3333/tcp
- docker logs flowsync-api-local: {"level":30,...,"msg":"started HTTP server on 0.0.0.0:3333"}
- curl -s http://localhost:3334/ devuelve {"hello":"world"} con exit=0
Uso Docker con Colima. El curl de la receta llega antes de que la API responda y sale con 52 (respuesta vacía), que las opciones de reintento que pusiste no cubren.
Corrige solo la receta image-run del Makefile para que espere a que la API responda antes de dar el resultado. No cambies nada más: ni el Dockerfile, ni el .dockerignore, ni los otros atajos. No ejecutes make image-run ni docker: lo pruebo yo. Commitea en pipeline-dmartinezn y enséñame el diff.
```

**Qué salió:** lo corrigió a la primera con un bucle de espera. `make image-run` ya termina en `{"hello":"world"}`.

### Respuesta

#### Qué se hizo

Commit `114cc87` `fix(backend): image-run espera a que la API responda antes del curl final`: solo `Makefile`, +8 / −1. Lo comprobó con `make -n image-run` y no ejecutó Docker.

```diff
-	@curl -s --retry 10 --retry-delay 1 --retry-connrefused http://localhost:$(IMAGE_PORT)/
+	@# Espera hasta 30 s a que la API conteste: con el puerto publicado, Docker acepta la
+	@# conexión antes de que Node escuche y el curl sale con 52 (respuesta vacía), un
+	@# error que --retry no reintenta. Si no contesta a tiempo, el curl final falla.
+	@for i in $$(seq 1 30); do \
+		curl -sf -o /dev/null http://localhost:$(IMAGE_PORT)/ && break; \
+		sleep 1; \
+	done
+	@curl -s http://localhost:$(IMAGE_PORT)/
 	@echo ""
```

Cerró la respuesta avisando de que el contenedor seguía levantado. No era cierto: ya lo había borrado con `make image-stop`. El agente no ejecuta Docker y lo supuso.

#### Resultados (los corrí yo)

| Comando | Salida |
|---|---|
| `make image-run` | ✔ `37465cf6...` y `{"hello":"world"}`, sin error |
| `make image-stop` | ✔ `flowsync-api-local` |

#### Estado

Parte A cerrada: imagen de 432 MB en disco / 100 MB comprimida, 12 variables reclamadas al arrancar sin entorno y `make image-run` respondiendo desde dentro del contenedor.

---

## Prompt 3 — Parte B: el pipeline

**Modelo:** Sonnet 5.5 (`claude-sonnet-5-5`)
**Herramienta:** Claude Code

```
Parte B del Módulo 13 (README.md de la raíz). Escribe en una sola pasada .github/workflows/ci.yml y un atajo ci-lint en el Makefile de la raíz.
ci-lint: valida todos los workflows de .github/workflows/ con actionlint sin instalar nada, usando su imagen oficial de Docker rhysd/actionlint:1.7.12, montando la raíz del repositorio y con -color.
ci.yml tiene cinco trabajos. Cada uno responde a una pregunta, y esa pregunta y su límite van en un comentario:
1. test: ¿la suite del backend pasa en una máquina limpia? PostgreSQL como contenedor de servicio con pgvector/pgvector:pg17 publicado en el 54411, que es el que espera backend/.env.test (usuario flowsync, contraseña flowsync, base flowsync_test), esperando a que esté sano. Ejecuta exactamente make test, ni un node ace a mano. Las variables que exige backend/start/env.ts y no están en .env.test van en el env del trabajo, como hace openapi.yml.
2. image: ¿el artefacto se puede fabricar desde cero? make image, sin arrancar el contenedor; ese límite tiene que estar escrito en un comentario.
3. lint-workflows: ¿los propios archivos del pipeline son válidos? make ci-lint.
4. infra-plan: ¿qué cambiaría en la infraestructura si este cambio se fusiona? Solo en pull requests que toquen .railway/**, y solo si el pull request viene del propio repositorio y no de un fork. Con la acción oficial railwayapp/config en su versión v1.2.0, command: plan y el token en el secreto RAILWAY_TOKEN, para que el plan se publique como comentario del pull request.
5. infra-apply: el mismo plan con command: apply, solo cuando el pull request se fusiona.
Reglas para todo el archivo:
- Permisos mínimos declarados por trabajo; nunca write-all.
- Cada acción de terceros fijada a su SHA de commit completo, con la etiqueta de versión en un comentario al lado. Resuelve cada SHA por red, no de memoria, y enséñame el comando que usaste y su salida.
- test, image y lint-workflows en paralelo.
- La ejecución anterior se cancela si llega otro push a la misma rama.
- El recuento de tests se publica en el resumen de la ejecución, no en un echo que se pierde en el registro.
- Sigue el estilo de openapi.yml y revisor.yml.
- Ningún secreto con valor en ningún archivo.
Restricciones:
- No ejecutes make ci-lint: lo corro yo y te traigo la salida.
- No crees .railway/ ni toques nada fuera de ci.yml y del Makefile.
- Esto no es una funcionalidad del backend: no uses la skill backend-feature.
- No hagas push ni abras pull request.
- Commitea en la rama actual, pipeline-dmartinezn.
- Al terminar, enséñame ci.yml completo y el atajo ci-lint, y dime qué añadiste por tu cuenta que no estuviera en esta lista.
```

**Qué salió:** escribió los cinco trabajos y resolvió los SHA por red. Por su cuenta avisó de que el trabajo `test` fallaría en GitHub (`make test` → `db-up` → compose choca con el servicio en el 54411) y, en vez de arreglarlo, me devolvió la decisión. `make ci-lint` salió con 0 aun con ese fallo dentro.

### Respuesta

#### Revisión previa del agente

- Leyó `openapi.yml`, `revisor.yml`, `backend/.env.test`, `backend/start/env.ts`, `backend/.env.example` y `compose.yaml`.
- Resolvió los SHA con `git ls-remote https://github.com/<acción>.git "refs/tags/<tag>" "refs/tags/<tag>^{}"`.
- Descargó el `action.yml` y el `README.md` de `railwayapp/config` en el SHA fijado para ver sus entradas (`command`, `railway-token`...) y los permisos que pide.
- Comprobó que el YAML parsea y que `make -n ci-lint` se expande. No ejecutó actionlint ni Docker.

#### SHA resueltos por red

| Acción | Etiqueta | SHA |
|---|---|---|
| `actions/checkout` | `v7` | `3d3c42e5aac5ba805825da76410c181273ba90b1` |
| `actions/setup-node` | `v7` | `8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce` |
| `railwayapp/config` | `v1.2.0` | `9e17d413dbe219f19d62538d9c06b5dbb5e9abf8` |

Las tres son etiquetas ligeras (sin línea `^{}`), así que el SHA ya es el del commit. Los volví a resolver con el mismo comando, por mi cuenta, y coinciden.

#### Qué escribió

Commit `e584df4` `ci: workflow con cinco trabajos (test, image, lint-workflows, infra-plan, infra-apply) y atajo ci-lint`: `ci.yml` (208 líneas) y `Makefile` (+11 / −1).

| Trabajo | Pregunta | Cómo |
|---|---|---|
| `test` | ¿La suite pasa en una máquina limpia? | Servicio `pgvector/pgvector:pg17` en `54411:5432` con `pg_isready` por TCP; `env` con `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_KEY` de mentira y `APP_URL`; `setup-node` 24, `npm ci` y `make test 2>&1 \| tee test.log` con `shell: bash` (pipefail); recuento en `$GITHUB_STEP_SUMMARY` con `if: always()` |
| `image` | ¿El artefacto se fabrica desde cero? | `make image`; el comentario dice que afirma que se construye, no que arranque |
| `lint-workflows` | ¿Los workflows son válidos? | `make ci-lint` |
| `infra-plan` | ¿Qué cambiaría en la infraestructura? | PR no cerrado y del propio repo; primer paso con `gh api .../pulls/N/files` que mira si toca `.railway/`; `railwayapp/config` con `command: plan` |
| `infra-apply` | ¿Se aplica el plan revisado? | PR cerrado con `merged == true` y del propio repo; mismo filtro; checkout de `merge_commit_sha`; `command: apply` |

A nivel de archivo: `permissions: {}`, `concurrency` `ci-${{ github.ref }}` con `cancel-in-progress`, disparadores `pull_request` (`opened`, `synchronize`, `reopened`, `closed`) y `push` a `main`.

```make
ci-lint: ## Valida los workflows de .github/workflows/ con actionlint (Docker)
	@docker run --rm -v "$(CURDIR):/repo" -w /repo rhysd/actionlint:1.7.12 -color
```

#### Lo que añadió por su cuenta (según su propia respuesta)

| Añadido | Su motivo |
|---|---|
| Evento `closed` y `if: github.event.action != 'closed'` en los tres primeros | `infra-apply` necesita saber cuándo se fusiona |
| `push` a `main` | Como `openapi.yml` |
| Filtro de `.railway/` como primer paso (`gh api`) y no como `paths:` | Un `paths:` de workflow dejaría sin correr a los otros tres trabajos |
| `infra-apply` también comprueba `.railway/` y el origen del PR | Sin eso, cualquier PR fusionado fallaría |
| `pull-requests: write` y `actions: read` en `infra-plan`; `pull-requests: read` y `actions: read` en `infra-apply` | Los pide el README de la acción (comentario y artefacto del plan) |
| `setup-node` 24 con caché y `npm ci` en `test` | `make test` necesita las dependencias |
| `tee`, `shell: bash` y `sed` para quitar colores | Conservar el código de salida y publicar el recuento |
| `timeout-minutes` en todos y `name:` en castellano | Estilo de los workflows existentes |

Consecuencia del filtro por paso: en un PR del propio repositorio que no toca `.railway/`, `infra-plan` sale en verde sin hacer nada, en vez de aparecer como saltado.

#### Lo que detectó y no arregló

> `make test` pasa por `migrate` y luego `db-up`, que hace `docker compose up --wait db db-test`. `db-test` publica el 54411 en `compose.yaml`, y ese puerto ya lo ocupa el contenedor de servicio, así que compose no podrá arrancar. No lo he tocado porque tu encargo fijaba el servicio en el 54411 y `make test` tal cual.

Propuso dos salidas: quitar el servicio y dejar que compose levante las bases, o que CI no pase por `db-up`.

#### Resultados (los corrí yo)

| Comando | Salida |
|---|---|
| `make ci-lint; echo "exit=$?"` | ✔ `exit=0`. Solo las líneas de `docker pull` de `rhysd/actionlint:1.7.12` (primera descarga); ningún hallazgo en `ci.yml`, `openapi.yml`, `revisor.yml` ni `chromatic.yml` |

#### Estado

Workflow válido para actionlint, pero con un trabajo `test` que fallaría en GitHub. actionlint no lo ve porque no sabe qué ejecuta `make test`. Se corrige en el Prompt 4.

---

## Prompt 4 — Parte B: el trabajo `test` sin compose en CI

**Modelo:** Sonnet 5.5 (`claude-sonnet-5-5`)
**Herramienta:** Claude Code

```
Opción 2: que en CI make test no pase por db-up y use solo el contenedor de servicio.
Condiciones:
- El trabajo test sigue ejecutando exactamente make test, y el servicio pgvector/pgvector:pg17 sigue en el 54411.
- En local, make test, make migrate y make db-up hacen lo mismo que ahora.
- Toca solo lo necesario en el Makefile y en ci.yml, y deja escrito en un comentario por qué CI no levanta compose.
- No ejecutes make ci-lint ni Docker: lo corro yo.
- Commitea en pipeline-dmartinezn y enséñame el diff.
```

**Qué salió:** a la primera. Una variable `DB_EXTERNA` hace que `db-up` no toque compose en CI. En local no cambia nada.

### Respuesta

#### Qué se hizo

Commit `f350383` `ci: make test no levanta compose en CI (DB_EXTERNA); usa el servicio de PostgreSQL`. Lo comprobó con `make -n` (con y sin la variable) y no ejecutó Docker.

```diff
# .github/workflows/ci.yml (env del trabajo test)
       APP_URL: http://127.0.0.1:3333
+      # `make test` pasa por `db-up`, que levanta compose (db y db-test). Aquí no
+      # debe: el servicio de arriba ya ocupa el 54411 y compose fallaría al
+      # publicarlo. Con DB_EXTERNA definida, `db-up` no hace nada y `make test`
+      # sigue siendo el mismo comando que en local.
+      DB_EXTERNA: 'true'
# Makefile
+# Con DB_EXTERNA definida (solo lo hace CI) no se toca compose: el pipeline ya trae
+# PostgreSQL como contenedor de servicio en el 54411, y compose intentaría publicar
+# ese mismo puerto y fallaría. En local la variable no existe y nada cambia.
 db-up: ## Levanta las bases de desarrollo (54410) y de pruebas (54411)
-	@echo "🐘 Levantando PostgreSQL (db y db-test)..."
-	@docker compose up -d --wait db db-test
+	@if [ -n "$(DB_EXTERNA)" ]; then \
+		echo "🐘 DB_EXTERNA definida: no se levanta compose, la base de pruebas la pone el entorno."; \
+	else \
+		echo "🐘 Levantando PostgreSQL (db y db-test)..."; \
+		docker compose up -d --wait db db-test; \
+	fi
```

Además explicó que, como el trabajo lleva `NODE_ENV: test`, el paso de `migrate` que migra "la de desarrollo" también apunta a la base del servicio. Es idempotente y no estorba.

#### Resultados (los corrí yo)

| Comprobación | Comando | Salida |
|---|---|---|
| Linter | `make ci-lint; echo "exit=$?"` | ✔ `exit=0`, en silencio |
| Local sin cambios | `make test` | ✔ `🐘 Levantando PostgreSQL (db y db-test)...` y `Tests  69 passed (69)` |
| Simulación del trabajo `test` de CI | `docker compose stop db-test`, un `pgvector/pgvector:pg17` suelto en el `54411` y `DB_EXTERNA=true NODE_ENV=test make test` | ✔ `🐘 DB_EXTERNA definida: no se levanta compose...` y `Tests  69 passed (69)` |
| Vuelta al estado local | `docker stop ci-postgres` y `make db-up` | ✔ `db` y `db-test` `Healthy` |

#### Estado

Parte B cerrada: `make ci-lint` en silencio con código 0, y el camino de CI del trabajo `test` probado en local con un PostgreSQL suelto en el 54411. Lo que no se ha visto es el workflow corriendo en GitHub.

---

## Prompt 5 — Parte C: las tres líneas

**Modelo:** Sonnet 5.5 (`claude-sonnet-5-5`)
**Herramienta:** Claude Code

```
Parte C del Módulo 13 (README.md de la raíz). Reescribe HALLAZGOS.md: la plantilla que trae es de otro módulo. Deja tres apartados con las tres preguntas de este módulo y una sola línea por punto, con lo que medí, no con lo que supones:
1. Cuánto pesa la imagen y qué tuvo que escribir el Dockerfile que mi máquina daba por hecho.
2. Qué reclamó el contenedor al arrancar sin variables: la lista literal, cuántas son, y cuáles son secreto (su conocimiento da acceso) y cuáles configuración.
3. Qué NO comprueba el pipeline: una lista corta y concreta de lo que ninguno de los cinco trabajos de ci.yml afirma.
Lo que medí (los comandos los corrí yo):
- docker images flowsync-api:local: DISK USAGE 432MB, CONTENT SIZE 100MB. Dentro, /app ocupa 116,5 MB y /app/node_modules 115,4 MB.
- Mi Mac tiene Node v25.9.0; la imagen lleva NODE_VERSION=24.23.0.
- En la imagen final están /app/tests (los *.spec.js compilados) y, pese a npm ci --omit=dev, typescript, @adonisjs/assembler y @japa/runner, que llegan como dependencias de @adonisjs/auth y de @japa/api-client. eslint y prettier no están. No hay ningún .env ni ningún .ts.
- docker run --rm flowsync-api:local, sin variables, dijo literalmente:
ℹ EnvValidationException: Validation failed for one or more environment variables
◉ - Missing environment variable "NODE_ENV"
- Missing environment variable "PORT"
- Missing environment variable "HOST"
- Missing environment variable "LOG_LEVEL"
- Missing environment variable "APP_KEY"
- Missing environment variable "APP_URL"
- Missing environment variable "SESSION_DRIVER"
- Missing environment variable "DB_HOST"
- Missing environment variable "DB_PORT"
- Missing environment variable "DB_USER"
- Missing environment variable "DB_PASSWORD"
- Missing environment variable "DB_DATABASE"
- backend/.env tiene 14 variables: esas 12 más TZ y DB_RO_PASSWORD.
- make image-run respondió {"hello":"world"} después de la corrección del bucle de espera, y un POST /api/v1/auth/login con un usuario inventado devolvió "Invalid user credentials": el contenedor llegó a la base de desarrollo.
- make ci-lint salió con exit=0 tanto con el conflicto entre make test y compose en el 54411 dentro de ci.yml como después de arreglarlo.
- La simulación local del trabajo test (un PostgreSQL suelto en el 54411 y DB_EXTERNA=true NODE_ENV=test make test) dio 69 passed (69). ci.yml todavía no ha corrido en GitHub.
Restricciones:
- Toca solo HALLAZGOS.md.
- No ejecutes Docker ni make.
- Commitea en pipeline-dmartinezn, sin push ni pull request.
- Enséñame el archivo completo.
```

**Qué salió:** a la primera. Tres apartados con una línea larga cada uno, todo sacado de las mediciones del prompt, más tres puntos del apartado 3 que añadió por su cuenta.

### Respuesta

#### Qué se hizo

Leyó el `HALLAZGOS.md` de la plantilla y la Parte C del `README.md`, y reescribió el archivo entero. Commit `106ab40` `docs: HALLAZGOS.md del módulo 13 (imagen, variables que reclama el contenedor, límites del pipeline)`: solo `HALLAZGOS.md`, +6 / −19. No ejecutó Docker ni make.

#### Decisiones que declaró

| Decisión | Detalle |
|---|---|
| Una línea por punto | Cada viñeta es una sola línea, aunque larga |
| `DB_RO_PASSWORD` | Es secreto, pero queda fuera de las 12 porque la aplicación no la valida |
| `DB_USER` | Configuración. Si el criterio es más estricto, pasaría a secreto y el recuento a 3 y 9 |
| Añadido en el apartado 3 | Que nada comprueba que la imagen esté libre de secretos y dependencias de desarrollo, que nada del frontend pasa por `ci.yml` y que el camino de compose nunca se ejercita en CI |

#### Verificación contra la evidencia

| Afirmación de `HALLAZGOS.md` | Evidencia | |
|---|---|---|
| 432 MB de disco, 100 MB de contenido, `/app` 116,5 MB, `node_modules` 115,4 MB | `docker images` y `du -sh` del Prompt 1 | ✔ |
| Node v25.9.0 en el Mac, 24.23.0 en la imagen | `node -v` y `Config.Env` de la imagen | ✔ |
| `tests/` y `typescript`, `@adonisjs/assembler`, `@japa/runner` dentro; sin `.env` ni `.ts` | Inspección del contenedor del Prompt 1 | ✔ |
| 12 variables, 2 secreto (`APP_KEY`, `DB_PASSWORD`) y 10 configuración | Salida literal de `docker run --rm` y los `Env.schema.secret()` de `start/env.ts` | ✔ |
| `.env` con 14, más `TZ` y `DB_RO_PASSWORD` | `grep -oE '^[A-Z_]+=' backend/.env` | ✔ |
| `make ci-lint` con 0 con el choque dentro | Salida del Prompt 3 | ✔ |
| 69 de 69 solo en simulación local, sin ejecución en GitHub | Simulación del Prompt 4 | ✔ |

#### Estado

Parte C cerrada. Si el pipeline llega a correr en el pull request, el apartado 3 se revisa con lo que pase allí.
