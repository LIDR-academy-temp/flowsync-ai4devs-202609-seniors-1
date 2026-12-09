# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que importa es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuánto pesa tu imagen y qué tuvo que escribir el Dockerfile que tu máquina daba por hecho

- La imagen pesa 388 MB en disco y 81,5 MB de contenido (`docker images`): unos 262 MB son la base `node:24-alpine`, 124 MB las dependencias de producción y solo 1,2 MB mi `build/`. Lo que el Dockerfile tuvo que declarar y mi portátil daba por hecho fue Node 24, el `npm ci` dos veces (con todo para compilar y con `--omit=dev` para ejecutar, con el `package-lock.json` copiado dentro de `build/`), un usuario `node` sin privilegios y su `chown`; no hizo falta ninguna dependencia del sistema, y no viaja ningún `.env` (0 ficheros `.env*` dentro de la imagen). Tampoco quedó limpia: `typescript`, `@japa/runner` y `@adonisjs/assembler` están dentro aunque son `devDependencies`, porque las arrastran dependencias de producción, y el JS de `tests/` viaja en `build/`.

## 2. Qué reclamó el contenedor al arrancar sin variables

- Reclamó 12: `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_KEY`, `APP_URL`, `SESSION_DRIVER`, `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD` y `DB_DATABASE` (las 13 de mi `backend/.env` menos `TZ`, que la app no exige). Son secretos `APP_KEY` y `DB_PASSWORD` (su conocimiento da acceso, y son justo las dos que `start/env.ts` declara con `Env.schema.secret()`); las otras 10 son configuración, incluidos `DB_USER`, `DB_HOST` y `DB_DATABASE`, que sin la contraseña no dan acceso aunque digan dónde está la base.

## 3. Qué NO comprueba tu pipeline

- No comprueba que `test` funcione en una máquina limpia (el servicio de PostgreSQL ocupa el 54411 y `make test` levanta además `db-test` en ese mismo puerto, así que probablemente falle con «port is already allocated»; no lo he ejecutado en Actions), ni que un test rojo ponga el trabajo en rojo (al agente se le escapó el `pipefail` y lo corregí con `shell: bash`, también sin ejecutarlo en Actions); tampoco que la imagen arranque o llegue a la base (`image` solo la construye), ni que el pipeline corra al fusionar (solo escucha pull requests, sin `push` a `main`), ni que los dos trabajos de infraestructura hayan corrido alguna vez (no hay token y mi cambio no toca `.railway/`); y `make ci-lint` salió en silencio con código 0 sin ver ninguno de los dos primeros fallos, porque `actionlint` valida la sintaxis y no el comportamiento; y en mi propio PR el pipeline ni siquiera corrió: las cuatro ejecuciones quedaron en `action_required`, esperando aprobación, así que no hay ningún resultado de Actions que contradiga o confirme lo anterior.
