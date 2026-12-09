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

**Modelo:** Opus 5.5 (1M context)
**Herramienta:** Claude Code

```
Repo FlowSync en /Users/elena.pascual.otero/Development/LIDR/flowsync-ai4devs, rama pipeline-epo. Es el ejercicio del Módulo 13 del curso. El enunciado completo está en /Users/elena.pascual.otero/Downloads/EJERCICIO.md y manda sobre el README.md del repo. Este prompt es solo la Parte A.

Escribe backend/Dockerfile, backend/.dockerignore y tres atajos en el Makefile de la raíz.

backend/Dockerfile, multietapa:
- Dos etapas.
- Etapa de construcción: la misma línea de Node que exige el proyecto (24), `npm ci` con todas las dependencias y `npm run build`, que en AdonisJS deja la aplicación compilada en `build/`.
- Etapa final: una imagen base de Node 24 lo más pequeña posible, solo `build/`, y dentro de `build/` las dependencias de producción (`npm ci --omit=dev`), que es como el propio framework documenta su despliegue.
- Ni el código fuente, ni las dependencias de desarrollo, ni ningún `.env` viajan a la imagen final.
- Corre como usuario sin privilegios, expone el 3333 y arranca con `node bin/server.js`.
- Ninguna variable de entorno con valor dentro del Dockerfile: la configuración entra al arrancar el contenedor, no al construir la imagen.

backend/.dockerignore: deja fuera `node_modules`, `build`, `tmp` y cualquier `.env`.

Atajos del Makefile, con estos nombres y no otros:
- `image`: construye la imagen con la etiqueta `flowsync-api:local`.
- `image-run`: la arranca en segundo plano con el nombre de contenedor `flowsync-api-local`, publicando el puerto `IMAGE_PORT` (por defecto 3334) sobre el 3333 del contenedor, pasándole `backend/.env` como fichero de entorno y forzando encima tres valores: `HOST=0.0.0.0` y `DB_HOST=host.docker.internal`, porque dentro del contenedor `localhost` es el propio contenedor, y `APP_URL=http://localhost:<IMAGE_PORT>`, porque Docker no expande el `${HOST}:${PORT}` que ese fichero usa. Termina con un `curl -s` a la raíz del puerto publicado.
- `image-stop`: para y borra el contenedor.

Restricciones:
- No copies un Dockerfile de internet.
- Hazlo en una sola pasada: no uses la skill backend-feature ni te pares a pedir aprobación de un plan.
- No ejecutes `make image`, `docker run --rm flowsync-api:local` ni `make image-run`: esas comprobaciones las hago yo.
- No abras el PR.
```

**Qué salió:** a la primera, sin preguntas: Dockerfile de dos etapas sobre `node:24-alpine` (sin `ENV` ni `ARG`, usuario `node`, `npm ci --omit=dev` dentro de `build/`), `.dockerignore` con todos los `.env*` y los atajos `image`, `image-run` e `image-stop`, commiteado en `8cdc179`. Añadió por su cuenta `npm cache clean --force` y que los ficheros queden de root; avisó, sin parchearlo, de que el `curl` puede llegar antes que el servidor, de que `host.docker.internal` contra la base en `127.0.0.1` no funcionaría en Linux y de que la etiqueta base no va fijada por digest. Comprobado después: `make image` construyó en 127 s una imagen de 252 MB; sin variables, el contenedor murió reclamando 12; `make image-run` respondió `{"hello":"world"}`, pero el `curl` del atajo salió con código 52 porque llega antes que el servidor, y el log muestra un `EACCES` no fatal sobre `.adonisjs/server/routes.d.ts`. No hizo falta pedir corrección.

## Prompt 2

**Modelo:** Opus 5.5 (1M context)
**Herramienta:** Claude Code

```
Repo FlowSync en /Users/elena.pascual.otero/Development/LIDR/flowsync-ai4devs, rama pipeline-epo. Es el ejercicio del Módulo 13 del curso. El enunciado completo está en /Users/elena.pascual.otero/Downloads/EJERCICIO.md y manda sobre el README.md del repo. La Parte A ya está hecha; este prompt es solo la Parte B.

Escribe .github/workflows/ci.yml y un atajo `ci-lint` en el Makefile de la raíz.

Atajo `ci-lint`: valida todos los workflows de .github/workflows/ con actionlint sin instalar nada. Usa su imagen oficial de Docker, `rhysd/actionlint:1.7.12`, montando la raíz del repositorio y con `-color`.

