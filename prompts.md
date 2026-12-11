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

**Modelo:** Fable 5.2 x Extra
**Herramienta:** Claude Code

```


Generate a multi-stage `backend/Dockerfile` and a `backend/.dockerignore`, plus three shortcuts in the root `Makefile`. Requirements:

- Two stages. Build stage: the same Node line the project requires (24), `npm ci` with all dependencies, and `npm run build`, which in AdonisJS leaves the compiled app in `build/`. Final stage: the smallest possible Node 24 base image, only `build/`, and inside `build/` the production dependencies (`npm ci --omit=dev`), which is how the framework itself documents deployment. No source code, no dev dependencies and no `.env` in the final image.
- Runs as an unprivileged user, exposes 3333 and starts with `node bin/server.js`. No environment variable with a value in the Dockerfile: configuration comes in when the container starts, not when the image is built.
- `.dockerignore` excludes `node_modules`, `build`, `tmp` and any `.env`.
- Three shortcuts, with exactly these names:
  - `image` builds the image tagged `flowsync-api:local`.
  - `image-run` starts it in the background as container `flowsync-api-local`, publishing `IMAGE_PORT` (default 3334) to the container's 3333, passing `backend/.env` as env file and overriding three values on top: `HOST=0.0.0.0` and `DB_HOST=host.docker.internal` (inside the container `localhost` is the container itself), and `APP_URL=http://localhost:<IMAGE_PORT>` (Docker doesn't expand the `${HOST}:${PORT}` that file uses). It ends with a `curl -s` to the root of the published port.
  - `image-stop` stops and removes the container.
```

**Qué salió:** Escribió `backend/Dockerfile` (dos etapas sobre `node:24-alpine`, con el `npm ci --omit=dev` dentro de `build/` en la etapa de construcción), `backend/.dockerignore` y los tres atajos en una pasada; no construyó la imagen (el README lo reserva al alumno) y lo comprobó compilando una copia sin variables y arrancándola con valores de mentira. Añadió por su cuenta dos cosas no pedidas: el puerto publicado solo en `127.0.0.1` y reintentos en el `curl`. Avisó de que `typescript` y `@adonisjs/assembler` sobreviven al `--omit=dev` porque los arrastran paquetes de producción.

## Prompt 2

**Modelo:** Fable 5.2 x Extra
**Herramienta:** Claude Code

```
`make image-run` its failing with this error:
7e2148d1ad759dff99169c41894e6363325bb3a5b3bfaef3599eb7ffb2187c70
make: *** [image-run] Error 7

`docker logs flowsync-api-local` returns this:

node:internal/modules/run_main:76
  const type = getNearestParentPackageJSONType(mainPath);
               ^

Error: Cannot read package config /app/package.json: permission denied.
    at shouldUseESMLoader (node:internal/modules/run_main:76:16)
    at Module.executeUserEntryPoint [as runMain] (node:internal/modules/run_main:147:20)
    at node:internal/main/run_main_module:33:47 {
  code: 'ERR_INVALID_PACKAGE_CONFIG'
}

Node.js v24.24.0

Explain the issue and fix it
```

**Qué salió:** La primera pasada falló al arrancar: en mi máquina `package.json` y su lockfile tienen permisos `600`, `ace build` los copia tal cual a `build/` y en la imagen quedan de root y sin lectura para el usuario `node`. Lo corrigió con un `chmod -R a+rX .` en la etapa de construcción (una línea) y esta vez sí construyó una imagen de prueba aparte (`flowsync-api:check`, luego borrada) para verificar que arranca como `node` y responde `{"hello":"world"}`.

## Prompt 3

**Modelo:** Fable 5.2 x Extra
**Herramienta:** Claude Code

```


Create `.github/workflows/ci.yml` and a `ci-lint` shortcut in the root `Makefile`.

`ci-lint` validates every workflow in `.github/workflows/` with actionlint without installing anything: it uses the official Docker image `rhysd/actionlint:1.7.12`, mounting the repository root, with `-color`.

The workflow has five jobs, and each one answers one question:

1. `test`: does the backend suite pass on a clean machine? PostgreSQL as a service container with the image `pgvector/pgvector:pg17`, published on port `54411`, which is what `backend/.env.test` already expects (user `flowsync`, password `flowsync`, database `flowsync_test`), waiting until it is healthy. Then exactly `make test`, the same command I run locally; no hand-written `node ace` calls. The variables `backend/start/env.ts` requires that are not in `.env.test` go in the job's environment, the way `openapi.yml` does it.
2. `image`: can the artifact be built from scratch? `make image`. Don't start the container: this job asserts that the image builds, not that it runs, and that limit must be written in a comment.
3. `lint-workflows`: are the pipeline files themselves valid? `make ci-lint`.
4. `infra-plan`: what would change in the infrastructure if this change were merged? Only on pull requests that touch `.railway/**`, and only when the pull request comes from this repository and not from a fork, because a fork doesn't receive the secrets. Use the official action `railwayapp/config` at version `v1.2.0`, with `command: plan` and the token in the `RAILWAY_TOKEN` secret, so the plan is posted as a comment on the pull request.
5. `infra-apply`: the same plan with `command: apply`, only when the pull request is merged.

Rules for the whole file:

- Minimum permissions declared per job, never `write-all`.
- Every third-party action pinned to its full commit SHA, with the version tag in a comment next to it, and the SHA looked up over the network, not from memory.
- `test`, `image` and `lint-workflows` run in parallel.
- The previous run is cancelled when another push arrives on the same branch.
- The test count is published in the run summary, not in an `echo` that gets lost in the log.

Don't commit
```

**Qué salió:** Escribió `ci.yml` con los cinco trabajos y el atajo `ci-lint`, con los tres SHA resueltos por red (`git ls-remote` y la API de GitHub); `make ci-lint` lo ejecutó él y quedó en silencio con código 0 a la primera. Encontró un choque que el encargo no decía: `make test` pasa por `db-up`, que levanta Compose en el mismo 54411 del contenedor de servicio. Su primer intento (saltar `db-up` con `MAKEFLAGS: -o db-up`) funcionaba con make 4.4 pero no con el 4.3 de `ubuntu-latest`, y lo descartó; acabó tocando `db-up` en el Makefile, que no se le había pedido, para que no levante nada cuando `CI` está definida. Simuló el trabajo `test` en un contenedor Linux limpio (69 tests en verde), pero nada ha corrido en GitHub. Sin commit, como se pidió.
