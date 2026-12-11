# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuánto pesa tu imagen y qué tuvo que escribir el Dockerfile que tu máquina daba por hecho.

- Imagen pesa 80.9MB, pero en disco ocupa 385MB.

## 2. Qué reclamó el contenedor al arrancar sin variables

- Reclamó 12 variables en total ("NODE_ENV" "PORT" "HOST" "LOG_LEVEL" "APP_KEY" "APP_URL" "SESSION_DRIVER" "DB_HOST" "DB_PORT" "DB_USER" "DB_PASSWORD" "DB_DATABASE"). 
- Son secretos puros 2 (APP_KEY y DB_PASSWORD), aunque yo considero otras 3 como secreto (DB_USER y DB_DATABASE y DB_HOST). Total 5
- 7 son configuraciones

Mensaje literal de la ejecución:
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

 ⁃ at new EnvValidator (node_modules/@adonisjs/env/build/index.js:127:17)
```

## 3. Qué NO comprueba tu pipeline.

- Nada que no esté en las pruebas.
- Que la imagene generada arranque
- Que los worklows realmente hagan lo que se espera de ellos
- infra-plan: No comprueba nada, deja comentarios en el PR. Avisa de que cambios habrá, pero no comprueba nada.
- infra-aply: No comprueba nada, trata de aplicar nueva infraestructura.
