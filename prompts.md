# Prompts

Aquí van **todos los prompts que lanzaste** para hacer el ejercicio, en el orden en que los
lanzaste, con el modelo y la herramienta de cada uno.

Esto no es papeleo. Lo que se revisa es **cómo pediste las cosas**, no solo lo que salió: un
resultado flojo con un prompt bueno y un resultado flojo con un prompt vago necesitan feedback
distinto, y sin este archivo no se distinguen.

## Cómo rellenarlo

- Un apartado `## Prompt N` por cada prompt.
- **Pega el prompt tal cual lo lanzaste**, dentro del bloque de código, aunque ocupe diez líneas
  y aunque tenga faltas. No lo reescribas para que quede bien: el que arreglaste mentalmente
  después no es el que lanzaste.
- Incluye también los que **no funcionaron**. Suelen ser los más útiles de leer.
- `Modelo` y `Herramienta` en todos. Si cambiaste de una a otra a mitad, se nota aquí.

Borra el ejemplo de abajo cuando escribas el primero.

---

## Prompt 1

**Modelo:** GPT 6.2
**Herramienta:** Chat GPT

````
Móntame un prompt a partir de esta información que se solicita en un ejercicio:


```
🅰 Parte A: la imagen, y lo que le falta para arrancar
Pídele al agente, en tus propias palabras, un backend/Dockerfile multietapa y un backend/.dockerignore, más tres atajos en el Makefile de la raíz. Lo que tiene que cumplir, porque es lo que cumple el del directo:

Dos etapas. En la de construcción, la misma línea de Node que exige el proyecto (24), npm ci con todas las dependencias y npm run build, que en AdonisJS deja la aplicación compilada en build/. En la final, una imagen base de Node 24 lo más pequeña posible, solo build/, y dentro de build/ las dependencias de producción (npm ci --omit=dev), que es como el propio framework documenta su despliegue. Ni el código fuente, ni las dependencias de desarrollo, ni ningún .env viajan a la imagen final.

Corre como usuario sin privilegios, expone el 3333 y arranca con node bin/server.js. Ninguna variable de entorno con valor dentro del Dockerfile: la configuración entra al arrancar el contenedor, no al construir la imagen.

El .dockerignore deja fuera node_modules, build, tmp y cualquier .env.

Los tres atajos, con estos nombres y no otros, porque son los que se usan en clase: image construye la imagen con la etiqueta flowsync-api:local; image-run la arranca en segundo plano con el nombre de contenedor flowsync-api-local, publicando el puerto IMAGE_PORT (por defecto 3334) sobre el 3333 del contenedor, pasándole backend/.env como fichero de entorno y forzando encima tres valores (HOST=0.0.0.0 y DB_HOST=host.docker.internal, porque dentro del contenedor localhost es el propio contenedor, y APP_URL=http://localhost:<IMAGE_PORT>, porque Docker no expande el ${HOST}:${PORT} que ese fichero usa), y termina con un curl -s a la raíz del puerto publicado; image-stop para y borra el contenedor.
```
````

**Qué salió:** Quise solicitarle el prompt sin (demasiado) contexto

````
Te propongo el siguiente prompt, estructurado por objetivos, requisitos técnicos y criterios de validación, para que el agente pueda trabajar directamente sobre el repositorio.

## Objetivo

Prepara el backend del proyecto FlowSync para que pueda ejecutarse dentro de un contenedor Docker, utilizando una imagen optimizada para producción y facilitando su construcción, ejecución y parada mediante el Makefile existente.

Antes de realizar cambios, revisa la estructura del proyecto, el `package.json` del backend, la configuración de AdonisJS y el Makefile de la raíz para garantizar que la solución sea compatible con la implementación actual.

## 1. Dockerfile

Crea el fichero `backend/Dockerfile` utilizando una construcción multietapa (multi-stage build) con exactamente dos etapas:

**Etapa de construcción:**

- Utiliza Node.js 24, respetando la versión requerida por el proyecto.
- Instala todas las dependencias mediante `npm ci`, incluyendo las de desarrollo.
- Compila la aplicación mediante `npm run build`, que genera la aplicación compilada de AdonisJS en el directorio `build/`.

**Etapa de ejecución:**

- Utiliza una imagen base de Node.js 24 lo más ligera posible, garantizando la compatibilidad con las dependencias del proyecto.
- Copia únicamente el contenido generado en `build/` desde la etapa anterior.
- Instala las dependencias de producción mediante `npm ci --omit=dev` dentro del directorio de la aplicación compilada.
- No incluyas el código fuente original, las dependencias de desarrollo ni ningún fichero `.env` en la imagen final.
- Ejecuta la aplicación con un usuario sin privilegios de administrador (no root).
- Expón el puerto 3333.
- Utiliza `node bin/server.js` como comando de arranque.
- No definas valores de variables de entorno mediante instrucciones `ENV` en el Dockerfile. Toda la configuración debe proporcionarse en tiempo de ejecución, no durante la construcción de la imagen.

## 2. Dockerignore

Crea el fichero `backend/.dockerignore` para excluir del contexto de construcción, como mínimo:

- `node_modules`
- `build`
- `tmp`
- Cualquier fichero `.env` y sus variantes.

Garantiza que ningún fichero de configuración que contenga secretos se incorpore a la imagen.

## 3. Makefile

Amplía el Makefile existente en la raíz del proyecto sin modificar el comportamiento de los objetivos actuales.

Define una variable `IMAGE_PORT` configurable, cuyo valor por defecto sea `3334`.

Añade exactamente los siguientes tres objetivos:

### `image`

Construye la imagen Docker utilizando el backend como contexto de construcción y asignándole la etiqueta `flowsync-api:local`.

### `image-run`

Arranca un contenedor a partir de la imagen anterior con las siguientes características:

- Ejecución en segundo plano.
- Nombre del contenedor: `flowsync-api-local`.
- Publicación del puerto `IMAGE_PORT` del host sobre el puerto 3333 del contenedor.
- Carga de las variables de entorno desde `backend/.env`.
- Sobrescritura explícita de las siguientes variables de entorno:
  - `HOST=0.0.0.0`, para permitir conexiones desde fuera del contenedor.
  - `DB_HOST=host.docker.internal`, para acceder a la base de datos alojada en el host.
  - `APP_URL=http://localhost:<IMAGE_PORT>`, utilizando el valor efectivo de `IMAGE_PORT`, ya que Docker no realiza la interpolación de variables del fichero `.env`.

Una vez arrancado el contenedor, ejecuta un `curl -s` contra la raíz de la aplicación en el puerto publicado.

### `image-stop`

Detiene y elimina el contenedor `flowsync-api-local`, sin eliminar la imagen construida.

Declara los tres objetivos como `.PHONY`.

## 4. Restricciones

- No modifiques el código fuente de la aplicación.
- No modifiques el contenido de los ficheros `.env`.
- No muestres ni copies valores de secretos o credenciales.
- No añadas dependencias innecesarias.
- Limita los cambios a los tres ficheros solicitados.
- Mantén la compatibilidad con la configuración actual del proyecto.

