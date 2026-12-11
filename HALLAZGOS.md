# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuánto pesa tu imagen y qué tuvo que escribir el Dockerfile que tu máquina daba por hecho


- La imagen ocupa 379 MB en disco (80,4 MB de contenido) sobre `node:24-alpine`, y el Dockerfile tuvo que escribir tres cosas que mi máquina daba por hechas: la versión de Node (yo tengo la 26 y la imagen fija la 24), el paso de compilación (`npm run build`, que en local nunca corro) y los permisos de lectura: mi `package.json` está en `600` y yo lo leo por ser su dueño, pero el usuario `node` del contenedor no podía, la primera imagen murió con `Cannot read package config /app/package.json: permission denied` e hizo falta un segundo prompt para añadir `chmod -R a+rX`.

## 2. Qué reclamó el contenedor al arrancar sin variables


- Murió con `EnvValidationException: Validation failed for one or more environment variables` y reclamó 12: `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_KEY`, `APP_URL`, `SESSION_DRIVER`, `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD` y `DB_DATABASE`; dos son secretos (`APP_KEY` y `DB_PASSWORD`, quien las conoce firma como la aplicación o entra en la base) y las otras diez son configuración; mi `backend/.env` trae esas 12 más `TZ`, que la aplicación no reclama.

## 3. Qué NO comprueba tu pipeline


- No comprueba que la imagen arranque (solo que se construye: el fallo de permisos del punto 1 habría pasado en verde), ni nada del frontend, ni el lint del backend, ni que el despliegue responda después de `infra-apply`; los dos trabajos de infraestructura no han corrido nunca (sin token ni `.railway/`), el SHA fijado de `railwayapp/config` no cubre las acciones que esa acción usa por dentro por etiqueta, y `actionlint` valida la sintaxis, no el comportamiento: el choque del puerto 54411 entre `make test` y el contenedor de servicio no lo vio.
