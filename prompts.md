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

**Modelo:** Sonnet High
**Herramienta:** Claude Code

```
Quiero empaquetar la API del backend en una imagen de Docker. Trabajo en Linux. Escribe:

1. backend/Dockerfile multietapa:
- Etapa de construcción: Node 24 (la misma línea que exige el proyecto), npm ci con todas las dependencias y npm run build, que en AdonisJS deja la aplicación compilada en build/.
- Etapa final: una imagen base de Node 24 lo más pequeña posible, con SOLO build/, y dentro de build/ las dependencias de producción (npm ci --omit=dev), como documenta el propio framework para desplegar. No debe viajar a la imagen final ni el código fuente, ni las dependencias de desarrollo, ni ningún .env.
- Corre como usuario sin privilegios, expone el 3333 y arranca con node bin/server.js.
- Ninguna variable de entorno con valor dentro del Dockerfile: la configuración entra al arrancar el contenedor, no al construir la imagen.

2. backend/.dockerignore que deje fuera node_modules, build, tmp y cualquier .env.

3. Tres atajos en el Makefile de la raíz, con estos nombres y no otros, siguiendo el estilo del archivo (comentario ## para make help, .PHONY):
- image: construye la imagen con la etiqueta flowsync-api:local.
- image-run: arranca esa imagen en segundo plano con el nombre de contenedor flowsync-api-local, publicando el puerto IMAGE_PORT (por defecto 3334) sobre el 3333 del contenedor, pasándole backend/.env como fichero de entorno y forzando encima tres valores: HOST=0.0.0.0 y DB_HOST=host.docker.internal (dentro del contenedor localhost es el propio contenedor), y APP_URL=http://localhost:<IMAGE_PORT> (Docker no expande el $HOST:${PORT} que ese fichero usa). Termina con un curl -s a la raíz del puerto publicado.
- image-stop: para y borra el contenedor.

No ejecutes docker build, docker run ni make image: la construcción y el arranque los hago yo. No copies un Dockerfile de internet: escríbelo tú. No toques nada más que esos tres archivos.

Al terminar, dime en una lista corta qué has añadido que yo no te haya pedido.

No hagas push ni abras PR. Cierra con commit como manda el proyecto.
```

**Qué salió:** 
Funcionó a la primera: `backend/Dockerfile` en dos etapas (`node:24-alpine`), `backend/.dockerignore` y los tres atajos del Makefile (commit `6ce55f1`). El agente no ejecutó docker (solo `make -n`) y me listó lo que añadió sin pedirlo: `--add-host=host.docker.internal:host-gateway`, `sleep 3`, comprobación de `backend/.env`, `npm cache clean`, `chown` y `.env.*` en el `.dockerignore`. `make image` construyó (388 MB de disco, 81,5 MB de contenido), el arranque sin variables reclamó 12 y `make image-run` respondió `{"hello":"world"}`; la imagen no lleva ningún `.env`.

---

## Prompt 2

**Modelo:** Sonnet Medium
**Herramienta:** Claude Code