## 5. Validación

Una vez implementados los cambios, verifica:

- Que `make image` construye correctamente la imagen.
- Que `make image-run` arranca el contenedor y permite acceder a la aplicación.
- Que es posible cambiar el puerto mediante `make image-run IMAGE_PORT=3335`.
- Que el proceso del contenedor se ejecuta con un usuario sin privilegios.
- Que la imagen final no contiene código fuente original, dependencias de desarrollo ni ficheros `.env`.
- Que `make image-stop` detiene y elimina el contenedor correctamente.

Si detectas algún problema de compatibilidad o algún requisito externo que impida arrancar la aplicación, documenta el problema sin realizar modificaciones adicionales fuera del alcance solicitado.

## 6. Entregable

Al finalizar, proporciona un resumen que incluya:

- Ficheros creados o modificados.
- Decisiones técnicas adoptadas y su justificación.
- Imagen base seleccionada.
- Comandos ejecutados y resultados de las validaciones.
- Posibles limitaciones o requisitos externos para ejecutar el contenedor.

**Consideraciones adicionales:** he incorporado la revisión previa del repositorio, la declaración `.PHONY`, las restricciones de modificación y las pruebas de validación, aunque no se solicitan explícitamente en el ejercicio.

Hay tres aspectos que conviene que el agente tenga en cuenta durante la implementación:

- **Imagen base:** `node:24-alpine` puede ser más ligera que `node:24-slim`, pero puede presentar incompatibilidades con dependencias nativas.
- **Compatibilidad con Linux:** `host.docker.internal` puede requerir añadir `--add-host=host.docker.internal:host-gateway` si se utiliza Docker Engine en lugar de Docker Desktop.
- **Tiempo de arranque:** el `curl -s` inmediatamente posterior al `docker run -d` puede ejecutarse antes de que AdonisJS esté preparado para recibir peticiones. Conviene contemplar una espera o reintentos.
````

---

## Prompt 2

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
## Objetivo

Prepara el backend del proyecto FlowSync para que pueda ejecutarse dentro de un contenedor Docker, utilizando una imagen optimizada para producción y facilitando su construcción, ejecución y parada mediante el Makefile existente.

Antes de realizar cambios, revisa la estructura del proyecto, el `package.json` del backend, la configuración de AdonisJS y el Makefile de la raíz para garantizar que la solución sea compatible con la implementación actual.

## 1. Dockerfile

Crea el fichero `backend/Dockerfile` utilizando una construcción multietapa (multi-stage build) con exactamente dos etapas:

**Etapa de construcción:**
- Utiliza Node.js 24, respetando la versión requerida por el proyecto.
- Instala todas las dependencias mediante `npm ci`, incluyendo las de desarrollo.
- Compila la aplicación mediante `npm run build`, que genera la aplicación compilada de AdonisJS en el directorio `build/`.

**Etapa de ejecución:**
- Utiliza una imagen base de Node.js 24 lo más ligera posible, garantizando la compatibilidad con las dependencias del proyecto.
- Copia únicamente el contenido generado en `build/` desde la etapa anterior.
- Instala las dependencias de producción mediante `npm ci --omit=dev` dentro del directorio de la aplicación compilada.
- No incluyas el código fuente original, las dependencias de desarrollo ni ningún fichero `.env` en la imagen final.
- Ejecuta la aplicación con un usuario sin privilegios de administrador (no root).
- Expón el puerto 3333.
- Utiliza `node bin/server.js` como comando de arranque.
- No definas valores de variables de entorno mediante instrucciones `ENV` en el Dockerfile. Toda la configuración debe proporcionarse en tiempo de ejecución, no durante la construcción de la imagen.

## 2. Dockerignore

Crea el fichero `backend/.dockerignore` para excluir del contexto de construcción, como mínimo:

- `node_modules`
- `build`
- `tmp`
- Cualquier fichero `.env` y sus variantes.

Garantiza que ningún fichero de configuración que contenga secretos se incorpore a la imagen.

## 3. Makefile

Amplía el Makefile existente en la raíz del proyecto sin modificar el comportamiento de los objetivos actuales.

Define una variable `IMAGE_PORT` configurable, cuyo valor por defecto sea `3334`.

Añade exactamente los siguientes tres objetivos:

### `image`

Construye la imagen Docker utilizando el backend como contexto de construcción y asignándole la etiqueta `flowsync-api:local`.

### `image-run`

Arranca un contenedor a partir de la imagen anterior con las siguientes características:

- Ejecución en segundo plano.
- Nombre del contenedor: `flowsync-api-local`.
- Publicación del puerto `IMAGE_PORT` del host sobre el puerto 3333 del contenedor.
- Carga de las variables de entorno desde `backend/.env`.
- Sobrescritura explícita de las siguientes variables de entorno:
  - `HOST=0.0.0.0`, para permitir conexiones desde fuera del contenedor.
  - `DB_HOST=host.docker.internal`, para acceder a la base de datos alojada en el host.
  - `APP_URL=http://localhost:<IMAGE_PORT>`, utilizando el valor efectivo de `IMAGE_PORT`, ya que Docker no realiza la interpolación de variables del fichero `.env`.

Una vez arrancado el contenedor, ejecuta un `curl -s` contra la raíz de la aplicación en el puerto publicado.

### `image-stop`

Detiene y elimina el contenedor `flowsync-api-local`, sin eliminar la imagen construida.

Declara los tres objetivos como `.PHONY`.

## 4. Restricciones

- No modifiques el código fuente de la aplicación.
- No modifiques el contenido de los ficheros `.env`.
- No muestres ni copies valores de secretos o credenciales.
- No añadas dependencias innecesarias.
- Limita los cambios a los tres ficheros solicitados.
- Mantén la compatibilidad con la configuración actual del proyecto.

## 5. Validación

Una vez implementados los cambios, verifica:

- Que `make image` construye correctamente la imagen.
- Que `make image-run` arranca el contenedor y permite acceder a la aplicación.
- Que es posible cambiar el puerto mediante `make image-run IMAGE_PORT=3335`.
- Que el proceso del contenedor se ejecuta con un usuario sin privilegios.
- Que la imagen final no contiene código fuente original, dependencias de desarrollo ni ficheros `.env`.
- Que `make image-stop` detiene y elimina el contenedor correctamente.

Si detectas algún problema de compatibilidad o algún requisito externo que impida arrancar la aplicación, documenta el problema sin realizar modificaciones adicionales fuera del alcance solicitado.

## 6. Entregable

Al finalizar, proporciona un resumen que incluya:

- Ficheros creados o modificados.
- Decisiones técnicas adoptadas y su justificación.
- Imagen base seleccionada.
- Comandos ejecutados y resultados de las validaciones.
- Posibles limitaciones o requisitos externos para ejecutar el contenedor.