.github/workflows/ci.yml tiene cinco trabajos, y cada uno responde a una pregunta:
1. `test`: ¿la suite del backend pasa en una máquina limpia? PostgreSQL como contenedor de servicio con la imagen `pgvector/pgvector:pg17` publicada en el puerto 54411, que es el que backend/.env.test ya espera (usuario `flowsync`, contraseña `flowsync`, base `flowsync_test`), esperando a que esté sano. Y exactamente `make test`, el mismo comando que se corre en local; ni un `node ace` a mano. Las variables que backend/start/env.ts exige y que no están en .env.test van en el entorno del trabajo, como hace openapi.yml.
2. `image`: ¿el artefacto se puede fabricar desde cero? `make image`. Sin arrancar el contenedor: este trabajo afirma que la imagen se construye, no que arranque, y ese límite tiene que estar escrito en un comentario.
3. `lint-workflows`: ¿los propios archivos del pipeline son válidos? `make ci-lint`.
4. `infra-plan`: ¿qué cambiaría en la infraestructura si este cambio se fusiona? Solo en pull requests que toquen `.railway/**`, y solo si el pull request viene del propio repositorio y no de un fork, porque un fork no recibe los secretos. Con la acción oficial `railwayapp/config` en su versión `v1.2.0`, `command: plan` y el token en el secreto `RAILWAY_TOKEN`, para que el plan se publique como comentario del pull request.
5. `infra-apply`: el mismo plan, con `command: apply`, solo cuando el pull request se fusiona.

Reglas para todo el archivo:
- Permisos mínimos declarados por trabajo, nunca `write-all`.
- Cada acción de terceros fijada a su SHA de commit completo, con la etiqueta de versión en un comentario al lado, y resuelto por red, no de memoria. Las acciones que ya usan los workflows existentes, en la misma versión que usan ellos.
- `test`, `image` y `lint-workflows` en paralelo.
- La ejecución anterior se cancela si llega otro push a la misma rama.
- El recuento de tests se publica en el resumen de la ejecución, no en un `echo` que se pierde en el registro.

En .github/workflows/ hay tres workflows: openapi.yml, revisor.yml y chromatic.yml. El tuyo vive a su lado y sigue su estilo, salvo en que ellos usan etiquetas de versión (@v7, @v4…) y el tuyo fija las acciones a su SHA completo: mandan las reglas del enunciado.

Restricciones:
- No escribas la carpeta .railway/, no pidas ningún plan a ninguna plataforma y no despliegues nada.
- No pongas ningún secreto en ningún archivo.
- Hazlo en una sola pasada: no uses la skill backend-feature ni te pares a pedir aprobación de un plan.
- No ejecutes `make ci-lint`: lo ejecuto yo.
- No abras el PR.
```

**Qué salió:** a la primera, sin preguntas: `ci.yml` con los cinco trabajos y `permissions: {}` arriba, con los permisos declarados por trabajo; `checkout` y `setup-node` en `v7` y `railwayapp/config` en `v1.2.0`, fijadas a su SHA resuelto con `git ls-remote`; y el recuento de Japa en `$GITHUB_STEP_SUMMARY`. Más el atajo `ci-lint`, todo commiteado en `74d53ed`. Añadió por su cuenta: el filtro de `.railway/` dentro de los trabajos (con `gh api`) en vez de en `on:`, el evento `closed` (con `if` para que los otros tres trabajos no corran al cerrar) y `shell: bash` para que `make test | tee` falle con `pipefail`. Avisó, sin parchearlo, de que `make test` en CI pasa por `db-up` (`docker compose up db-test`), que choca en el 54411 con el servicio, y de que la cancelación por push podría cortar un `infra-apply` a medias. Comprobado después: `make ci-lint` no imprimió nada y salió con código 0, sobre los cuatro workflows. No hizo falta pedir corrección.

## Prompt 3

**Modelo:** Opus 5.5 (1M context)
**Herramienta:** Claude Code

`````
Repo FlowSync en /Users/elena.pascual.otero/Development/LIDR/flowsync-ai4devs, rama pipeline-epo. Es el ejercicio del Módulo 13 del curso; este prompt es solo la Parte C.

Sustituye todo el contenido de HALLAZGOS.md, en la raíz del repo, por el texto que va entre las dos líneas de cuatro comillas, tal cual, sin cambiar nada. No conserves nada de la plantilla que tiene ahora.

````markdown
# Hallazgos · Módulo 13: la imagen de la API y su pipeline