```
Escribe el pipeline de CI del repositorio y un atajo para validarlo.

1. Atajo ci-lint en el Makefile de la raíz (con comentario ## para make help y en .PHONY): valida TODOS los workflows de .github/workflows/ con actionlint sin instalar nada, usando su imagen oficial de Docker rhysd/actionlint:1.7.12, montando la raíz del repositorio y con -color.

2. Fichero .github/workflows/ci.yml, en el estilo de los workflows que ya hay (mira .github/workflows/openapi.yml: cabecera con comentarios en castellano, concurrency, timeout-minutes). Tiene CINCO trabajos, y cada uno responde a una pregunta que debe quedar escrita en un comentario encima del trabajo:
- test: ¿la suite del backend pasa en una máquina limpia? PostgreSQL como contenedor de servicio con la imagen pgvector/pgvector:pg17 publicada en el puerto 54411, que es el que backend/.env.test ya espera (usuario flowsync, contraseña flowsync, base flowsync_test), esperando a que esté sano. Y EXACTAMENTE make test, el mismo comando que corro en mi máquina; ni un node ace a mano. Las variables que backend/start/env.ts exige y que no están en .env.test van en el entorno del trabajo, como hace openapi.yml.
- image: ¿el artefacto se puede fabricar desde cero? make image. Sin arrancar el contenedor: este trabajo afirma que la imagen se construye, no que arranque, y ese límite tiene que estar escrito en un comentario.
- lint-workflows: ¿los propios archivos del pipeline son válidos? make ci-lint.
- infra-plan: ¿qué cambiaría en la infraestructura si este cambio se fusiona? Solo en pull requests que toquen .railway/**, y solo si el pull request viene del propio repositorio y no de un fork, porque un fork no recibe los secretos. Con la acción oficial railwayapp/config en su versión v1.2.0, command: plan y el token en el secreto RAILWAY_TOKEN, para que el plan se publique como comentario del pull request.
- infra-apply: el mismo plan, con command: apply, solo cuando el pull request se fusiona.

Reglas para todo el archivo:
- Permisos mínimos declarados POR TRABAJO, nunca write-all.
- Cada acción de terceros fijada a su SHA de commit COMPLETO (40 caracteres), con la etiqueta de versión en un comentario al lado, y RESUELTO POR RED (gh api o git ls-remote contra GitHub), no de memoria. Cuando una etiqueta sea anotada, el SHA que vale es el del commit al que apunta, no el del objeto de la etiqueta. Dime en tu respuesta cómo resolviste cada uno.
- test, image y lint-workflows corren en paralelo, en TODO pull request, con independencia de qué archivos toque.
- La ejecución anterior se cancela si llega otro push a la misma rama.
- El recuento de tests se publica en el RESUMEN de la ejecución (el de cada ejecución, no un echo suelto en el registro).
- No pongas ningún secreto en ningún archivo para que "funcione": el trabajo infra-plan referencia un secreto que yo no tengo, y está bien así. No escribas la carpeta .railway/ ni pidas ningún plan a ninguna plataforma.

No ejecutes make ci-lint: lo ejecuto yo y quiero ver lo que diga tal cual. Sí puedes consultar GitHub para resolver los SHA.

Al terminar, dime en una lista corta qué has añadido que yo no te haya pedido y qué te hace dudar de que algo vaya a funcionar en una máquina limpia.

No hagas push ni abras PR. Cierra con commit como manda el proyecto.
```

**Qué salió:** 
Funcionó a la primera en la forma: `.github/workflows/ci.yml` con los cinco trabajos, cada uno con su pregunta y el límite de `image` escritos en comentarios, y `make ci-lint` en el Makefile (commit `ad75e7c`). Resolvió por red los SHA de `actions/checkout`, `actions/setup-node` y `railwayapp/config`, que comprobé uno a uno y coinciden, y declaró permisos mínimos por trabajo. El agente no ejecutó `make ci-lint` ni Docker, y me avisó él solo de que `test` casi seguro fallará en una máquina limpia, porque `make test` levanta `db-test` en el 54411, que ya ocupa el servicio de PostgreSQL. No vio, en cambio, que `make test 2>&1 | tee` sin `shell: bash` no lleva `pipefail` y que un test rojo no pondría el trabajo en rojo (su comentario dice lo contrario). `make ci-lint` salió en silencio con código 0, y `actionlint` tampoco ve ninguno de los dos fallos.

---

## Prompt 3

**Modelo:** Sonnet Medium
**Herramienta:** Claude Code

```
En .github/workflows/ci.yml, el paso "Correr la suite" ejecuta `make test 2>&1 | tee tests.log` sin `shell:`. Por defecto, el shell de un paso solo aplica `set -e` (`-o pipefail` se añade únicamente cuando se escribe `shell: bash`), así que un test en rojo no haría fallar el paso: el código de salida sería el de `tee`. Corrígelo y corrige también el comentario que dice lo contrario. No toques nada más.

No hagas push ni abras PR. Cierra con commit como manda el proyecto.
```

**Qué salió:** 
Funcionó a la primera: añadió `shell: bash` al paso «Correr la suite» y corrigió el comentario que decía lo contrario (commit `ef1128b`, solo `ci.yml`, los SHA y los cinco trabajos intactos). El agente reconoció el fallo, no lo ejecutó (se apoya en la documentación de GitHub sobre el shell por defecto) y `make ci-lint` sigue en silencio con código 0. El efecto real no se ha comprobado en Actions. El diagnóstico lo hice yo al revisar el workflow; el agente solo aplicó la corrección.
