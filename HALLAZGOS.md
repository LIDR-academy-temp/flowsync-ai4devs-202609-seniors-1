# Hallazgos

# Hallazgos — FlowSync (`pipeline-ds`)

## 1. Peso de la imagen y lo que el entorno daba por hecho
- **Tamaño de `flowsync-api:local` (`0adf70e101db`):** `388MB` de uso en disco (`81.5MB` de tamaño de contenido / `CONTENT SIZE`).
- **Qué tuvo que quedar explícito en el Dockerfile y en la ejecución:**
  - **Versión de Node.js y base mínima:** Fijar `node:24-alpine` en ambas etapas (build y runtime), ya que el proyecto exige Node 24+ y en el host ya estaba instalado.
  - **Compilación y dependencias de producción por separado:** Instalar todas las dependencias con `npm ci` y compilar (`npm run build` / `node ace build`) en la etapa de construcción, y copiar solo `build/` a la etapa final con `npm ci --omit=dev` (dejando fuera código fuente `.ts`, dependencias de desarrollo y cualquier `.env` vía `backend/.dockerignore`, aunque `build/` incluya `tests/` y `database/factories` compilados por AdonisJS).
  - **Usuario no root y orden de permisos:** Instalar dependencias de runtime como `root` para evitar fallos de permisos y cambiar al usuario `node` (`uid=1000`) antes de ejecutar `node bin/server.js`, de modo que el proceso pueda leer pero no modificar los archivos.
  - **Resolución de red entre contenedor y host:** En el host la base de datos de desarrollo corre en Docker/puerto `54410` (y en Linux suele escuchar en `127.0.0.1`), mientras que dentro del contenedor `localhost` apunta al propio contenedor; por ello `make image-run` fuerza `HOST=0.0.0.0`, `DB_HOST=host.docker.internal` (con `--add-host=host.docker.internal:host-gateway` para compatibilidad en Linux) y `APP_URL=http://localhost:<IMAGE_PORT>`, además de usar `--retry-all-errors` en `curl` para absorber conexiones vacías (error 52) durante el arranque.

## 2. Arranque sin variables: salida literal, conteo y clasificación
- **Salida literal al ejecutar `docker run --rm flowsync-api:local` sin variables:**
  ```text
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

Total reclamado: 12 variables de entorno.

Clasificación (secreto vs. configuración):

Secreto (su conocimiento o exposición da acceso o compromete credenciales/claves):

APP_KEY: clave criptográfica de la aplicación (cifrado/firma de sesiones y tokens).

DB_PASSWORD: contraseña de acceso a la base de datos.

(Nota del pipeline de infra: RAILWAY_TOKEN también es secreto de despliegue, aunque no forma parte de estas 12 variables de arranque de la API).

Configuración (parámetros operativos o de entorno; si aparecen en un registro público no comprometen por sí solos el acceso):

NODE_ENV, PORT, HOST, LOG_LEVEL, APP_URL, SESSION_DRIVER, DB_HOST, DB_PORT, DB_USER, DB_DATABASE

## 3. Qué NO comprueba el pipeline (ci.yml + make ci-lint)
Arranque real ni salud en runtime de la imagen: El job image solo valida que make image construya la imagen (flowsync-api:local); no arranca el contenedor ni verifica endpoints (como /) o conexión real a base de datos en ejecución.

Ejecución efectiva del workflow en GitHub Actions y jobs de infraestructura: Al haber quedado commiteado en 8c1a67f y pendiente de correr/aprobarse en GitHub (y sin .railway/ ni RAILWAY_TOKEN configurados, además de omitirse en PRs desde fork), infra-plan e infra-apply no se han probado ni ejecutado en un entorno real con secretos.

Migraciones destructivas, rollback o estado de datos en producción: make test (make -o db-up test con servicio pgvector/pgvector:pg17 en 54411) valida las pruebas del backend en un entorno limpio de test, pero no comprueba reversibilidad de migraciones, pérdida de datos ni recuperación ante fallos en producción.

Transitive/sub-acciones internas de terceros: Aunque las acciones directas (actions/checkout v7.0.1, actions/setup-node v7.2.0, railwayapp/config v1.2.0) están fijadas a SHA completo, las acciones internas que railwayapp/config invoca por debajo no se auditan ni fijan desde este workflow.

Seguridad a nivel de aplicación, carga/rendimiento ni frontend: No ejecuta análisis de vulnerabilidades de dependencias/contenedores, pruebas de carga ni la suite/compilación del frontend/.
