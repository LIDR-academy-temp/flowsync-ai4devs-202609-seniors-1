# Hallazgos — módulo 13: la imagen de la API y su pipeline

Todo lo que hay aquí lo medí o lo vi en esta sesión, en un Mac mini M1 (arm64) con Docker
sobre Colima. Lo que no pude comprobar lo digo como tal.

## 1. Cuánto pesa la imagen y qué tuvo que escribir el Dockerfile que mi máquina daba por hecho

`flowsync-api:local` (`5da724e2410f`): **382 MB en disco y 81 MB de content size**. Son dos etapas sobre
`node:24-alpine`: en la de construcción se instalaron 525 paquetes y en la final 392 (solo los de
producción, con `npm ci --omit=dev` dentro de `build/`). Se construyó y arrancó a la primera, sin
pedir ninguna corrección: `make image-run` devolvió `{"hello":"world"}` y el proceso corre como
`node` (UID 1000, GID 1000).

Lo que en mi portátil ya estaba y en la imagen hubo que declarar:

- **La versión de Node.** En mi máquina, el `node` del PATH era un `node@22` de Homebrew que ni
  arrancaba (le faltaba `libsimdjson`); trabajé con `node@24` antepuesto en el PATH. La imagen
  dice `node:24` en sus dos etapas y no depende de lo que haya instalado.
- **Las dependencias**, instaladas desde el lockfile con `npm ci` en cada etapa, en vez de reutilizar
  mi `node_modules`.
- **La compilación.** En local, `npm run dev` ejecuta TypeScript al vuelo (`ts-exec` + `hot-hook`);
  en la imagen hay que compilar con `npm run build` y arrancar `node bin/server.js` desde `build/`.
- **El entorno de ejecución entero.** En local lo pone `backend/.env`; la imagen no lleva ninguno, así
  que todo entra al arrancar (sección 2), y además `HOST`, `DB_HOST` y `APP_URL` no valen tal cual
  dentro de un contenedor: `localhost` es el propio contenedor y Docker no expande el
  `${HOST}:${PORT}` de `APP_URL`.

No hizo falta ningún paquete del sistema operativo: `pg` es JavaScript puro, el hash es `scrypt` de
Node y la única dependencia nativa de producción (`@ast-grep/napi`) trae binario para musl/arm64.

Cosas que vi y no arreglé:

- Docker usó el **constructor clásico**, con el aviso de que está deprecado, porque Buildx no está
  disponible en mi instalación.
- Al arrancar, AdonisJS registró un **`EACCES` al intentar escribir
  `/app/.adonisjs/server/routes.d.ts`**, aunque el servidor arrancó y respondió. Sospecho que es
  porque arranca con la configuración de desarrollo de `.env` (`NODE_ENV=development`) e intenta
  regenerar tipos sobre ficheros que son de root, con un usuario que no puede escribirlos. Es una
  hipótesis: no lo he confirmado.
- La imagen lleva **`tests/` compilado**: `node ace build` compila todo lo que incluye el
  `tsconfig`, y la etapa final copia `build/` entero.

## 2. Qué reclamó el contenedor al arrancar sin variables

`docker run --rm flowsync-api:local`, sin ninguna variable, murió con esto (literal):

