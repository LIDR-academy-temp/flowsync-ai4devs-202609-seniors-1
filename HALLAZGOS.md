# Hallazgos

Las tres líneas del ejercicio, una por cada punto de abajo. Todo lo de aquí está medido en esta
máquina o leído en el repositorio, no supuesto. Lo que no he podido comprobar lo digo.

## 1. Cuánto pesa la imagen y qué tuvo que escribir el Dockerfile que mi máquina daba por hecho

- `flowsync-api:local` ocupa **388 MB en disco** (81,5 MB de contenido comprimido); de eso, la capa de `npm ci --omit=dev` son 124 MB (`node_modules`: 115,8 MB) y el código compilado de `build/` solo 1,2 MB, así que el peso es el runtime y las dependencias, no la aplicación. Lo que mi portátil tenía puesto sin que nadie lo declarase y el Dockerfile tuvo que escribir: **la versión de Node** (mi máquina tiene la 24.21.0 y el backend no la fija en ningún sitio, ni `engines` ni `.nvmrc`; ahora está en `FROM node:24-alpine`, que además es flotante: la imagen trajo la 24.24.0); **el paso de compilación** (en local el backend corre desde el TypeScript con `node ace serve`, en la imagen hay que hacer `npm run build`, y `build/` trae dentro su propio `package.json` y lockfile, sin lo cual la segunda etapa no podría hacer `npm ci --omit=dev`); y **qué dejar fuera** (`node_modules`, `build`, `tmp` y todos los `.env` que en mi disco están, vía `.dockerignore`). Dependencias del sistema: **ninguna**, no hay ni un `apk add`; `pg` es JS puro y el único binario nativo es `@ast-grep/napi`, cuya variante `musl` eligió npm solo.

  Comprobado abriendo la imagen entera (`docker export`), no suponiendo: **no lleva código fuente** (cero `.ts` que no sean `.d.ts`, ni `eslint.config` ni `tsconfig.json`) y no se copió todo: pesa 388 MB frente a los 192 MB de mi carpeta `backend/` (908 KB sin `node_modules`), la diferencia es la base Alpine con Node. **Pero tampoco está limpia de dependencias de desarrollo**: 8 de las 16 `devDependencies` del `package.json` están dentro (`@adonisjs/assembler`, `@japa/assert`, `@japa/runner`, `@japa/plugin-adonisjs`, `@types/node`, `pino-pretty`, `typescript` y `youch`), porque `npm ci --omit=dev` las instala cuando las exige una dependencia de producción o sus `peerDependencies` (el assembler lo arrastra `@adonisjs/auth`, `@japa/assert` lo arrastra `@japa/api-client`, que el proyecto tiene en `dependencies`). Las otras 8 (`eslint`, `prettier`, `hot-hook`, etc.) no están.

## 2. Qué reclamó el contenedor al arrancar sin variables

