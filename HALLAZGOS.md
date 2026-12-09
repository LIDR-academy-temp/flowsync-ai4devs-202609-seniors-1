# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. **Cuánto pesa tu imagen y qué tuvo que escribir el Dockerfile que tu máquina daba por hecho.** Una dependencia del sistema, una versión, un paso de construcción: lo que en tu portátil ya estaba y en una máquina vacía hubo que declarar.
La imagen ocupa 382MB. Puesto que la instalación y compilación ocurre dentro de la etapa de build. Únicamente hace falta Docker y GNU Make
## 2. **Qué reclamó el contenedor al arrancar sin variables.** La lista literal, cuántas son, y cuáles de ellas son un **secreto** (su conocimiento da acceso) y cuáles **configuración** (si aparecieran en un registro público no pasaría nada). Es la clasificación de la lección de secretos, aplicada a tu lista real.
```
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
```
## 3. **Qué NO comprueba tu pipeline.** Una lista corta e incómoda: lo que ninguno de los cinco trabajos afirma. Es la columna de la derecha de la tabla que leíste, rellena para el tuyo.
Que la app 
1. Que la app arranca
2. Que la app funciona contra una DB
3. Que `.env` no va en la imagen, ni tampoco lo hacen user/passwords/IPs hardcodeados
4. Que la imagen sea segura, con `npm audit`
5. Que pasa el lint de backend
6. Que el contrato de la API está al día
