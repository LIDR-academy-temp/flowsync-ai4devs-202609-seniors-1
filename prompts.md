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

## Prompt 1

**Modelo:** Opus 5.5 (el predeterminado de Claude Code 2.1.332, lanzado sin --model)
**Herramienta:** Claude Code (WSL), modo manual (--permission-mode default)

```
Quiero empaquetar la API del backend en una imagen de Docker que se construya desde cero, y
necesito tres cosas.

1. backend/Dockerfile multietapa. La de construcción usa Node 24 (la línea que exige el
   proyecto), instala todas las dependencias con npm ci y compila con npm run build, que en
   AdonisJS deja la aplicación en build/. La final parte de una imagen base de Node 24 lo más
   pequeña posible, lleva solo build/ y, dentro de build/, las dependencias de producción
   (npm ci --omit=dev). No quiero en la imagen final el código fuente, las dependencias de
   desarrollo ni ningún .env. Tiene que correr con un usuario sin privilegios, exponer el
   3333 y arrancar con node bin/server.js. No pongas ninguna variable de entorno con valor en el
   Dockerfile: la configuración entra al arrancar el contenedor, no al construir.
2. backend/.dockerignore que deje fuera node_modules, build, tmp y cualquier .env.
3. Tres atajos en el Makefile de la raíz, con estos nombres exactos: image (construye la imagen
   con la etiqueta flowsync-api:local), image-run (la arranca en segundo plano con el nombre
   flowsync-api-local, publicando el puerto IMAGE_PORT, por defecto 3334, sobre el 3333 del
   contenedor, pasándole backend/.env como fichero de entorno y forzando encima HOST=0.0.0.0 y
   DB_HOST=host.docker.internal, porque dentro del contenedor localhost es el propio contenedor,
   y APP_URL=http://localhost:<IMAGE_PORT>, porque Docker no expande el ${HOST}:${PORT} de ese
   fichero; termina con un curl -s a la raíz del puerto publicado) e image-stop (para y borra el
   contenedor).

No copies un Dockerfile de ningún sitio ni construyas o arranques nada: eso lo hago yo después.
No abras ningún pull request.
Mira cómo están escritos los atajos que ya hay en el Makefile y sigue su estilo. Si dudas de
algo, pregunta antes de escribir.
```

**Qué salió:** los tres ficheros a la primera, sin preguntas; `make image` construyó y la imagen pesa 388 MB en disco (81,5 MB comprimida). Prompt de partida preparado antes de empezar (PROPUESTA-PROMPTS.md, Prompt 1) y lanzado tal cual. Sin variables, el contenedor pidió 12 y no arrancó. Con `make image-run` el `curl` final falla con el código 56 porque se lanza justo después de `docker run -d`; a los 4 s responde `{"hello":"world"}` (HTTP 200). En los registros aparece `EACCES` al escribir `/app/.adonisjs/server/routes.d.ts`: `/app` es de root y el proceso corre como `node`, pese a que en el resumen se daba por comprobado que no escribía en su carpeta. `tests/` (compilado, 26 ficheros) viaja en la imagen final. Añadió sin pedirlo `--add-host=host.docker.internal:host-gateway`, una comprobación de que exista `backend/.env` y un commit (`3e91e8c`). No se pidió ninguna corrección.

---

## Prompt 2

**Modelo:** Opus 5.5 (el predeterminado de Claude Code 2.1.332, lanzado sin --model)
**Herramienta:** Claude Code (WSL), modo manual (--permission-mode default), sesión nueva

```
Quiero un pipeline de integración continua para este repositorio, en .github/workflows/ci.yml,
y un atajo ci-lint en el Makefile de la raíz.

ci-lint valida todos los workflows de .github/workflows/ con actionlint sin instalar nada: usa
su imagen oficial de Docker, rhysd/actionlint:1.7.12, montando la raíz del repositorio y con
-color.

El workflow tiene cinco trabajos y cada uno responde a una pregunta:
- test: ¿la suite del backend pasa en una máquina limpia? PostgreSQL como contenedor de servicio
  con la imagen pgvector/pgvector:pg17 publicada en el puerto 54411 (usuario, contraseña y base
  que ya espera backend/.env.test), esperando a que esté sano, y exactamente make test, el mismo
  comando que corro en mi máquina, sin ningún node ace a mano. Las variables que
  backend/start/env.ts exige y .env.test no trae van en el entorno del trabajo, como hace
  openapi.yml.
- image: ¿el artefacto se puede fabricar desde cero? make image, sin arrancar el contenedor. Deja
  escrito en un comentario que este trabajo afirma que la imagen se construye, no que arranca.
- lint-workflows: ¿los archivos del pipeline son válidos? make ci-lint.
- infra-plan: ¿qué cambiaría en la infraestructura si se fusiona este cambio? Solo en pull
  requests que toquen .railway/** y solo si vienen del propio repositorio, no de un fork, porque
  un fork no recibe los secretos. Con la acción oficial railwayapp/config en la versión v1.2.0,
  command: plan y el token en el secreto RAILWAY_TOKEN.
- infra-apply: lo mismo con command: apply, solo cuando el pull request se fusiona.

Reglas para todo el archivo: permisos mínimos declarados por trabajo, nunca write-all; cada
acción de terceros fijada al SHA completo de su commit, con la etiqueta de versión en un
comentario al lado, y resolviendo ese SHA consultando la red, no de memoria; test, image y
lint-workflows en paralelo; cancela la ejecución anterior si llega otro push a la misma rama; y
publica el recuento de tests en el resumen de la ejecución, no en un echo.

No escribas ningún secreto en ningún archivo, no toques los workflows que ya hay ni el código de
la aplicación, y no escribas nada de .railway/. Mira antes openapi.yml y revisor.yml para seguir
su estilo, salvo en las acciones de terceros: esas van con SHA completo y no con etiquetas como en
ellos. No abras ningún pull request. Cuando termines, dime qué has hecho y qué NO comprueba cada trabajo. Si dudas de algo,
pregunta antes de escribir.
```

**Qué salió:** `ci.yml` (252 líneas) y el atajo `ci-lint` a la primera, tras tres preguntas antes de escribir, que respondí así: (1) el choque del puerto 54411 entre el servicio de Postgres y el `compose up` de `make test` (elegí dejar servicio y compose a la vez, tal como pide el enunciado, aunque falle); (2) dónde colocar el filtro de `.railway/**` (elegí comparar con `git diff` dentro del trabajo, pero el resultado usa la API de GitHub para listar los ficheros del PR); (3) permisos de `infra-plan` (comentario en el PR: `contents: read` y `pull-requests: write`). Prompt de partida preparado antes de empezar (PROPUESTA-PROMPTS.md, Prompt 3) y lanzado tal cual. Sin pedirlo, ejecutó `make test` en local para leer el formato del resumen de Japa. `make ci-lint` en silencio con código 0 sobre los cuatro workflows (comprobado además con un error puesto a propósito, que sí canta); los tres SHA, resueltos por red con `git ls-remote`, coinciden con su etiqueta; no hay `docker run` ni secretos escritos (solo `secrets.RAILWAY_TOKEN` como referencia). Sin commit ni pull request. El choque del puerto 54411 quedó escrito en un comentario del propio workflow. No hizo falta ninguna corrección.
