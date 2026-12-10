# Hallazgos

## 1. Cuánto pesa la imagen y qué tuvo que escribir el Dockerfile que mi máquina daba por hecho

- `docker images flowsync-api:local` da 432 MB de disco (100 MB de contenido; `/app` ocupa 116,5 MB, de los que `/app/node_modules` son 115,4 MB), y lo que mi Mac daba por hecho y el Dockerfile tuvo que declarar es la versión de Node (mi Mac tiene v25.9.0 y la imagen lleva 24.23.0), la compilación con `npm run build` y la instalación de producción dentro de `build/` (con `package.json` y lockfile copiados), y un usuario sin privilegios dueño de `/app`; sin `.env` ni `.ts` dentro, pero sí `/app/tests` (los `*.spec.js` compilados) y, pese a `npm ci --omit=dev`, `typescript`, `@adonisjs/assembler` y `@japa/runner`, que llegan como dependencias de `@adonisjs/auth` y de `@japa/api-client`.

## 2. Qué reclamó el contenedor al arrancar sin variables

- Reclamó 12 variables (`NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_KEY`, `APP_URL`, `SESSION_DRIVER`, `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_DATABASE`, con `EnvValidationException: Validation failed for one or more environment variables` y un `Missing environment variable "<nombre>"` por cada una): 2 son secreto (`APP_KEY` y `DB_PASSWORD`) y 10 son configuración; `backend/.env` tiene 14, las 12 más `TZ` y `DB_RO_PASSWORD`, que la aplicación no reclama (`DB_RO_PASSWORD` solo la lee el Makefile y sí es un secreto).

## 3. Qué NO comprueba el pipeline

- Ninguno de los cinco trabajos de `ci.yml` afirma que la imagen arranque (`image` solo la construye; que responde `{"hello":"world"}` y llega a la base lo medí a mano con `make image-run`), que no lleve secretos ni dependencias de desarrollo dentro, ni que el workflow funcione en GitHub (aún no ha corrido: la suite pasó 69 de 69 solo en una simulación local), ni que `infra-plan` e `infra-apply` hagan algo (no existe `.railway/` ni `RAILWAY_TOKEN`), ni nada del frontend; y `make ci-lint` salió con 0 con el choque entre `make test` y compose en el 54411 dentro de `ci.yml`, así que actionlint valida la sintaxis y no que el pipeline funcione, y CI usa `DB_EXTERNA` y nunca ejercita el camino de compose que sí usa `make test` en local.