```

**Qué salió:** funcionó a la primera
````
He creado la imagen de producción y los tres objetivos del Makefile, en el commit `1f9f694` de `pipeline-mtg`. La API arranca en el contenedor, pero **desde esta máquina no llega a la base de datos**: la raíz y `/api.json` responden, y el login devuelve 500 (`ECONNREFUSED 172.17.0.1:54410`).

## Ficheros
- `backend/Dockerfile` (nuevo)
- `backend/.dockerignore` (nuevo)
- `Makefile` (añadidos `IMAGE_PORT`, `image`, `image-run` e `image-stop`)

## Decisiones
**Imagen base: `node:24-alpine`**, en las dos etapas. Es ligera, usa Node 24 como el CI de OpenAPI y la aplicación ha funcionado sobre ella. La imagen final ocupa 315 MB.

Me he apartado de lo que pedías en estos puntos:

| Cambio                                         | Por qué                                                                                                                                                     |
| ---------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `npm ci --omit=dev --legacy-peer-deps`         | Con `--omit=dev` solo, entraban `typescript`, `@adonisjs/assembler`, `pino-pretty` y otras dependencias de desarrollo, arrastradas como *peer dependencies* |
| `-e NODE_ENV=production` en `image-run`        | Tu `.env` dice `development`, y en ese modo la imagen no arranca porque falta `pino-pretty`                                                                 |
| `--add-host=host.docker.internal:host-gateway` | Usas Docker Engine sobre Ubuntu, no Docker Desktop, y ahí ese nombre puede no existir                                                                       |
| `curl -s` con reintentos                       | El servidor tarda un momento en escuchar                                                                                                                    |

## Validación

| Comprobación                                 | Resultado                                                                                      |
| -------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| `make image`                                 | Construye                                                                                      |
| `make image-run`                             | Responde `{"hello":"world"}` en el 3334                                                        |
| `make image-run IMAGE_PORT=3335`             | Responde en el 3335, con `APP_URL` acorde                                                      |
| Usuario del proceso                          | `node` (uid 1000)                                                                              |
| Ficheros `.env` y fuentes `.ts` en la imagen | Ninguno (quedan los `.js` compilados)                                                          |
| Dependencias de desarrollo                   | Solo `@types/node`, porque la necesita una dependencia de producción (vía `@types/superagent`) |
| `make image-stop`                            | Elimina el contenedor y conserva la imagen                                                     |

Registro, perfil y tareas también funcionan en el contenedor. Lo probé aparte, conectándolo a `db-test` por la red de Compose, y después borré los datos de prueba.

## Limitaciones
- **Base de datos:** `compose.yaml` publica `db` solo en `127.0.0.1`, a propósito, por las copias de producción, así que un contenedor no la alcanza por `host.docker.internal`. No lo he cambiado. La salida más segura es conectar el contenedor a la red de Compose con `DB_HOST=db` y `DB_PORT=5432`, aunque cambia lo que pediste para `DB_HOST`.
- **Migraciones:** `image-run` no las ejecuta, así que la base tiene que estar migrada antes.
- **Frontend:** en modo producción, CORS no admite ningún origen (`config/cors.ts`), así que el navegador no podrá llamar a esta API desde otro puerto.
- **Repetir `image-run`:** falla si el contenedor ya existe; ejecuta antes `make image-stop`.
- **Vulnerabilidades:** `npm audit` marca 10 en las dependencias de producción (2 críticas, `cross-spawn` y `proxy-addr`, y 1 alta). Conviene revisarlas antes de desplegar; no he tocado el lockfile.

No usé la skill `backend-feature` que exige `CLAUDE.md`: es un cambio de infraestructura y sus tests habrían tocado ficheros fuera de los tres que pediste. Tampoco he abierto el PR.

¿Quieres que conecte `image-run` a la red de Compose para que la API llegue a la base de desarrollo?
````



---

## Prompt 3

**Modelo:** GPT 6.2
**Herramienta:** Chat GPT

```
Prepárame el prompt para este ejercicio:



### &#127345;**&#x20;Parte B: el pipeline, un trabajo por pregunta**

Pídele al agente `.github/workflows/ci.yml` y **un atajo&#xA0;**`ci-lint` en el `Makefile` de la raíz. El atajo valida todos los workflows de `.github/workflows/` con actionlint **sin instalar nada**: usa su imagen oficial de Docker, `rhysd/actionlint:1.7.12`, montando la raíz del repositorio y con `-color`. El workflow tiene **cinco trabajos, y cada uno responde a una pregunta**, porque es lo que cumple el del directo:

1. `test`: ¿la suite del backend pasa en una máquina limpia? PostgreSQL como contenedor de servicio con la imagen `pgvector/pgvector:pg17` publicada en el puerto `54411`, que es el que `backend/.env.test` ya espera (usuario `flowsync`, contraseña `flowsync`, base `flowsync_test`), esperando a que esté sano. Y **exactamente&#xA0;**`make test`, el mismo comando que corres en tu máquina; ni un `node ace` a mano. Las variables que `backend/start/env.ts` exige y que no están en `.env.test` van en el entorno del trabajo, como hace `openapi.yml`.
2. `image`: ¿el artefacto se puede fabricar desde cero? `make image`. Sin arrancar el contenedor: este trabajo afirma que la imagen se construye, no que arranque, y ese límite tiene que estar escrito en un comentario.
3. `lint-workflows`: ¿los propios archivos del pipeline son válidos? `make ci-lint`.
4. `infra-plan`: ¿qué cambiaría en la infraestructura si este cambio se fusiona? Solo en pull requests que toquen `.railway/**`, y solo si el pull request viene del propio repositorio y no de un fork, porque un fork no recibe los secretos. Con la acción oficial `railwayapp/config` en su versión `v1.2.0`, `command: plan` y el token en el secreto `RAILWAY_TOKEN`, para que el plan se publique como comentario del pull request.
5. `infra-apply`: el mismo plan, con `command: apply`, solo cuando el pull request se fusiona.

Y las reglas para todo el archivo: permisos mínimos declarados por trabajo, nunca `write-all`; cada acción de terceros **fijada a su SHA de commit completo** (*Secure Hash Algorithm*, el identificador de un commit), con la etiqueta de versión en un comentario al lado y resuelto por red, no de memoria; `test`, `image` y `lint-workflows` en paralelo; la ejecución anterior cancelada si llega otro push a la misma rama; y el recuento de tests publicado en el **resumen de la ejecución**, no en un `echo` que se pierde en el registro.



Después: `make ci-lint`. Tiene que quedarse en silencio con código 0. **Si canta, lo que canta es el dato**: apúntalo y pide una corrección. Y si el agente ya lo ejecutó por su cuenta y corrigió algo, apunta eso también.

> ⚠ **No pongas ningún secreto en ningún archivo para que "funcione".** El trabajo `infra-plan` referencia un secreto que tú no tienes, y está bien así: en tu pull request ese trabajo **no correrá** (no toca `.railway/`, y no hay token). Un pipeline que corre la mitad sin llaves y la otra mitad solo para lo de dentro no está roto: está diseñado sabiendo que la mitad de fuera no tiene llaves.

