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

**Modelo:** Opus 5.5 xHigh
**Herramienta:** Claude Code

```
No ejecutes commit ni comandos de git salvo que yo te lo indique. 

Escribe un fichero backend/Dockerfile multicapa con estas caracteristicas:
- En la primera etapa, la de construccion, la misma línea de Node que exige el proyecto (24), npm ci con todas las dependencias y npm run build, que en AdonisJS deja la aplicación compilada en build/
- En la etapa final, una imagen base de Node 24 lo más pequeña posible, solo build/, y dentro de build/ las dependencias de producción (npm ci --omit=dev), que es como el propio framework documenta su despliegue
Importante: Ni el código fuente, ni las dependencias de desarrollo, ni ningún .env viajan a la imagen final
- Corre como usuario sin privilegios, expone el 3333 y arranca con node bin/server.js. Importante que no haya ninguna variable de entorno con valor dentro del Dockerfile: la configuración entra al arrancar el contenedor, no al construir la imagen.

Escribe ademas un backend/.dockerignore que deja fuera node_modules, build, tmp y cualquier .env.

Y escribe ademas tres atajos en el Makefile del raiz, con estos nombres y no otros:
- image construye la imagen con la etiqueta flowsync-api:local
- image-run la arranca en segundo plano con el nombre de contenedor flowsync-api-local, publicando el puerto IMAGE_PORT (por defecto 3334) sobre el 3333 del contenedor, pasándole backend/.env como fichero de entorno y forzando encima tres valores (HOST=0.0.0.0 y DB_HOST=host.docker.internal, porque dentro del contenedor localhost es el propio contenedor, y APP_URL=http://localhost:<IMAGE_PORT>, porque Docker no expande el ${HOST}:${PORT} que ese fichero usa), y termina con un curl -s a la raíz del puerto publicado
image-stop para y borra el contenedor

```

**Qué salió:** (opcional, una línea) Indica "Confirmado que npm ci --omit=dev aún deja instalados typescript, pino-pretty, @adonisjs/assembler y @japa/* (116 MB), y --omit=optional elimina 64 MB más. Antes de usarlo, compruebo que no se pierda nada necesario en ejecución y qué bases siguen mantenidas.". Tambien que "Distroless/nodejs24-debian13 queda elegida: es la de Node 24.24 y pesa menos que node:24-alpine". Tambien que "He creado backend/Dockerfile y backend/.dockerignore, y make image, make image-run y make image-stop funcionan: la raíz responde {"hello":"world"} en el 3334 y en otro puerto. Pero el contenedor no llega a la base de desarrollo, así que cualquier ruta que la use (el login, por ejemplo) da 500. El motivo es que compose.yaml publica db solo en 127.0.0.1, para proteger la copia de producción. Con Docker nativo en Linux o WSL, como aquí, un contenedor no llega a ese puerto. No lo he tocado"


## Prompt 2

**Modelo:** Opus 5.5 xHigh
**Herramienta:** Claude Code

