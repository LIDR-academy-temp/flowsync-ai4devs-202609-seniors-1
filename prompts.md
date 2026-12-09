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

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Actúa como un DevOps experto. La tarea consiste en empaquetar la API en una imagen que se construya desde cero, y arráncala.

Crea un un backend/Dockerfile multietapa, un backend/.dockerignore, y tres atajos en el Makefile de la raíz.

Sigue los siguientes requerimientos:

- Dos etapas.
- En la etapa de construcción, la misma línea de Node que exige el proyecto (24), npm ci con todas las dependencias y npm run build, que en AdonisJS deja la aplicación compilada en build/.
- En la etapa final, una imagen base de Node 24 lo más pequeña posible, solo build/, y dentro de build/ las dependencias de producción (npm ci --omit=dev), que es como el propio framework documenta su despliegue.
- Ni el código fuente, ni las dependencias de desarrollo, ni ningún .env viajan a la imagen final.
- Corre como usuario sin privilegios, expone el 3333 y arranca con node bin/server.js.
- Ninguna variable de entorno con valor dentro del Dockerfile: la configuración entra al arrancar el contenedor, no al construir la imagen.
- El .dockerignore deja fuera node_modules, build, tmp y cualquier .env.

Para los tres atajos en el Makefile, usa exactamente estos nombres, no otros:

