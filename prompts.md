# Prompts

Los tres prompts del ejercicio, en el orden en que se lanzaron. Todos con el mismo modelo y la
misma herramienta: **Claude Code en modo no interactivo** (`claude -p`, con `--continue` a partir
del segundo para seguir la misma conversación).

Que fuera no interactivo importa para leer el prompt 2: **el agente se quedó sin red y, en vez de
rellenar los identificadores de memoria, dejó el archivo roto a propósito.**

---

## Prompt 1 — la imagen

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --model opus`)

```
Quiero empaquetar la API de este proyecto en una imagen y poder construirla, arrancarla y pararla desde el Makefile de la raíz. Escribe los archivos, no los ejecutes.

Un backend/Dockerfile en dos etapas:

- En la de construcción, la misma línea de Node que exige el proyecto, instalando todas las dependencias con npm ci y compilando con npm run build.
- En la final, una imagen base de esa misma línea de Node lo más pequeña posible. Que lleve solo lo compilado, y dentro de ello las dependencias de producción. Que no viajen ni el código fuente, ni las dependencias de desarrollo, ni ningún archivo de entorno.
- Que corra con un usuario sin privilegios, exponga el 3333 y arranque el servidor compilado.
- Ninguna variable de entorno con valor dentro del Dockerfile: la configuración entra al arrancar el contenedor, no al construir la imagen.

Un backend/.dockerignore que deje fuera node_modules, build, tmp y cualquier archivo de entorno.

Y tres atajos en el Makefile de la raíz, con estos nombres exactos:

- image: construye la imagen con la etiqueta flowsync-api:local.
- image-run: la arranca en segundo plano con el nombre de contenedor flowsync-api-local, publicando el puerto IMAGE_PORT (por defecto 3334) sobre el 3333 del contenedor, pasándole backend/.env como fichero de entorno y forzando encima HOST=0.0.0.0, DB_HOST=host.docker.internal y APP_URL apuntando a localhost con el puerto publicado. Que termine consultando con curl la raíz de ese puerto.
- image-stop: para y borra el contenedor.

Sigue el estilo del Makefile y de los workflows que ya hay en el repositorio, comentarios en castellano incluidos.
```

**Qué salió:** los tres archivos a la primera, sin ejecutar nada. Dos etapas sobre `node:24-alpine`,
con la versión justificada desde los `engines` de `@adonisjs/core`, `lucid` y `assembler`; manifiestos
copiados antes que el código para no invalidar la capa del `npm ci`; usuario `node`; `CMD` llamando
a Node directamente *«para que el SIGTERM de `docker stop` llegue al servidor»*.

Y **enumeró por su cuenta cuatro cosas que podían fallar al probarlo**, sin que nadie se lo pidiera.
La primera acertó de lleno: que `compose.yaml` publica la base sólo en `127.0.0.1` y que **desde un
contenedor `host.docker.internal` no llega ahí**. Es el problema de entorno con el que yo ya me había
peleado antes de lanzarlo.

> Medido tras este prompt: imagen de **268 MB** (base `node:24-alpine` 175 MB), las **12 variables**
> del arranque en seco, y `{"hello":"world"}` respondiendo desde el contenedor.

---

## Prompt 2 — el pipeline

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --continue --model opus`)

```
Ahora escribe el pipeline del repositorio: un .github/workflows/ci.yml y un atajo ci-lint en el Makefile de la raíz. Escribe los archivos; el ci-lint lo ejecuto yo.

El atajo ci-lint tiene que validar todos los workflows de .github/workflows/ con actionlint sin instalar nada: usando su imagen oficial de Docker, rhysd/actionlint:1.7.12, montando la raíz del repositorio y con la salida en color.

El workflow tiene cinco trabajos, y cada uno responde a una pregunta distinta:

- test: ¿la suite del backend pasa en una máquina limpia? Con PostgreSQL como contenedor de servicio, imagen pgvector/pgvector:pg17, publicado en el puerto que backend/.env.test ya espera, con el usuario, la contraseña y la base que ese archivo espera, y esperando a que esté sano. Que ejecute exactamente make test, el mismo comando que corro en mi máquina, nada de llamar a node ace a mano. Las variables que backend/start/env.ts exige y que no están en .env.test van en el entorno del trabajo, igual que hace el workflow de OpenAPI.
- image: ¿el artefacto se puede fabricar desde cero? Que ejecute make image y nada más. Sin arrancar el contenedor: este trabajo afirma que la imagen se construye, no que arranque, y quiero ese límite escrito en un comentario.
- lint-workflows: ¿los propios archivos del pipeline son válidos? make ci-lint.
- infra-plan: ¿qué cambiaría en la infraestructura si esto se fusiona? Solo en pull requests que toquen .railway/**, y solo si el pull request viene del propio repositorio y no de un fork, porque un fork no recibe los secretos. Con la acción oficial railwayapp/config en su versión v1.2.0, con el comando de plan y el token en el secreto RAILWAY_TOKEN, para que el plan se publique como comentario del pull request.
- infra-apply: el mismo plan pero aplicando, solo cuando el pull request se fusiona.

Y para todo el archivo:

- Permisos mínimos declarados por trabajo, nunca write-all.
- Cada acción de terceros fijada a su SHA de commit completo, con la etiqueta de versión en un comentario al lado. Resuelve esos SHA por red, no de memoria.
- test, image y lint-workflows en paralelo.
- Que se cancele la ejecución anterior si llega otro push a la misma rama.
- El recuento de tests publicado en el resumen de la ejecución, no en un echo que se pierde en el registro.

Sigue el estilo de openapi.yml y revisor.yml, que ya están en el repositorio, comentarios en castellano incluidos.
```