```
Crea .github/workflows/ci.yml y añade el atajo ci-lint al Makefile de la raíz.

Antes de escribir:
- Lee Makefile, backend/.env.test, backend/start/env.ts, .github/workflows/openapi.yml y .railway/, y sigue sus convenciones.
- Comprueba cuál es la rama principal y qué versiones de Node y gestor de paquetes usa el proyecto.
- Si algo contradice este encargo, dímelo antes de improvisar.

Atajo ci-lint en el Makefile:
- Valida todos los workflows de .github/workflows/ con actionlint, sin instalar nada.
- Usa la imagen oficial rhysd/actionlint:1.7.12, montando la raíz del repositorio y con -color.
- Decláralo en .PHONY.

El workflow tiene exactamente cinco trabajos. Pon sobre cada uno un comentario con la pregunta que responde.

Trabajo test: ¿la suite del backend pasa en una máquina limpia?
- PostgreSQL como contenedor de servicio con la imagen pgvector/pgvector:pg17, puerto 54411 del host al 5432 del contenedor.
- Usuario flowsync, contraseña flowsync, base flowsync_test, con healthcheck para esperar a que esté sano.
- Ejecuta exactamente make test. Ningún node ace a mano.
- Las variables que exige backend/start/env.ts y no están en .env.test van en el entorno del trabajo, como en openapi.yml. Usa solo valores de prueba, nunca secretos reales.
- Publica el recuento de tests en $GITHUB_STEP_SUMMARY, también si fallan.
- Si capturas la salida con tee, usa pipefail para que un fallo de make test siga haciendo fallar el trabajo.
- Si no se puede leer el recuento, dilo en el resumen; no inventes un cero.

Trabajo image: ¿el artefacto se puede fabricar desde cero?
- Ejecuta make image, sin arrancar el contenedor.
- Escribe en un comentario ese límite: el trabajo afirma que la imagen se construye, no que arranque.

Trabajo lint-workflows: ¿los propios archivos del pipeline son válidos?
- Ejecuta make ci-lint.

Trabajo infra-plan: ¿qué cambiaría en la infraestructura si este cambio se fusiona?
- Solo en pull requests abiertos que toquen .railway/** y vengan del propio repositorio, no de un fork, porque un fork no recibe los secretos.
- Usa la acción oficial railwayapp/config en su versión v1.2.0, con command: plan y el token del secreto RAILWAY_TOKEN.
- El plan debe publicarse como comentario del pull request.

Trabajo infra-apply: aplica ese mismo plan.
- Igual que el anterior, pero con command: apply.
- Solo cuando el pull request se fusiona (closed y merged == true), nunca si se cierra sin fusionar.
- Haz checkout de github.event.pull_request.merge_commit_sha.

Reglas para todo el archivo:
- Permisos mínimos declarados en cada trabajo. Nunca write-all.
- Para los permisos de Railway, consulta el README de la acción en v1.2.0 y justifica cada permiso de escritura en un comentario.
- Cada acción de terceros, incluidas las de actions/*, fijada a su SHA de commit completo, con la etiqueta de versión en un comentario al lado.
- Resuelve los SHA por red (git ls-remote o gh api), no de memoria. Si la etiqueta es anotada, usa el SHA del commit (^{}), no el del objeto de la etiqueta.
- test, image y lint-workflows en paralelo, sin needs entre ellos.
- Si llega otro push a la misma rama, se cancela la ejecución anterior.

Cuidado con esto:
- No pongas paths: .railway/** en el disparador del workflow, porque impediría que test, image y lint-workflows corran en los demás cambios.
- Filtra dentro de los trabajos de infraestructura, sin crear un sexto trabajo. Contempla pull requests con muchos archivos (paginación).
- infra-apply necesita el tipo closed en pull_request. Al cerrar un pull request no deben correr test, image, lint-workflows ni infra-plan.
- Un infra-apply en curso nunca debe cancelarse a medias. Su grupo de concurrency no puede coincidir con el del push a la rama principal que provoca la fusión.

Verificación:
- Ejecuta make ci-lint y corrige todo lo que señale.
- Ejecuta make test y make image si el entorno lo permite.
- No ejecutes ningún plan ni apply real de Railway, y no hagas commit ni push.

```

**Qué salió:** (opcional, una línea) Pregunta "En el trabajo `test` pides un contenedor de servicio en el puerto 54411 y ejecutar exactamente `make test`. Pero `make test` levanta con Docker Compose su propio `db-test` en ese mismo puerto, así que falla siempre con «port is already allocated» (lo he reproducido). ¿Cómo lo resuelvo?" Contesto "Servicio y variable (Recommended)". Pregunta "El encargo dice que `infra-apply` corre cuando un pull request se fusiona, sin decir en qué rama. Tal cual, fusionar en una rama que no sea `main` también aplicaría cambios a la infraestructura real. ¿Limito `infra-plan` e `infra-apply` a los pull requests contra `main`?" Contesto "Solo contra main (Recommended)"