1. **La imagen pesa 252 MB** (`docker images flowsync-api:local`, con OrbStack). Lo que el Dockerfile tuvo que escribir y mi portátil daba por hecho:
   - **La versión de Node:** `node:24-alpine` en las dos etapas, por etiqueta y sin digest. Esta vez se resolvió a `sha256:c20202e3…`.
   - **El paso de compilación:** `npm run build` deja la aplicación en `build/`, mientras que en local `node ace serve --hmr` ejecuta el TypeScript sin compilar.
   - **Las dependencias, dos veces:** todas para compilar (`npm ci`, 56 s) y solo las de producción dentro de `build/` (`npm ci --omit=dev`, 51 s), en una construcción de 127 s.
   - **Un usuario sin privilegios:** `node`, el que ya trae la imagen oficial.

   Y una cosa que no declaró: que la aplicación pueda escribir en su propia carpeta. Al arrancar, AdonisJS intenta escribir `.adonisjs/server/routes.d.ts` y falla con `EACCES`, porque el agente dejó por su cuenta los ficheros en manos de `root`. El error no tumba el servidor, que responde `{"hello":"world"}`.

2. **Sin variables, el contenedor muere y reclama 12.** Este es el mensaje entero:

   ```
   ℹ EnvValidationException: Validation failed for one or more environment variables

   - Missing environment variable "NODE_ENV"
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

    - at new EnvValidator (node_modules/@adonisjs/env/build/index.js:127:17)
    - at Env.rules (node_modules/@adonisjs/env/build/index.js:221:10)
    - at Env.create (node_modules/@adonisjs/env/build/index.js:205:23)
    - (async file://start/env.js:2:16)
   ```

   - **Secretos (2):** `APP_KEY`, con la que la aplicación cifra y firma; quien la tenga puede falsificar lo que firma. Y `DB_PASSWORD`, que da acceso a la base.
   - **Configuración (10):** `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_URL`, `SESSION_DRIVER`, `DB_HOST`, `DB_PORT`, `DB_USER` y `DB_DATABASE`. `DB_USER` no da acceso por sí sola, pero sí junto a `DB_PASSWORD`.
   - **En `backend/.env` hay 14.** El contenedor no reclamó `TZ`, que es configuración, ni `DB_RO_PASSWORD`, que es un secreto. La aplicación no usa `DB_RO_PASSWORD`, pero `make image-run` la mete en el contenedor con `--env-file`: un secreto viaja a donde no hace falta.

3. **Lo que mi pipeline no comprueba:**
   - **Que la imagen arranque.** El trabajo `image` solo la construye. No habría visto la lista de 12 variables, ni el `EACCES`, ni que el `curl` de `make image-run` llega antes que el servidor (salió con código 52 las dos veces).
   - **Que lo que se prueba sea lo que se despliega.** `test` pasa la suite sobre el código fuente, no sobre la imagen, y la imagen que construye `image` se tira al acabar el trabajo.
   - **Que la base de la imagen no cambie.** `node:24-alpine` va por etiqueta: dos construcciones en días distintos pueden partir de bases distintas, y el pipeline no lo nota.
   - **Que `test` llegue a probar algo.** `make test` pasa por `make db-up`, que intenta levantar `db-test` en el 54411, el puerto que ya ocupa el servicio del trabajo. Si falla ahí, el rojo vendrá del arranque, no de la suite.
   - **Las migraciones hacia atrás.** `make test` solo las aplica hacia arriba; ningún `down` se ejecuta.
   - **El frontend, el lint del backend y las vulnerabilidades.** Ninguno de los cinco trabajos construye ni prueba el frontend, ni ejecuta `npm run lint`, ni revisa las dependencias o la imagen en busca de vulnerabilidades.
   - **La infraestructura, en un PR que viene de un fork.** `infra-plan` e `infra-apply` se saltan, así que nadie comprueba `.railway/`, que además no existe. Y la cancelación por un push nuevo puede cortar un `infra-apply` a medias.
   - _Pendiente: si el pipeline llega a correr en el PR. Las Actions de quien colabora por primera vez esperan a que alguien las apruebe._
````

Restricciones:
- No toques ningún otro archivo.
- No abras el PR.
`````

**Qué salió:** a la primera: miró la plantilla antes de sobrescribirla, sustituyó `HALLAZGOS.md` entero por el texto dado, sin cambios, y lo commiteó solo en `97f7503`, sin tocar ningún otro archivo (`prompts.md` quedó fuera del commit). El commit no estaba pedido en el prompt; lo hizo porque `CLAUDE.md` pide uno al cerrar cada petición.