- "image": construye la imagen con la etiqueta flowsync-api:local.
- "image-run": la arranca en segundo plano con el nombre de contenedor flowsync-api-local, publicando el puerto IMAGE_PORT (por defecto 3334) sobre el 3333 del contenedor, pasándole backend/.env como fichero de entorno y forzando encima tres valores (HOST=0.0.0.0 y DB_HOST=host.docker.internal, porque dentro del contenedor localhost es el propio contenedor, y APP_URL=http://localhost:<IMAGE_PORT>, porque Docker no expande el ${HOST}:${PORT} que ese fichero usa), y termina con un curl -s a la raíz del puerto publicado.
- "image-stop": para y borra el contenedor.

Hazlo tal y como se ha descrito, no pidas aprobación del plan.
Para los atajos, sigue el patrón que se utiliza en el fichero Makefile.
No ejecutes make image, docker run --rm flowsync-api:local, ni make image-run. Ya lo haré yo.
No abras PR.
```

**Qué salió:** generó a la primera y sin preguntar:
- `backend/Dockerfile`, con dos etapas, las dos sobre `node:24-alpine`:
  - En la de construcción hace `npm ci` y `npm run build`.
  - La final solo lleva `build/`, y dentro instala las dependencias de producción con `npm ci --omit=dev`. Corre como el usuario `node`, expone el `3333` y arranca con `node bin/server.js`.
  - No define ninguna variable de entorno con valor.
- `backend/.dockerignore` deja fuera `node_modules`, `build`, `tmp` y cualquier `.env.`
- `Makefile`: `make image`, `make image-run` (por defecto en el puerto `3334`) y `make image-stop`, con su línea `##` para que salgan en `make help`.

## Prompt 2

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Ahora crea .github/workflows/ci.yml y un atajo ci-lint en el Makefile de la raíz.

El atajo valida todos los workflows de .github/workflows/ con actionlint sin instalar nada: usa su imagen oficial de Docker, rhysd/actionlint:1.7.12, montando la raíz del repositorio y con -color.

El workflow tiene cinco trabajos, y cada uno responde a una pregunta:

1. test: ¿la suite del backend pasa en una máquina limpia? PostgreSQL como contenedor de servicio con la imagen pgvector/pgvector:pg17 publicada en el puerto 54411, que es el que backend/.env.test ya espera (usuario flowsync, contraseña flowsync, base flowsync_test), esperando a que esté sano. Y exactamente make test, el mismo comando que corres en tu máquina; ni un node ace a mano. Las variables que backend/start/env.ts exige y que no están en .env.test van en el entorno del trabajo, como hace openapi.yml.

2. image: ¿el artefacto se puede fabricar desde cero? make image. Sin arrancar el contenedor: este trabajo afirma que la imagen se construye, no que arranque, y ese límite tiene que estar escrito en un comentario.

3. lint-workflows: ¿los propios archivos del pipeline son válidos? make ci-lint.

4. infra-plan: ¿qué cambiaría en la infraestructura si este cambio se fusiona? Solo en pull requests que toquen .railway/**, y solo si el pull request viene del propio repositorio y no de un fork, porque un fork no recibe los secretos. Con la acción oficial railwayapp/config en su versión v1.2.0, command: plan y el token en el secreto RAILWAY_TOKEN, para que el plan se publique como comentario del pull request.

5. infra-apply: el mismo plan, con command: apply, solo cuando el pull request se fusiona.

Estas son las reglas para todo el archivo:

- Permisos mínimos declarados por trabajo, nunca write-all.
- Cada acción de terceros fijada a su SHA de commit completo (Secure Hash Algorithm, el identificador de un commit), con la etiqueta de versión en un comentario al lado y resuelto por red, no de memoria; test, image y lint-workflows en paralelo.
- La ejecución anterior cancelada si llega otro push a la misma rama.
- El recuento de tests publicado en el resumen de la ejecución, no en un echo que se pierde en el registro.

En .github/workflows hay tres workflow: chromatic.yml, openapi.yml y revisor.yml. Sigue su estilo, pero no uses las etiquetas de versión (@v7, @v4…). En ci.yml se deben fijar las acciones a su SHA completo. Mandan las reglas del enunciado, no el estilo de los existentes.

Restricciones:

- No pongas ningún secreto en ningún archivo para que funcione.
- No toques .railway/.
- No incluyas secretos. No utilices ningún .env.
- Mo ejecutes make ci-lint. Ya lo haré yo después.
- No abras PR.
```

**Qué salió:** creó `.github/workflows/ci.yml` con los cinco trabajos y el atajo make `ci-lint`. Según su respuesta:

«He creado `.github/workflows/ci.yml` con los cinco trabajos y el atajo `make ci-lint`. Lo he commiteado en `pipeline-jar` (`d297f46`), sin PR. No he ejecutado `make ci-lint` y el workflow no ha corrido todavía en GitHub; en local he comprobado tres cosas:
- El YAML se lee bien y tiene los cinco trabajos.
- `make test` en modo CI pasa: `69 passed (69)`.
- El paso que escribe el recuento de tests en el resumen de la ejecución saca bien el número de ese registro.

Un cambio que no pediste, en `make db-up`: `make test` pasa por `db-up`, que levanta el `db-test` de compose en el 54411. En CI ese puerto ya lo ocupa el contenedor de servicio, así que el trabajo habría fallado. Ahora, si la variable `DB_EXTERNA` está definida, `db-up` no levanta compose. El trabajo `test` la define, así que sigue corriendo exactamente `make test`. En tu máquina no cambia nada.

Otras decisiones:
- **Variables de entorno:** el trabajo `test` añade `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_KEY` y `APP_URL`, igual que `openapi.yml`. `APP_KEY` lleva un valor de relleno que no es secreto. `NODE_ENV=test` hace también que las dos migraciones de `make migrate` vayan a la base de pruebas, porque en CI no hay base de desarrollo.
- **SHAs resueltos por red con `git ls-remote`:**
  - `actions/checkout`: `3d3c42e…` (v7.0.1)
  - `actions/setup-node`: `8fccf15…` (v7.2.0)
  - `railwayapp/config`: `9e17d41…` (v1.2.0)
- **Solo si toca `.railway/**`:** el filtro `paths` de `on:` se aplica a todo el workflow y dejaría sin correr también los tests. Por eso los dos trabajos de infraestructura miran primero los ficheros del pull request. Si no toca `.railway/`, terminan en verde sin hacer nada.
- **La acción de Railway:** el token se le pasa como `railway-token`, que es como se llama esa entrada en su `action.yml`. `infra-apply` necesita `actions: read` porque la acción descarga el plan que se revisó en el pull request y aplica ese, sin volver a planificar.
- **La fusión no se cancela:** su ejecución va en un grupo de concurrencia aparte, y dos fusiones seguidas aplican una detrás de otra.

Antes de que funcione en GitHub:
- Hay que dar de alta el secreto `RAILWAY_TOKEN` en el repositorio. Sin él, `infra-plan` falla en cuanto un pull request toque `.railway/`.
- `infra-apply` también se salta los pull requests de forks, porque sin secreto no puede aplicar nada. Por tanto, un cambio de `.railway/` que llegue desde un fork nunca se aplica solo y habría que lanzarlo a mano.
- La propia acción `railwayapp/config` usa por dentro otras acciones fijadas por etiqueta (`setup-node@v4`, `upload-artifact@v4`, `github-script@v7`). Eso no se puede fijar a SHA desde `ci.yml`.»

Y tras ejecutar manualmente `make ci-lint` no imprimió ninguna línea y salió con código 0:

🔎 Validando .github/workflows/ con actionlint...
Unable to find image 'rhysd/actionlint:1.7.12' locally
1.7.12: Pulling from rhysd/actionlint
b6b4b7b0e257: Pull complete
4ccd7d76ca98: Pull complete
589002ba0eae: Pull complete
c09af8888d6a: Pull complete
Digest: sha256:b1934ee5f1c509618f2508e6eb47ee0d3520686341fec936f3b79331f9315667
Status: Downloaded newer image for rhysd/actionlint:1.7.12
