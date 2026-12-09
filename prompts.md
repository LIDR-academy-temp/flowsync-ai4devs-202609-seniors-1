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