- Con `docker run --rm flowsync-api:local` reclamó **12 variables**: `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_KEY`, `APP_URL`, `SESSION_DRIVER`, `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_DATABASE`. **Dos son secretos** (saber su valor da acceso): `APP_KEY`, que firma y cifra sesiones y cookies, y `DB_PASSWORD`; son justo las dos que `backend/start/env.ts` declara con `Env.schema.secret()`. **Las otras diez son configuración** (en un registro público no pasaría nada): `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_URL`, `SESSION_DRIVER`, `DB_PORT`, `DB_USER`, `DB_DATABASE` y `DB_HOST`. Dos matices: `DB_HOST`, `DB_USER` y `DB_DATABASE` no abren nada sin la contraseña, pero juntas dicen dónde está la base y cómo se llama el usuario; y `make image-run` pasa el `backend/.env` real con `--env-file`, así que `APP_KEY` y `DB_PASSWORD` de desarrollo quedan visibles para cualquiera que haga `docker inspect` en esa máquina.

  El mensaje literal, tal cual salió por `stderr` (el contenedor termina con código de salida 1 y `stdout` vacío; he quitado solo los códigos de color ANSI):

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
   ⁃ at Env.rules (node_modules/@adonisjs/env/build/index.js:221:10)
   ⁃ at Env.create (node_modules/@adonisjs/env/build/index.js:205:23)
   ⁃ (async file://start/env.js:2:16)
  ```

  Y lo que no debía viajar, comprobado: la imagen **no contiene ningún fichero `.env*`** (búsqueda en todo su sistema de ficheros, `node_modules` incluido); el Dockerfile **no tiene `ENV` ni `ARG`**, y `Config.Env` de la imagen solo trae `PATH`, `NODE_VERSION` y `YARN_VERSION`, las de la base; el valor de `APP_KEY` de mi `.env` **no aparece en ningún fichero** de la imagen ni en su historial. Lo que sí aparece es el valor de `DB_PASSWORD`, como texto dentro de `database/factories/user_factory.js`: es la contraseña de desarrollo que ya está versionada en `compose.yaml`, no un secreto de verdad.

## 3. Qué NO comprueba mi pipeline

- **`image` solo construye, no ejecuta.** Ningún trabajo arranca el contenedor: que valide su entorno, escuche y conteste (`make image-run`) solo lo he visto yo a mano, y ahí encontré que en Linux no llega a la base de datos (`ECONNREFUSED`), cosa que la CI no habría visto.
- **`test` no prueba lo que se despliega.** Corre desde el TypeScript con `NODE_ENV=test`, sesiones en memoria, una `APP_KEY` de mentira y log en silencio: ni el `build/` compilado ni la configuración de producción (cookies, `NODE_ENV=production`) pasan por un solo test.
- **Nada de lint, typecheck ni frontend** en ninguno de los cinco trabajos: ni `npm run lint`, ni `npm run typecheck`, ni la compilación del frontend, ni las historias, ni Playwright. Chromatic y `openapi:check` están en otros workflows; `ci.yml` no afirma nada sobre ellos.
- **Las migraciones solo se prueban de ida y sobre una base vacía.** No se comprueba el `down`, ni la regla de ida-vuelta-ida, ni el comportamiento con datos reales, ni que cada clave foránea declare su `ON DELETE`.
- **Nadie mira vulnerabilidades ni secretos.** `npm audit` da 10 en producción (2 críticas, 1 alta) y ningún trabajo lo lee; y el bloqueo de claves y correos al commitear es un hook local que la CI no repite.
- **`lint-workflows` valida sintaxis y shellcheck, no intención**, y `make ci-lint` salió en silencio con código 0 (sin ningún aviso que apuntar): dio verde a los tres workflows anteriores, que usan etiquetas flotantes (`actions/setup-node@v4`, `chromaui/action@v18`) en vez de SHA.
- **Fijar por SHA llega hasta donde llega `ci.yml`.** Mis tres acciones están fijadas y verificadas contra su repositorio, pero `railwayapp/config` es una acción compuesta que por dentro usa `actions/setup-node@v4`, `actions/upload-artifact@v4` y `actions/github-script@v7` con etiqueta flotante, y eso no lo controlo ni lo comprueba nada. Lo mismo con las imágenes de Docker, que van por etiqueta y no por digest: `node:24-alpine`, `pgvector/pgvector:pg17`, `rhysd/actionlint:1.7.12`.
- **`infra-plan` e `infra-apply` no han corrido nunca y hoy no afirman nada**: el repo no tiene directorio `.railway/` ni el secreto `RAILWAY_TOKEN`. Y aunque corrieran, ningún trabajo despliega la aplicación (aplican la configuración de Railway, no publican la imagen) ni exige que una persona apruebe el `apply` más allá de fusionar. Tampoco he podido ejecutar `ci.yml` en un runner de GitHub: lo he validado con actionlint y simulando `test` en local.
