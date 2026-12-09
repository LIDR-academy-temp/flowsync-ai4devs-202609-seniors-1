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
   - **Nada, en el propio PR de entrega (#128).** Los cuatro workflows (`CI`, `revisor`, `chromatic` y `OpenAPI`) se quedaron en `action_required`: un PR que llega desde un fork espera a que alguien con permisos en el repo del curso apruebe sus Actions. Hasta entonces, el pipeline no ha comprobado nada de este cambio. Y cuando las aprueben, `revisor`, `infra-plan` e `infra-apply` se saltarán igualmente, porque el PR viene de un fork (comprobado el 9/12/2026).
