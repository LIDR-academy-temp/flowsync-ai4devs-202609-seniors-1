# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuánto pesa tu imagen y qué tuvo que escribir el Dockerfile que tu máquina daba por hecho
Una dependencia del sistema, una versión, un paso de construcción: lo que en tu portátil ya estaba y en una máquina vacía hubo que declarar.

El peso de la imagen: flowsync-api:local: 292 MB en disco (DISK USAGE), 64 MB de contenido comprimido (CONTENT SIZE)
Dockerfile tuvo que instalar una imagen base de node: node:24-slim 

## 2. Qué reclamó el contenedor al arrancar sin variables
La lista literal, cuántas son, y cuáles de ellas son un secreto (su conocimiento da acceso) y cuáles configuración (si aparecieran en un registro público no pasaría nada). Es la clasificación de la lección de secretos, aplicada a tu lista real

Lista literal:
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

Son 12 variables: 2 secretos y 10 de configuración.

Secretos (2): 
- DB_PASSWORD: permite entrar a la base de datos.
- APP_KEY: es la clave con la que AdonisJS cifra y firma datos, como las cookies. Quien la tenga podría falsificar cookies firmadas o descifrar datos cifrados por la app y, según cómo se manejen las sesiones, suplantar usuarios.

## 3. Qué NO comprueba tu pipeline
Una lista corta e incómoda: lo que ninguno de los cinco trabajos afirma. Es la columna de la derecha de la tabla que leíste, rellena para el tuyo.

Confirmado, make ci-lint no responde nada
No comprueba que la imagen arranque. Tampoco mira nada del frontend