> 🔑 **Para cuando uses una plataforma de despliegue.** Declarar la infraestructura en un archivo y pedirle un plan a una plataforma exige una cuenta con sesión iniciada. Tres cosas verificadas contra su documentación el 12 de septiembre de 2026, para que no te pillen a medias: **(1)** la cuenta se verifica automáticamente por la antigüedad y la actividad de tu cuenta de GitHub, y si no pasa te deja en un modo restringido con la red saliente recortada, sin nadie a quien reclamar; **(2)** el plan de entrada es un crédito único que dura semanas, no meses, y al agotarse los servicios se apagan; **(3)** su sistema antiguo de configuración por archivo está deprecado con fecha de corte, y buena parte de lo que encontrarás en internet enseña ese. Si te creas la cuenta, hazlo con días de antelación y no despliegues nada que no puedas apagar.
```

**Qué salió:** He vuelto a ir a ChatGPT para preparar el prompt
````
Te propongo el siguiente prompt, siguiendo la misma estructura que en la parte A, con especial atención a la independencia de los trabajos, la seguridad del pipeline y la validación de los resultados.

## Objetivo

Implementa un pipeline de integración continua (CI) mediante GitHub Actions para el proyecto FlowSync, que permita validar el backend, construir la imagen Docker, comprobar la sintaxis de los workflows y gestionar los cambios de infraestructura en Railway.

Antes de realizar cambios, revisa los siguientes elementos del repositorio:

- El Makefile de la raíz, especialmente los objetivos `test` e `image`.
- Los workflows existentes en `.github/workflows/`, especialmente `openapi.yml`.
- El fichero `backend/start/env.ts`.
- Las variables definidas en `backend/.env.test`, sin mostrar valores sensibles.
- La configuración de infraestructura existente en `.railway/`, si existe.
- La configuración de la suite de tests y su formato de salida.

## 1. Makefile: validación de workflows

Añade al Makefile de la raíz un nuevo objetivo llamado exactamente `ci-lint`.

Este objetivo debe:

- Validar todos los workflows existentes en `.github/workflows/` mediante actionlint.
- Utilizar la imagen oficial de Docker `rhysd/actionlint:1.7.12`.
- Montar la raíz del repositorio dentro del contenedor.
- Utilizar la opción `-color`.
- Eliminar automáticamente el contenedor al finalizar.
- No requerir la instalación local de actionlint ni de ninguna dependencia adicional.
- Propagar el código de salida de actionlint.
- Estar declarado como `.PHONY`.

No modifiques el comportamiento de los objetivos existentes.

## 2. Workflow de integración continua

Crea el fichero `.github/workflows/ci.yml` con exactamente cinco trabajos independientes, identificados con los nombres indicados a continuación.

Cada trabajo debe responder a una pregunta concreta sobre el estado del proyecto.

### 2.1. `test`: ¿la suite del backend pasa en una máquina limpia?

Configura un entorno limpio que permita ejecutar la suite de tests del backend.

Requisitos:

- Utiliza Node.js 24, respetando la versión requerida por el proyecto.
- Instala las dependencias necesarias de forma reproducible.
- Configura PostgreSQL como contenedor de servicio utilizando la imagen `pgvector/pgvector:pg17`.
- Publica el puerto 5432 del contenedor sobre el puerto 54411 del runner.
- Utiliza la siguiente configuración de la base de datos de pruebas:
  - Usuario: `flowsync`.
  - Contraseña: `flowsync`.
  - Base de datos: `flowsync_test`.
- Configura un health check mediante `pg_isready` para garantizar que PostgreSQL esté disponible antes de ejecutar los tests.
- Revisa las variables de entorno obligatorias definidas en `backend/start/env.ts` y declara, en el entorno del trabajo, aquellas que no estén disponibles en `backend/.env.test`. Utiliza como referencia el workflow `openapi.yml`.
- Ejecuta los tests utilizando exactamente `make test`. No sustituyas este comando por llamadas directas a `node ace` ni dupliques la lógica del Makefile.
- Publica el recuento real de tests en el resumen de la ejecución de GitHub Actions mediante `$GITHUB_STEP_SUMMARY`, incluyendo, cuando estén disponibles, los tests ejecutados, superados, fallidos y omitidos.
- Procura publicar el resumen también cuando fallen los tests, sin ocultar ni alterar el código de salida original.

### 2.2. `image`: ¿el artefacto se puede fabricar desde cero?

Comprueba que la imagen Docker del backend puede construirse correctamente en un entorno limpio.

Requisitos:

- Utiliza exactamente `make image`.
- No arranques el contenedor.
- No publiques la imagen en ningún registro.
- Incluye un comentario explícito en el workflow indicando que este trabajo únicamente valida la construcción de la imagen, pero no garantiza que la aplicación pueda arrancar ni funcionar correctamente dentro del contenedor.

### 2.3. `lint-workflows`: ¿los propios archivos del pipeline son válidos?

Valida todos los workflows de GitHub Actions mediante el objetivo creado anteriormente.

Requisitos:

- Ejecuta exactamente `make ci-lint`.
- No instales actionlint directamente en el runner.
- El trabajo debe fallar si actionlint detecta algún error.

### 2.4. `infra-plan`: ¿qué cambiaría en la infraestructura si se fusiona el pull request?

Genera un plan de cambios de infraestructura en Railway.

Requisitos:

- Ejecuta este trabajo únicamente para pull requests que contengan cambios en `.railway/**`.
- Ejecuta el trabajo únicamente si el pull request procede del propio repositorio, nunca de un fork.
- Utiliza la acción oficial `railwayapp/config`, correspondiente a la versión `v1.2.0`, fijada a su SHA de commit completo.
- Configura `command: plan`.
- Proporciona el token mediante el secreto de GitHub Actions `${{ secrets.RAILWAY_TOKEN }}`, utilizando el parámetro o variable de entorno que establezca la documentación oficial de la acción.
- Configura los permisos mínimos necesarios para que el resultado del plan se publique como comentario del pull request.
- No ejecutes cambios reales sobre la infraestructura.

### 2.5. `infra-apply`: ¿se pueden aplicar los cambios de infraestructura aprobados?

Aplica los cambios de infraestructura en Railway cuando se fusiona un pull request.

Requisitos:

- Ejecuta este trabajo únicamente cuando el pull request se haya fusionado efectivamente, no cuando simplemente se haya cerrado.
- Limita su ejecución a pull requests que contengan cambios en `.railway/**` y procedan del propio repositorio.
- Utiliza la misma acción oficial `railwayapp/config`, correspondiente a la versión `v1.2.0`, fijada al mismo SHA de commit completo.
- Configura `command: apply`.
- Utiliza el secreto `${{ secrets.RAILWAY_TOKEN }}`.
- Garantiza que se aplica la configuración correspondiente al código fusionado, no a una referencia obsoleta del pull request.
- No ejecutes manualmente este trabajo durante la implementación ni durante las pruebas locales.

## 3. Requisitos generales del workflow

### Eventos y condiciones de ejecución

Configura los eventos y las condiciones necesarios para que:

- Los trabajos `test`, `image` y `lint-workflows` se ejecuten ante pushes y pull requests activos.
- Los tres trabajos anteriores se ejecuten en paralelo, sin dependencias innecesarias entre ellos.
- `infra-plan` se ejecute exclusivamente en los pull requests que cumplan sus condiciones.
- `infra-apply` se ejecute exclusivamente cuando se fusionen los pull requests que cumplan sus condiciones.
- Los filtros de infraestructura no impidan ejecutar los trabajos generales de integración continua cuando los cambios afecten únicamente al código de la aplicación.
- Los trabajos generales no se ejecuten innecesariamente por el simple cierre de un pull request.

### Concurrencia

Utiliza la configuración `concurrency` de GitHub Actions para cancelar las ejecuciones anteriores de CI cuando llegue un nuevo push a la misma rama.

Evita que las ejecuciones de ramas o pull requests diferentes se cancelen entre sí y que una nueva ejecución ordinaria de CI interrumpa accidentalmente una aplicación de infraestructura.

### Permisos

- Aplica el principio de mínimo privilegio.
- Declara explícitamente los permisos necesarios para cada trabajo.
- No utilices `permissions: write-all`.
- No concedas permisos de escritura a los trabajos que únicamente necesitan leer el repositorio.
- Concede a los trabajos de infraestructura únicamente los permisos requeridos por la acción utilizada.

### Versionado y seguridad de las acciones

Todas las acciones externas utilizadas, incluidas las acciones oficiales de GitHub, deben estar fijadas a su SHA de commit completo de 40 caracteres.

Para cada acción:

- Consulta su repositorio oficial mediante la red.
- Resuelve el SHA real correspondiente a la versión seleccionada.
- No inventes identificadores ni utilices valores obtenidos de memoria.
- Si la etiqueta corresponde a un objeto Git anotado, resuelve el SHA del commit al que apunta.
- Incluye un comentario junto al SHA indicando la etiqueta de versión correspondiente.
- Verifica que el SHA pertenece al repositorio oficial de la acción.

Si no puedes resolver algún SHA o verificar la existencia de una acción, informa del bloqueo. No sustituyas silenciosamente el SHA por una etiqueta de versión.

### Gestión de secretos

- No introduzcas secretos, tokens ni credenciales reales en ningún fichero.
- No modifiques los ficheros `.env`.
- No solicites ni intentes recuperar el valor de `RAILWAY_TOKEN`.
- No generes tokens ficticios para simular que la integración con Railway funciona.
- Los valores de configuración exclusivos de la base de datos de pruebas pueden declararse directamente, tal como exige el ejercicio.
- La ausencia del secreto de Railway no debe impedir la ejecución de los trabajos generales de CI.
- No utilices `pull_request_target` como mecanismo para proporcionar secretos a código procedente de forks.
- No crees cuentas, contrates servicios ni despliegues infraestructura real.

## 4. Validación

Una vez implementados los cambios:

1. Ejecuta `make ci-lint` desde la raíz del repositorio.
2. Comprueba que actionlint termina con código de salida 0 y sin diagnósticos.
3. Si detecta algún error, registra el mensaje original, explica su causa, corrígelo y vuelve a ejecutar la validación.
4. Revisa las condiciones de ejecución de los cinco trabajos.
5. Comprueba que todos los SHA utilizados corresponden a las versiones indicadas en sus comentarios.
6. Verifica que el workflow no contiene secretos ni permisos excesivos.
7. Comprueba que el recuento de tests se publica en el resumen de GitHub Actions y que los fallos de los tests siguen provocando el fallo del trabajo.

Revisa estáticamente el comportamiento esperado del pipeline en los siguientes escenarios:

- Push con cambios en el backend.
- Pull request interno sin cambios de infraestructura.
- Pull request interno con cambios en `.railway/**`.
- Pull request procedente de un fork.
- Pull request cerrado sin fusionar.
- Pull request fusionado con cambios de infraestructura.
- Nuevo push mientras existe una ejecución anterior de CI en la misma rama.

Distingue claramente entre las comprobaciones realizadas realmente y aquellas que únicamente se han validado mediante la revisión del código.

## 5. Restricciones

- Limita las modificaciones a `.github/workflows/ci.yml` y al Makefile de la raíz.
- No modifiques el código fuente del backend.
- No modifiques los workflows existentes.
- No modifiques el Dockerfile ni el `.dockerignore` creados en la parte A.
- No añadas dependencias al proyecto.
- No modifiques la infraestructura de Railway.
- No realices commits ni pushes.
- Si algún requisito no puede cumplirse sin modificar otros ficheros, informa del problema antes de ampliar el alcance.

## 6. Entregable

Al finalizar, proporciona un informe que incluya:

- Ficheros creados o modificados.
- Descripción de los cinco trabajos y sus condiciones de ejecución.
- Tabla de acciones utilizadas, versión, SHA completo y fuente oficial consultada para resolverlo.
- Permisos asignados a cada trabajo y su justificación.
- Mecanismo utilizado para publicar el recuento de tests.
- Resultado de `make ci-lint`, incluyendo su código de salida.
- Errores detectados durante la validación, mensajes originales y correcciones aplicadas.
- Tabla de escenarios indicando qué trabajos se ejecutarían en cada caso.
- Limitaciones y comprobaciones pendientes que requieran una ejecución real en GitHub Actions o acceso a Railway.

No des por válida ninguna comprobación que no hayas podido realizar.

## **Consideraciones adicionales**

He añadido algunas precisiones que no aparecen explícitamente en el ejercicio, pero que considero importantes para evitar errores de implementación:

| Aspecto                           | Motivo                                                                                                |
| --------------------------------- | ----------------------------------------------------------------------------------------------------- |
| Filtros de `.railway/**`          | No deben aplicarse globalmente al workflow, porque impedirían ejecutar los trabajos generales de CI.  |
| `pull_request_target`             | Evitar que código no confiable pueda acceder a secretos del repositorio.                              |
| Concurrencia de `infra-apply`     | Evitar cancelar una operación de infraestructura a medio ejecutar.                                    |
| Resumen de tests cuando fallan    | Es precisamente cuando resulta más útil consultar el resumen.                                         |
| Resolución de SHA                 | Una etiqueta Git anotada puede apuntar a un objeto de tipo tag en lugar de directamente a un commit.  |
| Registro de errores de actionlint | Conservar la evidencia que solicita el ejercicio, aunque el agente corrija los errores autónomamente. |
| Validación real frente a estática | Que actionlint termine correctamente no garantiza que todos los trabajos funcionen en GitHub Actions. |

No he verificado personalmente la disponibilidad de `railwayapp/config@v1.2.0` ni su interfaz: he trasladado esa responsabilidad al agente mediante la consulta obligatoria de las fuentes oficiales.

**Modelo y esfuerzo recomendado:** utilizaría Claude Sonnet con esfuerzo alto, inicialmente en modo Plan, para revisar especialmente los eventos, las condiciones de ejecución, los permisos y la resolución de los SHA antes de implementar los cambios.
````



---

## Prompt 4

**Modelo:** Sonnet 5.5 High (Plan mode)
**Herramienta:** Claude Code

```
## Objetivo

Implementa un pipeline de integración continua (CI) mediante GitHub Actions para el proyecto FlowSync, que permita validar el backend, construir la imagen Docker, comprobar la sintaxis de los workflows y gestionar los cambios de infraestructura en Railway.

Antes de realizar cambios, revisa los siguientes elementos del repositorio:

- El Makefile de la raíz, especialmente los objetivos `test` e `image`.
- Los workflows existentes en `.github/workflows/`, especialmente `openapi.yml`.
- El fichero `backend/start/env.ts`.
- Las variables definidas en `backend/.env.test`, sin mostrar valores sensibles.
- La configuración de infraestructura existente en `.railway/`, si existe.
- La configuración de la suite de tests y su formato de salida.

## 1. Makefile: validación de workflows

Añade al Makefile de la raíz un nuevo objetivo llamado exactamente `ci-lint`.

Este objetivo debe:

- Validar todos los workflows existentes en `.github/workflows/` mediante actionlint.
- Utilizar la imagen oficial de Docker `rhysd/actionlint:1.7.12`.
- Montar la raíz del repositorio dentro del contenedor.
- Utilizar la opción `-color`.
- Eliminar automáticamente el contenedor al finalizar.
- No requerir la instalación local de actionlint ni de ninguna dependencia adicional.
- Propagar el código de salida de actionlint.
- Estar declarado como `.PHONY`.

No modifiques el comportamiento de los objetivos existentes.

## 2. Workflow de integración continua

Crea el fichero `.github/workflows/ci.yml` con exactamente cinco trabajos independientes, identificados con los nombres indicados a continuación.

Cada trabajo debe responder a una pregunta concreta sobre el estado del proyecto.

### 2.1. `test`: ¿la suite del backend pasa en una máquina limpia?

Configura un entorno limpio que permita ejecutar la suite de tests del backend.

Requisitos:

- Utiliza Node.js 24, respetando la versión requerida por el proyecto.
- Instala las dependencias necesarias de forma reproducible.
- Configura PostgreSQL como contenedor de servicio utilizando la imagen `pgvector/pgvector:pg17`.
- Publica el puerto 5432 del contenedor sobre el puerto 54411 del runner.
- Utiliza la siguiente configuración de la base de datos de pruebas:
  - Usuario: `flowsync`.
  - Contraseña: `flowsync`.
  - Base de datos: `flowsync_test`.
- Configura un health check mediante `pg_isready` para garantizar que PostgreSQL esté disponible antes de ejecutar los tests.
- Revisa las variables de entorno obligatorias definidas en `backend/start/env.ts` y declara, en el entorno del trabajo, aquellas que no estén disponibles en `backend/.env.test`. Utiliza como referencia el workflow `openapi.yml`.
- Ejecuta los tests utilizando exactamente `make test`. No sustituyas este comando por llamadas directas a `node ace` ni dupliques la lógica del Makefile.
- Publica el recuento real de tests en el resumen de la ejecución de GitHub Actions mediante `$GITHUB_STEP_SUMMARY`, incluyendo, cuando estén disponibles, los tests ejecutados, superados, fallidos y omitidos.
- Procura publicar el resumen también cuando fallen los tests, sin ocultar ni alterar el código de salida original.

### 2.2. `image`: ¿el artefacto se puede fabricar desde cero?

Comprueba que la imagen Docker del backend puede construirse correctamente en un entorno limpio.

Requisitos:

- Utiliza exactamente `make image`.
- No arranques el contenedor.
- No publiques la imagen en ningún registro.
- Incluye un comentario explícito en el workflow indicando que este trabajo únicamente valida la construcción de la imagen, pero no garantiza que la aplicación pueda arrancar ni funcionar correctamente dentro del contenedor.

### 2.3. `lint-workflows`: ¿los propios archivos del pipeline son válidos?

Valida todos los workflows de GitHub Actions mediante el objetivo creado anteriormente.

Requisitos:

- Ejecuta exactamente `make ci-lint`.
- No instales actionlint directamente en el runner.
- El trabajo debe fallar si actionlint detecta algún error.

### 2.4. `infra-plan`: ¿qué cambiaría en la infraestructura si se fusiona el pull request?

Genera un plan de cambios de infraestructura en Railway.

Requisitos:

- Ejecuta este trabajo únicamente para pull requests que contengan cambios en `.railway/**`.
- Ejecuta el trabajo únicamente si el pull request procede del propio repositorio, nunca de un fork.
- Utiliza la acción oficial `railwayapp/config`, correspondiente a la versión `v1.2.0`, fijada a su SHA de commit completo.
- Configura `command: plan`.
- Proporciona el token mediante el secreto de GitHub Actions `${{ secrets.RAILWAY_TOKEN }}`, utilizando el parámetro o variable de entorno que establezca la documentación oficial de la acción.
- Configura los permisos mínimos necesarios para que el resultado del plan se publique como comentario del pull request.
- No ejecutes cambios reales sobre la infraestructura.

### 2.5. `infra-apply`: ¿se pueden aplicar los cambios de infraestructura aprobados?

Aplica los cambios de infraestructura en Railway cuando se fusiona un pull request.

Requisitos:

- Ejecuta este trabajo únicamente cuando el pull request se haya fusionado efectivamente, no cuando simplemente se haya cerrado.
- Limita su ejecución a pull requests que contengan cambios en `.railway/**` y procedan del propio repositorio.
- Utiliza la misma acción oficial `railwayapp/config`, correspondiente a la versión `v1.2.0`, fijada al mismo SHA de commit completo.
- Configura `command: apply`.
- Utiliza el secreto `${{ secrets.RAILWAY_TOKEN }}`.
- Garantiza que se aplica la configuración correspondiente al código fusionado, no a una referencia obsoleta del pull request.
- No ejecutes manualmente este trabajo durante la implementación ni durante las pruebas locales.

## 3. Requisitos generales del workflow

### Eventos y condiciones de ejecución

Configura los eventos y las condiciones necesarios para que:

- Los trabajos `test`, `image` y `lint-workflows` se ejecuten ante pushes y pull requests activos.
- Los tres trabajos anteriores se ejecuten en paralelo, sin dependencias innecesarias entre ellos.
- `infra-plan` se ejecute exclusivamente en los pull requests que cumplan sus condiciones.
- `infra-apply` se ejecute exclusivamente cuando se fusionen los pull requests que cumplan sus condiciones.
- Los filtros de infraestructura no impidan ejecutar los trabajos generales de integración continua cuando los cambios afecten únicamente al código de la aplicación.
- Los trabajos generales no se ejecuten innecesariamente por el simple cierre de un pull request.

### Concurrencia

Utiliza la configuración `concurrency` de GitHub Actions para cancelar las ejecuciones anteriores de CI cuando llegue un nuevo push a la misma rama.

Evita que las ejecuciones de ramas o pull requests diferentes se cancelen entre sí y que una nueva ejecución ordinaria de CI interrumpa accidentalmente una aplicación de infraestructura.

### Permisos

- Aplica el principio de mínimo privilegio.
- Declara explícitamente los permisos necesarios para cada trabajo.
- No utilices `permissions: write-all`.
- No concedas permisos de escritura a los trabajos que únicamente necesitan leer el repositorio.
- Concede a los trabajos de infraestructura únicamente los permisos requeridos por la acción utilizada.

### Versionado y seguridad de las acciones

Todas las acciones externas utilizadas, incluidas las acciones oficiales de GitHub, deben estar fijadas a su SHA de commit completo de 40 caracteres.

Para cada acción:

- Consulta su repositorio oficial mediante la red.
- Resuelve el SHA real correspondiente a la versión seleccionada.
- No inventes identificadores ni utilices valores obtenidos de memoria.
- Si la etiqueta corresponde a un objeto Git anotado, resuelve el SHA del commit al que apunta.
- Incluye un comentario junto al SHA indicando la etiqueta de versión correspondiente.
- Verifica que el SHA pertenece al repositorio oficial de la acción.

Si no puedes resolver algún SHA o verificar la existencia de una acción, informa del bloqueo. No sustituyas silenciosamente el SHA por una etiqueta de versión.

### Gestión de secretos

- No introduzcas secretos, tokens ni credenciales reales en ningún fichero.
- No modifiques los ficheros `.env`.
- No solicites ni intentes recuperar el valor de `RAILWAY_TOKEN`.
- No generes tokens ficticios para simular que la integración con Railway funciona.
- Los valores de configuración exclusivos de la base de datos de pruebas pueden declararse directamente, tal como exige el ejercicio.
- La ausencia del secreto de Railway no debe impedir la ejecución de los trabajos generales de CI.
- No utilices `pull_request_target` como mecanismo para proporcionar secretos a código procedente de forks.
- No crees cuentas, contrates servicios ni despliegues infraestructura real.

## 4. Validación

Una vez implementados los cambios:

1. Ejecuta `make ci-lint` desde la raíz del repositorio.
2. Comprueba que actionlint termina con código de salida 0 y sin diagnósticos.
3. Si detecta algún error, registra el mensaje original, explica su causa, corrígelo y vuelve a ejecutar la validación.
4. Revisa las condiciones de ejecución de los cinco trabajos.
5. Comprueba que todos los SHA utilizados corresponden a las versiones indicadas en sus comentarios.
6. Verifica que el workflow no contiene secretos ni permisos excesivos.
7. Comprueba que el recuento de tests se publica en el resumen de GitHub Actions y que los fallos de los tests siguen provocando el fallo del trabajo.

Revisa estáticamente el comportamiento esperado del pipeline en los siguientes escenarios:

- Push con cambios en el backend.
- Pull request interno sin cambios de infraestructura.
- Pull request interno con cambios en `.railway/**`.
- Pull request procedente de un fork.
- Pull request cerrado sin fusionar.
- Pull request fusionado con cambios de infraestructura.
- Nuevo push mientras existe una ejecución anterior de CI en la misma rama.

Distingue claramente entre las comprobaciones realizadas realmente y aquellas que únicamente se han validado mediante la revisión del código.

## 5. Restricciones

- Limita las modificaciones a `.github/workflows/ci.yml` y al Makefile de la raíz.
- No modifiques el código fuente del backend.
- No modifiques los workflows existentes.
- No modifiques el Dockerfile ni el `.dockerignore` creados en la parte A.
- No añadas dependencias al proyecto.
- No modifiques la infraestructura de Railway.
- No realices commits ni pushes.
- Si algún requisito no puede cumplirse sin modificar otros ficheros, informa del problema antes de ampliar el alcance.

## 6. Entregable

Al finalizar, proporciona un informe que incluya:

- Ficheros creados o modificados.
- Descripción de los cinco trabajos y sus condiciones de ejecución.
- Tabla de acciones utilizadas, versión, SHA completo y fuente oficial consultada para resolverlo.
- Permisos asignados a cada trabajo y su justificación.
- Mecanismo utilizado para publicar el recuento de tests.
- Resultado de `make ci-lint`, incluyendo su código de salida.
- Errores detectados durante la validación, mensajes originales y correcciones aplicadas.
- Tabla de escenarios indicando qué trabajos se ejecutarían en cada caso.
- Limitaciones y comprobaciones pendientes que requieran una ejecución real en GitHub Actions o acceso a Railway.

No des por válida ninguna comprobación que no hayas podido realizar.

```

**Qué salió:** 
````
El pipeline está escrito y `make ci-lint` termina con código 0, pero **nada se ha ejecutado todavía en GitHub y la parte de Railway está sin probar**: no hay carpeta `.railway/` ni secreto `RAILWAY_TOKEN`. No he hecho commit ni push.

## Ficheros
- `.github/workflows/ci.yml` (nuevo)
- `Makefile` (añadido `ci-lint`)

## Trabajos

| Trabajo          | Cuándo se ejecuta                                           | Permisos                                                 | Por qué esos permisos                                                    |
| ---------------- | ----------------------------------------------------------- | -------------------------------------------------------- | ------------------------------------------------------------------------ |
| `test`           | push, y PR no cerrado                                       | `contents: read`                                         | Solo lee el código                                                       |
| `image`          | igual                                                       | `contents: read`                                         | Solo lee el código. Construye con `make image`, sin arrancar ni publicar |
| `lint-workflows` | igual                                                       | `contents: read`                                         | Solo lee el código. Ejecuta `make ci-lint`                               |
| `infra-plan`     | PR no cerrado, del propio repositorio                       | `contents: read`, `pull-requests: write`                 | Comentar el plan en el PR                                                |
| `infra-apply`    | PR fusionado en la rama por defecto, del propio repositorio | `contents: read`, `actions: read`, `pull-requests: read` | Descargar el plan guardado y listar los ficheros del PR                  |

El workflow parte de `permissions: {}` y ningún trabajo depende de otro.

**Dónde se aparta de lo pedido**
- **Choque de puertos:** `make test` levanta `db-test` en el 54411, que ya ocupa el contenedor de servicio. Un paso genera en el runner un añadido de Compose que le quita el puerto. `make test` se ejecuta tal cual.
- **Filtro `.railway/**`:** un `if` no ve los ficheros cambiados. Los trabajos de infraestructura los consultan en su primer paso; sin cambios, salen **en verde, no como omitidos**, y no llaman a Railway.
- **`infra-apply`:** solo al fusionar en la rama por defecto, para que una fusión en una rama de trabajo no toque Railway.
- **CLI de Railway:** fijado en `5.77.1` en vez de `latest`.

## Acciones

| Acción               | Versión | SHA                                        | Fuente                                                                           |
| -------------------- | ------- | ------------------------------------------ | -------------------------------------------------------------------------------- |
| `actions/checkout`   | v7.0.1  | `3d3c42e5aac5ba805825da76410c181273ba90b1` | [repositorio oficial](https://github.com/actions/checkout/releases/tag/v7.0.1)   |
| `actions/setup-node` | v7.2.0  | `8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce` | [repositorio oficial](https://github.com/actions/setup-node/releases/tag/v7.2.0) |
| `railwayapp/config`  | v1.2.0  | `9e17d413dbe219f19d62538d9c06b5dbb5e9abf8` | [repositorio oficial](https://github.com/railwayapp/config/tree/v1.2.0)          |

Resolví cada etiqueta con la API de GitHub; ninguna era anotada, y los tres commits están en `main` de su repositorio. El de Railway no está firmado, y ya existe una v1.3.0.

## Recuento de tests
`make test` guarda su salida con `tee`, con `pipefail` para conservar el código de salida. Un paso posterior, que corre también si fallan, lee la línea `Tests …` de Japa y escribe una tabla en `$GITHUB_STEP_SUMMARY`.

## Comprobado en local
- **`make ci-lint`:** código 0, sin diagnósticos, sobre los 4 workflows. Con un workflow roto a propósito falla (`make` devuelve 2).
- **Trabajo `test`**, en un clon limpio con los puertos desplazados:
  - Con todo correcto, 69 de 69.
  - Añadiendo un test fallido, uno omitido y uno pendiente, el paso sale con 2 y el resumen muestra 72 en total, 1 fallido, 1 omitido y 1 pendiente.
  - Si la suite no llega a ejecutarse, el resumen dice «Recuento no disponible».
- **`make image`:** construye en ese clon.
- **Detección de `.railway/`:** probada con un `gh` simulado (con cambios, sin ellos, renombrado y fallo de la API).
- **SHA, permisos y secretos:** los SHA coinciden con sus etiquetas, el único secreto referenciado es `RAILWAY_TOKEN` y no hay `pull_request_target`.

## Errores encontrados
`actionlint` no dio ninguno. En la simulación apareció el esperado:

```
Bind for 0.0.0.0:55411 failed: port is already allocated
make: *** [Makefile:73: db-up] Error 1
```

Lo corrige el añadido de Compose. Antes descarté `MAKEFLAGS=--old-file=db-up`, que no salta ese objetivo.

## Escenarios (solo revisión del código)

| Escenario                             | `test`, `image`, `lint-workflows` | `infra-plan`        | `infra-apply`    |
| ------------------------------------- | --------------------------------- | ------------------- | ---------------- |
| Push con cambios en backend           | Sí                                | No                  | No               |
| PR interno sin infraestructura        | Sí                                | Verde, sin Railway  | No               |
| PR interno con `.railway/**`          | Sí                                | Plan y comentario   | No               |
| PR desde un fork                      | Sí                                | No                  | No               |
| PR cerrado sin fusionar               | No                                | No                  | No               |
| PR fusionado con infraestructura      | Sí, por el push a `main`          | No                  | Aplica           |
| Nuevo push con una ejecución en curso | Cancela la anterior               | Cancela la anterior | Nunca se cancela |

En un PR interno los tres generales corren dos veces, por el push y por el PR.

## Limitaciones y pendientes
- **Falta ejecutar en GitHub:** eventos, condiciones, concurrencia y el resumen en la interfaz.
- **Falta Railway:** token, `.railway/`, plan, comentario y `apply`. Al crear `.railway/` puede hacer falta un `package.json` en la raíz, porque la acción solo instala dependencias allí.
- **SHA solo en el primer nivel:** `railwayapp/config` usa por dentro otras acciones por etiqueta, y los tres workflows que ya existían también.
- **Borrados:** fusionar aprueba también los que muestre el plan (`confirm-destructive` sigue en `true`).
- **Dos fusiones de infraestructura casi a la vez:** según la documentación de la acción, el segundo `apply` falla por plan caducado y habría que abrir otro PR. No puse una cola porque `actionlint` 1.7.12 no admite [`queue: max`](https://github.blog/changelog/2026-05-07-github-actions-concurrency-groups-now-allow-larger-queues).

## Restos de la simulación
Quedan dos volúmenes de Docker: un hook bloqueó mi `down -v` y no lo he rodeado. Tus contenedores siguen como estaban. Para borrarlos:

```bash
docker volume rm flowsync-ci-sim_db-data 3b2283674290cc28db125853bc9564473fdb7d50a481089b39ca120fae1b723f
```
````



---

## Prompt 5

**Modelo:** Sonnet 5.5 Low
**Herramienta:** Claude Code

```
La imagen final no lleva el código fuente ni las dependencias de desarrollo. Si pesa lo mismo que tu carpeta de trabajo, la segunda etapa se está copiando todo.

Ningún .env viajó dentro, y ninguna variable tiene valor escrito en el Dockerfile. Ese es el fallo que más caro sale y no lo canta nadie.

Tienes el mensaje literal del arranque sin variables, copiado entero. Es el dato del ejercicio, y reconstruirlo de memoria no vale.

make ci-lint se queda en silencio con código 0. Si canta, apunta lo que dijo: eso también es entrega.

Cada acción de terceros está fijada a su SHA completo, resuelto por red y no de memoria. Una etiqueta de versión se puede mover debajo de ti.

La tercera línea nombra cosas concretas que tu pipeline no comprueba, no «faltan cosas».
```

**Qué salió:** Me ha indicado lo que falta, y lo he corregido manualmente
````
Los seis puntos técnicos se cumplen, pero **los dos ficheros necesitan correcciones**. No he editado ninguno.

## Tus seis puntos

| Punto                                     | Estado | Comprobación                                                                                                                                            |
| ----------------------------------------- | ------ | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Sin fuentes ni dependencias de desarrollo | ✅     | 0 ficheros `.ts`; `/app` ocupa 57 MB frente a 192 MB de `backend/`. La única dependencia de desarrollo es `@types/node`, que arrastra una de producción |
| Sin `.env` ni valores en el Dockerfile    | ✅     | 0 ficheros `.env` en la imagen y ningún `ENV` ni `ARG` en el Dockerfile                                                                                 |
| Mensaje de arranque literal y entero      | ❌     | En `HALLAZGOS.md` solo están las 12 líneas, sin la excepción completa                                                                                   |
| `make ci-lint` en silencio, código 0      | ✅     | Repetido ahora: sin salida, código 0                                                                                                                    |
| Acciones fijadas por SHA                  | ✅     | Las tres coinciden con su etiqueta, consultadas ahora por red                                                                                           |
| Tercera línea concreta                    | ✅     | Nombra cosas concretas                                                                                                                                  |

## Qué corregir en `HALLAZGOS.md`

1. **Dato erróneo:** pone `Content size: 7.1MB` y son **71.1MB**.
2. **Mensaje literal:** sustituye la lista del punto 2 por esto:

```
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

3. **Dependencia del sistema:** añade que no hizo falta ninguna.
4. **Formato:** el propio fichero pide «una sola línea por punto» y tienes varias. El mensaje literal necesita su bloque, pero el resto puedes condensarlo.

## Qué corregir en `prompts.md`

- **Apartados vacíos:** sobran los 11 `## Prompt n` del final, que son plantilla sin rellenar.
- **«Qué salió»:** en el Prompt 2 sigue el texto de ejemplo y en el Prompt 4 está vacío. Es opcional, así que rellénalo o bórralo.

No he encontrado claves ni correos reales en ninguno de los dos.

¿Quieres que aplique estas correcciones en los dos ficheros?
````
