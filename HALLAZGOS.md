# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuánto pesa tu imagen y qué tuvo que escribir el Dockerfile que tu máquina daba por hecho. 

Una dependencia del sistema, una versión, un paso de construcción: lo que en tu portátil ya estaba y en una máquina vacía hubo que declarar.

- Content size: 71.1MB, Disk usage: 315MB. Ha forzado a utilizar la versión 24 de node (alpine) que es más ligera. --legacy-peer-deps para dejar fuera las dependencias de desarrollo, y NODE_ENV=production en el Makefile, porque sin pino-pretty no arranca en development. No hizo falta ninguna dependencia del sistema.

## 2. Qué reclamó el contenedor al arrancar sin variables. 

La lista literal, cuántas son, y cuáles de ellas son un secreto (su conocimiento da acceso) y cuáles configuración (si aparecieran en un registro público no pasaría nada). Es la clasificación de la lección de secretos, aplicada a tu lista real.

```
$ docker run --rm flowsync-api:local
EnvValidationException: Validation failed for one or more environment variables
    at new EnvValidator (file:///app/node_modules/@adonisjs/env/build/index.js:127:17)
    at Env.rules (file:///app/node_modules/@adonisjs/env/build/index.js:221:10)
    at Env.create (file:///app/node_modules/@adonisjs/env/build/index.js:205:23)
    at async file:///app/start/env.js:2:16 {
  status: 500,
  code: 'E_INVALID_ENV_VARIABLES',
  help: '- Missing environment variable "NODE_ENV"\n' +
    '- Missing environment variable "PORT"\n' +
    '- Missing environment variable "HOST"\n' +
    '- Missing environment variable "LOG_LEVEL"\n' +
    '- Missing environment variable "APP_KEY"\n' +
    '- Missing environment variable "APP_URL"\n' +
    '- Missing environment variable "SESSION_DRIVER"\n' +
    '- Missing environment variable "DB_HOST"\n' +
    '- Missing environment variable "DB_PORT"\n' +
    '- Missing environment variable "DB_USER"\n' +
    '- Missing environment variable "DB_PASSWORD"\n' +
    '- Missing environment variable "DB_DATABASE"'
}
```
- Secretos (2): APP_KEY (con ella se descifra y se falsifica lo que la aplicación cifra) y DB_PASSWORD.
- Configuración (10): NODE_ENV, PORT, HOST, LOG_LEVEL, APP_URL, SESSION_DRIVER, DB_HOST, DB_PORT, DB_USER y DB_DATABASE. Publicadas no dan acceso por sí solas.


## 3. Qué NO comprueba tu pipeline. 

Una lista corta e incómoda: lo que ninguno de los cinco trabajos afirma. Es la columna de la derecha de la tabla que leíste, rellena para el tuyo.

- Que la imagen arranque: image solo la construye.
- Que arranque con la configuración de producción o llegue a su base de datos.
- Que las migraciones funcionen sobre datos que ya existen, o que se puedan deshacer: test solo migra una base vacía.
- Que la aplicación desplegada responda: infra-apply aplica configuración y no pregunta nada después.
- El frontend: ninguno de los cinco lo toca.
- Y lo más incómodo, no he probado el WF en el Github, o sea que no puedo afirmar nada realmente.