```
EnvValidationException: Validation failed for one or more environment variables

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

**Doce variables**, justo las del esquema de `backend/start/env.ts`.

- **Secretos (2): `APP_KEY` y `DB_PASSWORD`.** Saberlas da acceso: la primera firma y cifra lo que
  emite la aplicación; la segunda abre la base de datos.
- **Configuración (10): `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_URL`, `SESSION_DRIVER`,
  `DB_HOST`, `DB_PORT`, `DB_USER` y `DB_DATABASE`.** Ninguna da acceso por sí sola. Algunas
  (`DB_HOST`, `DB_PORT`, `DB_USER`, `DB_DATABASE`, `APP_URL`) cuentan cosas de la infraestructura
  interna que yo no publicaría, y `DB_USER` es media credencial, pero sin la contraseña no abre nada.

Comparado con mi `backend/.env` (solo nombres): están **las doce**, y además hay dos que la
aplicación no reclama. `TZ` es configuración. `DB_RO_PASSWORD`, la contraseña del rol de solo
lectura que usa el Makefile, es un **tercer secreto**. Como `make image-run` pasa el `.env` entero
con `--env-file`, ese secreto entra en el contenedor sin que la API lo necesite.

## 3. Qué NO comprueba el pipeline

Lo que ninguno de los cinco trabajos afirma. Ojo: lo que sigue es lo que cada trabajo
garantizaría al correr, leído del propio `ci.yml`. Lo único que he ejecutado de verdad son sus
equivalentes en local (`make test`, `make image` y `make ci-lint`); el pipeline en GitHub todavía no.

- **`test`** dice que la suite del backend (hoy, 69 tests) pasan
  en una máquina limpia. No dice nada de lo que esos tests no cubren, ni del frontend.
- **`image`** dice que la imagen se construye. No la arranca: ni que arranque, ni que funcione, ni que
  conecte con PostgreSQL. Y en local, que la raíz devuelva `{"hello":"world"}` tampoco prueba la
  conexión con la base, porque esa ruta no la toca.
- **No hay análisis de vulnerabilidades** ni de dependencias ni de la imagen. Y las hay: `npm ci` avisó
  de **20 en la construcción** (16 moderadas, 2 altas, 2 críticas) y de **10 en producción**
  (7 moderadas, 1 alta, **2 críticas**), que son las que viajan en la imagen. El pipeline sale en verde
  igual.
- **`lint-workflows`** valida los workflows estáticamente con actionlint. Que pasen no demuestra que
  hagan lo que deben al ejecutarse.
- **No he ejecutado el pipeline en GitHub Actions**: todavía no hay push ni PR. Tampoco he ejecutado
  `infra-plan` ni `infra-apply`, ni he comprobado nada de Railway: no hay `.railway/`, ni cuenta, ni
  secreto `RAILWAY_TOKEN`.
- **Después de un despliegue no hay ninguna prueba** de que el servicio funcione.
- **Los trabajos de infraestructura tienen límites que he visto al leerlos, no al ejecutarlos:**
  - `apply` aplica el plan guardado como artefacto para el último commit del PR. Si ese plan no
    corrió o el artefacto ha caducado, falla.
  - GitHub solo deja una ejecución pendiente por grupo de concurrencia. Con tres merges de
    `.railway/` casi a la vez, el del medio se cancelaría y su apply no ocurriría.
  - El filtro de `.railway/**` está en un paso y no en la condición del trabajo, así que
    `infra-plan` arranca en todos los PR y termina en verde sin hacer nada. La API que lo comprueba
    lista como mucho 3000 ficheros por PR.
  - `railwayapp/config` va fijada por SHA, pero por dentro usa otras acciones por etiqueta e instala
    `@railway/cli@latest`. Con `confirm-destructive` en su valor por defecto, fusionar equivale a
    aprobar los borrados.
  - Los dos trabajos solo corren contra la rama por defecto, así que en un PR contra `s13/start`
    no correrían nunca.

**Incidente local con `make ci-lint`.** La primera vez falló antes de llegar a validar nada: Docker
intentó usar `docker-credential-desktop` para bajar `rhysd/actionlint:1.7.12` y no existía. Mi
`~/.docker/config.json` conservaba `"credsStore": "desktop"` de un Docker Desktop ya desinstalado.
`docker` terminó con 127 y `make` con 2. Hice una copia del fichero y quité solo esa clave (no había
credenciales guardadas). La segunda ejecución terminó en silencio con código 0. No hubo que tocar
ningún YAML: los cuatro workflows pasan actionlint tal cual.
