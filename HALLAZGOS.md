# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuánto pesa tu imagen y qué tuvo que escribir el Dockerfile que tu máquina daba por hecho.

- La imagen `flowsync-api:local` ocupa 252 MB; tuve que declarar Node.js 24 Alpine, instalar las dependencias con `npm ci`, compilar con `npm run build` y preparar una segunda etapa con solo la aplicación compilada y las dependencias de producción, en lugar de depender de mi entorno local.

## 2. Qué reclamó el contenedor al arrancar sin variables

- Al arrancar sin configuración, AdonisJS reclamó 12 variables: `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_KEY`, `APP_URL`, `SESSION_DRIVER`, `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD` y `DB_DATABASE`; considero secretos `APP_KEY` y `DB_PASSWORD` (y potencialmente `DB_USER` junto con la contraseña), mientras que las demás son principalmente configuración, aunque algunas pueden revelar información interna.


## 3. Qué NO comprueba tu pipeline

- Aunque `make ci-lint` pasó y los 69 tests del backend terminaron correctamente en local, el pipeline no comprueba que la imagen arranque y responda HTTP, ni ejecuta los tests del frontend o pruebas de navegador; tampoco he verificado los cinco trabajos en GitHub Actions ni la ejecución real de los planes y aplicaciones de infraestructura.