**Qué salió:** el workflow completo, **y una negativa razonada**. No tenía red (`git ls-remote`,
`gh api` y WebFetch bloqueados en esa sesión) y, en lugar de poner los identificadores de memoria,
escribió `@PENDIENTE-SHA` en cada `uses:` con su etiqueta al lado, explicando que *«así fallará al
resolver la acción en vez de correr sin fijar»*. Marcó además como **sin comprobar** los nombres de
entrada de la acción de Railway, porque no pudo leer su `action.yml`.

Hizo también **un cambio que yo no pedí y sin el cual el trabajo `test` no funcionaría**: `make test`
encadena `migrate` → `db-up` → `docker compose up db db-test`, y en el runner el `db-test` de compose
chocaría por el puerto con el contenedor de servicio. Añadió que `db-up` y `migrate` miren la variable
`CI`, de modo que en CI no se levanta compose y se migra sólo la base de pruebas.

Y corrigió una premisa mía: el filtro de `.railway/**` **no puede ir en `on:`**, porque dejaría sin
correr los otros tres trabajos; lo resolvió consultando los ficheros del pull request en el primer
paso.

---

## Prompt 3 — los identificadores, resueltos por red

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --continue --model opus`)

```
Aquí tienes lo que te faltaba, resuelto por red.

SHA de commit de cada acción, con la versión exacta a la que apunta la etiqueta móvil:

- actions/checkout: 3d3c42e5aac5ba805825da76410c181273ba90b1 (la etiqueta v7 apunta hoy a v7.0.1)
- actions/setup-node: 8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce (la etiqueta v7 apunta hoy a v7.2.0)
- railwayapp/config: 9e17d413dbe219f19d62538d9c06b5dbb5e9abf8 (v1.2.0)

Y el action.yml de railwayapp/config v1.2.0 declara estas entradas, que no son las que supusiste:

- command: obligatoria. "plan" en el pull request, "apply" en el pull request fusionado.
- railway-token: obligatoria. Es el nombre real; no se llama token.
- comment: opcional, por defecto "true". Publica o actualiza el comentario del plan en el pull request, solo en plan.
- confirm-destructive: opcional, por defecto "true". Pasa --confirm-destructive al aplicar. Poniéndola a "false", una aplicación destructiva falla en vez de seguir.
- cli-version, artifact-name, plan-path, github-token: opcionales, con valores por defecto.

Sustituye los PENDIENTE-SHA por esos identificadores, con la versión en el comentario de al lado, y corrige el nombre de la entrada del token.

Sobre confirm-destructive: la lección de este módulo insiste en que la palabra destroy del plan es la única revisión que existe, así que no quiero que una aplicación destructiva pase sola por defecto. Ponla a "false" y explica en un comentario qué significa eso.

Quita también las marcas de "sin comprobar" que dejaste, ya que están comprobadas.
```

> **Por qué este prompt existe y no rompe la medida:** el prompt 2 no se quedó corto por no saber
> escribir el pipeline, sino **porque le faltaba un dato que sólo se obtiene de la red**, y tuvo la
> disciplina de no inventarlo. Lo que este prompt aporta son **tres identificadores y la lista de
> entradas de una acción**: datos, no diseño. La única decisión mía es `confirm-destructive: false`,
> y va argumentada desde la lección.
>
> **Y el agente tenía razón en lo que marcó:** la entrada **no se llama `token`, se llama
> `railway-token`**. Comprobado en el `action.yml` de la versión fijada.

**Qué salió:** los seis `uses:` fijados con su versión exacta en el comentario, el nombre de la
entrada corregido en los dos trabajos, `confirm-destructive: 'false'` con su explicación, y **una
corrección más que no pedí**: bajó el permiso de `infra-apply` de `pull-requests: write` a `read`,
razonando desde el `action.yml` que al aplicar no se comenta nada.

Después: `make ci-lint` se quedó **en silencio, con código 0**.
