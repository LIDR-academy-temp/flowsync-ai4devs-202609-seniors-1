# Hallazgos

Las tres líneas del ejercicio, con lo que medí y no con lo que suponía.

## 1. Cuánto pesa la imagen y qué tuvo que escribir el Dockerfile que mi máquina daba por hecho

**268 MB**, de los cuales **175 MB son la base `node:24-alpine`**: la aplicación aporta **93 MB**.
La carpeta de trabajo `backend/` pesa **138 MB**, de los que **137 MB son `node_modules`**. Es decir:
la imagen es más grande que la carpeta **y aun así la multietapa funcionó**, porque esos 93 MB son
lo compilado más las dependencias de producción, mientras que los 137 MB locales incluyen las de
desarrollo y todo el TypeScript. Lo que no viaja se ve en la resta, no en el total.

**Lo que hubo que declarar y en mi portátil ya estaba:**

- **La versión.** Node 24 está instalado en mi máquina desde hace meses; en una vacía hay que
  nombrarlo. El agente no se lo inventó: lo sacó de que `@adonisjs/core`, `@adonisjs/lucid` y
  `@adonisjs/assembler` declaran `node >=24.0.0`.
- **El paso de construcción.** En local nunca ejecuto `npm run build`: `npm run dev` compila al
  vuelo. La imagen obliga a que exista un artefacto compilado, y con él la instalación de
  dependencias de producción **dentro de `build/`**, un paso que en mi máquina no existe porque
  `node_modules` ya lo tiene todo.
- **El permiso de escritura, que es el que no esperaba.** La imagen corre como el usuario `node`,
  sin privilegios, sobre ficheros de root. Al arrancar, la aplicación intentó escribir
  `/app/.adonisjs/server/routes.d.ts` y salió `EACCES: permission denied`. En mi portátil esa
  escritura **siempre funciona porque la carpeta es mía**, así que nadie la había visto nunca. No
  impide arrancar —es un aviso y el servidor sigue—, pero es exactamente el tipo de suposición que
  esta lección dice que sólo aparece partiendo de un sistema vacío. El comentario que el propio
  agente escribió en el Dockerfile dice *«los ficheros quedan de root: el proceso los lee, no los
  modifica»*: **la ejecución demostró que esa frase es falsa fuera de producción.**

## 2. Qué reclamó el contenedor al arrancar sin variables

`docker run --rm flowsync-api:local`, sin una sola variable, muere con código 1 y esta lista:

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

**Son 12.** Clasificadas por la pregunta de la lección —*¿qué pasaría si esto apareciera mañana en
un registro público?*—:

| | Cuántas | Cuáles |
|---|---:|---|
| **Secreto** (su conocimiento da acceso) | **2** | `APP_KEY`, que firma sesiones y cookies, y `DB_PASSWORD` |
| **Configuración** (si se publicara no pasa nada) | **10** | `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_URL`, `SESSION_DRIVER`, `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_DATABASE` |

`DB_USER` y `DB_HOST` son el caso dudoso: por sí solos no dan acceso, pero son reconocimiento para
quien ya tenga la contraseña. Los dejo en configuración **porque tratar configuración como secreto
hace el sistema opaco sin ganar nada**, que es lo que avisa la lección.

**Y una diferencia contra `backend/.env`:** ese archivo declara **13** variables. La que sobra es
**`TZ`**, que no la reclama nadie: `start/env.ts` no la valida. Es decir, está puesta y **ninguna
comprobación se enteraría si desapareciera**.

## 3. Qué NO comprueba mi pipeline

La columna de la derecha de la tabla del módulo, rellena para mis cinco trabajos:

- **Que la imagen arranque.** El trabajo `image` ejecuta `make image` y nada más; su propio
  comentario lo dice. Afirma que el artefacto se fabrica, **no que el proceso viva**. Las 12
  variables de arriba no las mira nadie en CI.
- **Que esas 12 variables existan en el entorno de destino.** Es literalmente el escenario de la
  lección 3: siete pasos en verde y un servicio en bucle de reinicios por una variable que faltaba.
  **Mi pipeline tiene el mismo hueco.**
- **Que el servicio responda después de desplegar.** No hay despliegue, luego tampoco comprobación
  posterior. Es la última fila de la tabla, y está vacía.
- **Que los SHA a los que fijo las acciones existan.** Esto lo comprobé a propósito: copié el
  workflow fuera del repositorio, cambié `actions/checkout@3d3c42e5…` por
  `actions/checkout@PENDIENTE-SHA-QUE-NO-EXISTE` y pasé actionlint. **Salió en silencio, con código
  0.** Así que `make ci-lint` verde **no afirma que las acciones se resuelvan**: sólo que el archivo
  está bien escrito.
- **Nada del frontend.** Ningún trabajo entra en `frontend/`. Ni tipos, ni construcción, ni las
  comprobaciones de interfaz que entraron en el módulo anterior.
- **Si las dependencias son seguras o están al día.** No hay auditoría ni alertas encendidas. El
  `npm ci` de la imagen avisó de *«10 vulnerabilities (7 moderate, 1 high, 2 critical)»* y **ningún
  paso se pone rojo por ello**: es un informe, no un guardarraíl.
- **Que el documento OpenAPI siga al día.** Lo comprueba `openapi.yml`, que es otro workflow. **El
  mío, solo, no lo afirma**, y conviene decirlo porque es fácil leer «está todo en verde» como si
  lo cubriera todo.
- **Nada de infraestructura en esta misma entrega.** `infra-plan` sólo corre si el pull request
  viene del propio repositorio, y **éste llega desde un fork**. En mi pull request ese trabajo **no
  se ejecuta**, así que el plan que debería ser *la revisión* no aparece por ninguna parte. No está
  roto: es la frontera de confianza de la lección 4 funcionando. Pero el efecto práctico es que **de
  los cinco trabajos, dos no se ven correr nunca aquí**.

- **Y, en este pull request concreto, nada en absoluto.** Comprobado tras abrirlo: los cuatro
  workflows del repositorio —`CI`, `OpenAPI`, `revisor` y `chromatic`— quedaron encolados con
  estado `action_required`, **0 segundos de ejecución**, esperando a que un mantenedor los apruebe,
  porque en un repositorio público las Actions de quien colabora por primera vez no arrancan solas.
  Así que **de los cinco trabajos que escribí, los cinco llevan ejecutados cero**: dos no correrían
  igualmente por venir de un fork, y los otros tres ni siquiera han empezado. Lo único que afirma
  algo sobre este pipeline hoy es **`make ci-lint` en mi máquina**, que es precisamente la capa que
  la lección 3 describe como la que *«vive en tu configuración»*.

**Mi duda:** la que más me incomoda de la lista no es ninguna de las que faltan, sino la cuarta.
Fijar acciones a un SHA es la disciplina que el módulo pide, y **la herramienta que valida el
pipeline no comprueba la parte que importa de esa disciplina**. Un `@PENDIENTE-SHA` olvidado llega
hasta que alguien ejecute el workflow de verdad. ¿Se cubre con otra herramienta, o se asume que lo
cazará la primera ejecución?
