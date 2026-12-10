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

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Crea un backend/Dockerfile multietapa y un backend/.dockerignore. - Utiliza Node 24 en ambas etapas del Dockerfile. En la primera, instala todas las dependencias con 'npm ci' y compila la aplicación con' npm run build'.
- Para la segunda etapa, utiliza una imagen de Node 24 lo más ligera posible. Copia únicamente el contenido de build/ e instala las dependencias de producción con 'npm ci --omit=dev'.
- Asegúrate de que la imagen final no contiene el código fuente original, dependencias de desarrollo ni archivos .env.
- Ejecuta la aplicación con un usuario sin privilegios, expón el puerto 3333 y utiliza node bin/server.js como comando de arranque.
- No asignes valores a las variables de entorno en el Dockerfile. Pásalas al arrancar el contenedor, no al cosntruir la imagen.
- Excluye del contexto de construcción node_modules, build, tmp y cualquier archivo .env mediante el .dockerignore.
```

**Qué salió:** Creó `backend/Dockerfile` (dos etapas `node:24-alpine`, usuario `node`, sin `ENV`) y `backend/.dockerignore`. Construí la imagen y comprobé que no lleva `.env` ni `.ts` y que arranca con las variables pasadas en ejecución. Funcionó a la primera.

## Prompt 2

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Añade tres atajos al Makefile de la raíz del proyecto con los siguientes nombres y funcionalidades:
- image: construye la imagen Docker del backend con la etiqueta flowsync-api:local.
- image-run: arranca la imagen en segundo plano con el nombre de contenedor flowsync-api-local. Mapea el puerto IMAGE_PORT (3334 por defecto) al puerto 3333 del contenedor. Carga las variables de entorno desde backend/.env y sobrescribe las siguientes:
  - HOST=0.0.0.0
  - DB_HOST=host.docker.internal
  - APP_URL=http://localhost:$(IMAGE_PORT)
  Al finalizar, ejecuta un curl -s contra la raíz de la aplicación en el puerto publicado. Asegúrate de que el contenedor puede acceder a la base de datos del host también en Linux.

- image-stop: detiene y elimina el contenedor flowsync-api-local.

Respeta los nombres de los tres targets y permite sobrescribir IMAGE_PORT al ejecutar el comando.
```

**Qué salió:** Añadió `image`, `image-run` e `image-stop` al Makefile; el ciclo build/run/curl/stop funciona. En Linux el contenedor no llega a la base: `db` solo publica en `127.0.0.1` y `host.docker.internal` apunta a docker0 (ECONNREFUSED). Se decidió dejarlo y documentarlo en el Makefile y en `CLAUDE.md`.

## Prompt 3

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Compara la salida de " docker run --rm flowsync-api:local" con las variables que de backend/.env
```

**Qué salió:** Comparó las 12 variables que exige la imagen (el error de `EnvValidationException`) con las claves de `backend/.env`, sin mostrar valores: están todas, con valor, y solo sobra `TZ`. Funcionó a la primera.

## Prompt 4

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Crea el workflow .github/workflows/ci.yml y añade el atajo ci-lint al Makefile de la raíz. El atajo ci-lint debe validar todos los workflows de .github/workflows/ utilizando la imagen oficial de Docker rhysd/actionlint:1.7.12. Monta la raíz del repositorio y utiliza la opción -color. No instales actionlint en la máquina. Define los siguientes cinco jobs en el workflow:
- test: ejecuta make test en un entorno limpio. Configura PostgreSQL como servicio utilizando la imagen pgvector/pgvector:pg17, con el puerto 54411, usuario flowsync, contraseña flowsync y base de datos flowsync_test. Añade un health check para garantizar que PostgreSQL está disponible antes de ejecutar los tests. Revisa backend/start/env.ts y define las variables de entorno obligatorias que no estén en backend/.env.test. Utiliza openapi.yml como referencia. No ejecutes comandos de AdonisJS directamente.
- image: ejecuta make image para comprobar que la imagen Docker se construye correctamente. No arranques el contenedor. Deja un comentario indicando que este job valida la construcción de la imagen, pero no su ejecución.
- lint-workflows: ejecuta make ci-lint.
- infra-plan: ejecuta únicamente en pull requests del propio repositorio que incluyan cambios en .railway/**. Utiliza la acción oficial railwayapp/config en su versión v1.2.0 con command: plan y el secreto RAILWAY_TOKEN. Publica el plan como comentario del pull request. Excluye los pull requests procedentes de forks.
- infra-apply: aplica los cambios de infraestructura utilizando la misma acción con command: apply. Ejecuta este job únicamente cuando se haya fusionado un pull request que incluya cambios en .railway/**.
Ten en cuenta también lo siguiente:
- Define los permisos mínimos necesarios a nivel de cada job. No utilices write-all.
- Fija todas las acciones externas a su SHA de commit completo y añade un comentario con la versión correspondiente. Consulta los repositorios originales para obtener y verificar los SHA.
- Ejecuta test, image y lint-workflows en paralelo.
- Configura la concurrencia para cancelar las ejecuciones anteriores cuando llegue un nuevo push a la misma rama.
- Publica el número de tests ejecutados en el resumen del workflow mediante GITHUB_STEP_SUMMARY, no únicamente en los logs.
```

**Qué salió:** Creó `.github/workflows/ci.yml` con los cinco jobs y el atajo `ci-lint` (pasa `make ci-lint`, incluidos los workflows previos). Para que `make test` conviva con el servicio de PostgreSQL en el 54411 hubo que añadir `DB_EXTERNA` a `db-up`, algo que el prompt no pedía. No se ha podido ejecutar en GitHub: se probó con actionlint y simulando `test` en local. Funcionó a la primera.

## Prompt 5

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Comprueba todos estos puntos "

La imagen final no lleva el código fuente ni las dependencias de desarrollo. Si pesa lo mismo que tu carpeta de trabajo, la segunda etapa se está copiando todo.

Ningún .env viajó dentro, y ninguna variable tiene valor escrito en el Dockerfile. Ese es el fallo que más caro sale y no lo canta nadie.

Tienes el mensaje literal del arranque sin variables, copiado entero. Es el dato del ejercicio, y reconstruirlo de memoria no vale.

make ci-lint se queda en silencio con código 0. Si canta, apunta lo que dijo: eso también es entrega.

Cada acción de terceros está fijada a su SHA completo, resuelto por red y no de memoria. Una etiqueta de versión se puede mover debajo de ti.

La tercera línea nombra cosas concretas que tu pipeline no comprueba, no «faltan cosas».

"
```

**Qué salió:** Comprobó los seis puntos con evidencia nueva. Cuatro estaban bien (sin `.env`, sin `ENV`/`ARG`, `ci-lint` con código 0, SHA verificados por red). Dos no: faltaba el mensaje literal en `HALLAZGOS.md` y la afirmación de «sin dependencias de desarrollo» era falsa (hay 8 de 16). Se corrigió `HALLAZGOS.md`.
