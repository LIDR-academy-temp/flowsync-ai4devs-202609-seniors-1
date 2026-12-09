# Hallazgos

Las tres líneas del ejercicio, una por punto, con lo medido y no con lo supuesto.

## 1. Cuánto pesa la imagen y qué tuvo que declarar el Dockerfile que mi máquina daba por hecho

- `flowsync-api:local` pesa **388 MB** según `docker images`. Lo que mi portátil ya tenía y el Dockerfile tuvo que declarar: **la versión de Node 24**, que el proyecto no fija en ningún sitio; **el paso de compilación** `npm run build`, que en local no hace falta porque `node ace serve` ejecuta el TypeScript al vuelo; y **un usuario sin privilegios** (`USER node`), porque en el portátil la aplicación ya corría con mi usuario. Además, `typescript` acaba en la imagen final aunque se instale con `--omit=dev`: no lo pide el proyecto directamente, sino `@adonisjs/auth`, que sí es una dependencia de producción.

## 2. Qué reclamó el contenedor al arrancar sin variables

- `docker run --rm flowsync-api:local` murió en menos de un segundo reclamando **12 variables**:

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

 ⁃ at new EnvValidator (node_modules/@adonisjs/env/build/index.js:127:17)
 ⁃ at Env.rules (node_modules/@adonisjs/env/build/index.js:221:10)
 ⁃ at Env.create (node_modules/@adonisjs/env/build/index.js:205:23)
 ⁃ (async file://start/env.js:2:16)
```

- **2 son secretos**: `APP_KEY`, que firma y cifra, y `DB_PASSWORD`, que da acceso a la base.
- **Las otras 10 son configuración.** Comparada con `backend/.env` (14 variables), la imagen no pedía `TZ` ni `DB_RO_PASSWORD`. Esta última es un secreto que la aplicación no lee, pero `make image-run` lo mete igualmente en el entorno del contenedor al pasarle el `.env` entero con `--env-file`.

## 3. Qué NO comprueba mi pipeline

- Mi pipeline no comprueba que la imagen **arranque**, solo que se construye; los tests corren sobre el código fuente, no sobre lo que lleva la imagen. Nadie revisa tipos ni lint del backend, y el frontend no entra en el pipeline. No se prueban los `down` de las migraciones ni migraciones con datos reales, porque la base de CI nace vacía. `infra-plan` e `infra-apply` **no han corrido nunca**: no hay `.railway/` ni `RAILWAY_TOKEN`, y que salgan en verde no significa que haya un plan. `actionlint` solo revisa que el YAML esté bien escrito, no que los secretos existan. Y el workflow solo se ha validado en local, nunca en GitHub.
