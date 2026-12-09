# Hallazgos

Ejercicio del Módulo 13 de FlowSync: la imagen de la API (Parte A) y el pipeline (Parte B). Todo
lo que aparece aquí se midió o se observó; lo que aún no se ha comprobado se dice tal cual.

## 1. Tamaño de la imagen y lo que tuvo que declarar el Dockerfile

Medido con `make image` y `docker images flowsync-api:local`:

| Medida | Valor |
|---|---|
| Imagen | `flowsync-api:local` |
| Tiempo de construcción | 60.4 s |
| Tamaño de contenido (`CONTENT SIZE`) | 80.4 MB |
| Uso en disco (`DISK USAGE`) | 379 MB |

Son dos medidas distintas que reporta Docker (`CONTENT SIZE` y `DISK USAGE`), y no deben
presentarse como la misma.

`backend/Dockerfile` tiene dos etapas, las dos sobre `node:24-alpine`:

- **Construcción:** `npm ci` con todas las dependencias, `npm run build` (`node ace build`
  compila el TypeScript en `build/`) y, dentro de `build/`, `npm ci --omit=dev` para dejar solo
  las de producción.
- **Final:** copia únicamente `build/` con esas dependencias, corre como el usuario sin
  privilegios `node`, expone el 3333 y arranca con `node bin/server.js`.

Lo que en mi equipo se daba por hecho y en una imagen hubo que declarar:

- **La versión de Node:** 24, fijada en la imagen base. En local es la que tenga instalada la
  máquina.
- **El paso de compilación:** en desarrollo, Adonis ejecuta el TypeScript directamente; en la
  imagen hay que compilarlo con `npm run build` y arrancar el JavaScript de `build/`.
- **Las dependencias de producción:** se reinstalan desde `package-lock.json` en vez de
  aprovechar el `node_modules` de desarrollo, que lleva también las de desarrollo.
- **El usuario:** en la imagen hay que decir explícitamente que no se ejecute como root.
- **La configuración:** `backend/.env` no entra en la imagen (`.dockerignore`), así que las
  variables se pasan al arrancar. Para que funcionara desde el contenedor, `make image-run` tuvo
  que forzar `HOST=0.0.0.0` (escuchar fuera del contenedor), `DB_HOST=host.docker.internal`
  (llegar a la base del host) y `APP_URL` con el puerto publicado.
- **La espera al arranque:** `make image-run` terminaba con Error 56. El comportamiento observado
  sugiere que `curl` intentó conectarse antes de que la API estuviera disponible. El contenedor
  permanecía en estado `Up` y posteriormente respondió `200 OK`. Por ello, se incorporó una espera
  con reintentos limitados.

## 2. Variables reclamadas al arrancar sin configuración

`docker run --rm flowsync-api:local`, sin variables de entorno, no arrancó: falló con
`EnvValidationException` y reclamó estas **12 variables**. Un secreto es la variable cuyo valor
da acceso por sí mismo; configuración, la que podría aparecer en un registro público sin dar
acceso a nada.

Mensaje literal de `docker run --rm flowsync-api:local` (código de salida 1; solo se han quitado
los códigos de color ANSI de la terminal):

```text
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

| Variable | Tipo |
|---|---|
| `NODE_ENV` | configuración |
| `PORT` | configuración |
| `HOST` | configuración |
| `LOG_LEVEL` | configuración |
| `APP_KEY` | **secreto** |
| `APP_URL` | configuración |
| `SESSION_DRIVER` | configuración |
| `DB_HOST` | configuración |
| `DB_PORT` | configuración |
| `DB_USER` | configuración |
| `DB_PASSWORD` | **secreto** |
| `DB_DATABASE` | configuración |

**Total: 12 variables, 2 secretos (`APP_KEY`, `DB_PASSWORD`) y 10 de configuración.**

## 3. Qué NO comprueba el pipeline

El workflow ci.yml contiene cinco trabajos configurados: test, image, lint-workflows, infra-plan e infra-apply. Sin embargo, al cierre de este ejercicio, el pipeline todavía no se ha ejecutado en GitHub. Por tanto, su comportamiento en una ejecución real sigue pendiente de comprobarse.

La validación realizada hasta ahora fue make ci-lint, que terminó con código de salida 0. Esto confirma que Actionlint no encontró errores en los workflows revisados (ci.yml, openapi.yml, revisor.yml y chromatic.yml), pero no demuestra que los trabajos del pipeline se ejecuten correctamente.

Hay varias cosas que el pipeline, tal como está planteado, no comprueba:

- **Ejecución real de las pruebas:** el trabajo test está configurado para utilizar PostgreSQL y ejecutar make test, pero todavía no se ha comprobado que el servicio de base de datos, las variables de entorno y las pruebas funcionen correctamente dentro de GitHub Actions.
- **Funcionamiento de la imagen:** el trabajo image ejecuta make image. Esto comprueba la construcción de la imagen, pero no inicia el contenedor ni valida que la API responda correctamente en el entorno del pipeline.
- **Calidad del código de la aplicación:** lint-workflows ejecuta make ci-lint, que valida los archivos de configuración de los workflows. No sustituye pruebas de funcionamiento, análisis de calidad ni validaciones adicionales del código de la API.
- **Integración con Railway:** los trabajos infra-plan e infra-apply están condicionados a los cambios y eventos definidos en el workflow. No se ha comprobado una ejecución real de plan o apply, ni la disponibilidad y validez del secreto RAILWAY_TOKEN.
- **Comportamiento de las condiciones y permisos:** tampoco se ha validado mediante ejecuciones reales que las restricciones de los eventos, los permisos por trabajo y la concurrencia se comporten como se espera.

**Conclusión:** el workflow está creado y supera la validación estática de Actionlint, pero todavía no existe evidencia de una ejecución completa y exitosa en GitHub Actions. La validación de los cinco trabajos queda pendiente de una ejecución real.
