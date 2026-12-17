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

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Quiero instrumentar un servicio de observabilidad para el backend. Añade a compose.yaml un servicio llamado observability con la imagen grafana/otel-lgtm, publicando el 3000 (la interfaz), el 4317 y el 4318 (la recepción). El nombre del servicio importa: docker compose up -d observability es lo que lo levanta solo a él, sin tocar las bases de datos. Prepárame un prompt para montarlo.
```

**Qué salió:** funcionó a la primera
````
Aquí tienes el prompt, ajustado a cómo está escrito tu `compose.yaml` (comentarios en castellano, puertos entre comillas simples, sin `version:`, healthchecks en los servicios):

```text
Añade a `compose.yaml` (raíz del repo) un servicio nuevo llamado exactamente
`observability`, para recibir la telemetría OpenTelemetry del backend.

Requisitos:
- Imagen: `grafana/otel-lgtm`. Fíjala a una versión concreta (mira la última
  etiqueta estable publicada; no uses `latest`) y deja un comentario con el porqué.
- Puertos publicados:
  - 3000 → interfaz de Grafana
  - 4317 → recepción OTLP por gRPC
  - 4318 → recepción OTLP por HTTP
  Publícalos solo en loopback (`127.0.0.1:3000:3000`, etc.), como ya hace `db`,
  y deja el motivo en un comentario.
- El nombre del servicio es contrato: `docker compose up -d observability` debe
  levantarlo a él solo, sin arrancar `db` ni `db-test`. Por tanto NO añadas
  `depends_on` hacia las bases de datos, ni al revés.
- Volumen con nombre para que los datos sobrevivan a `docker compose down`
  (declara el volumen en la sección `volumes:` junto a `db-data`). Mira en la
  documentación de la imagen cuál es la ruta de datos correcta.
- Healthcheck, en el estilo de los otros servicios (interval/timeout/retries/
  start_period), contra la interfaz en el 3000 (`/api/health`).
  Comprueba que `wget` o `curl` existen en la imagen antes de usarlos.
- Estilo: mismo formato que el resto del fichero, comentarios en castellano,
  puertos entre comillas simples, sin `version:`.
- Actualiza el comentario de cabecera del fichero para mencionar el servicio
  nuevo y cómo se levanta.

No toques `db`, `db-test`, el `Makefile` ni el backend (`backend/otel.ts` y
`backend/config/otel.ts` ya están en el árbol de trabajo sin commitear; déjalos).

Verificación (hazla y enséñame la salida):
1. `docker compose config -q` sin errores.
2. `docker compose up -d observability` levanta solo ese contenedor
   (`docker compose ps` no muestra `db` ni `db-test`).
3. El servicio llega a `healthy`; `curl -sf http://localhost:3000/api/health` responde.
4. `curl -s -o /dev/null -w '%{http_code}\n' -X POST http://localhost:4318/v1/traces
   -H 'Content-Type: application/json' -d '{}'` devuelve 200.
5. Para lo que hayas levantado tú, párelo con `docker compose stop observability`.

Estás en la rama `slo-mtg` (rama de trabajo): sigue en ella. No hagas commit
hasta que te lo pida.
```

Nota: lo he redactado como prompt y no he tocado `compose.yaml`. Si prefieres que lo monte yo directamente, dímelo.
````


---

## Prompt 2

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Añade a `compose.yaml` (raíz del repo) un servicio nuevo llamado exactamente
`observability`, para recibir la telemetría OpenTelemetry del backend.

Requisitos:
- Imagen: `grafana/otel-lgtm`. Fíjala a una versión concreta (mira la última
  etiqueta estable publicada; no uses `latest`) y deja un comentario con el porqué.
- Puertos publicados:
  - 3000 → interfaz de Grafana
  - 4317 → recepción OTLP por gRPC
  - 4318 → recepción OTLP por HTTP
  Publícalos solo en loopback (`127.0.0.1:3000:3000`, etc.), como ya hace `db`,
  y deja el motivo en un comentario.
- El nombre del servicio es contrato: `docker compose up -d observability` debe
  levantarlo a él solo, sin arrancar `db` ni `db-test`. Por tanto NO añadas
  `depends_on` hacia las bases de datos, ni al revés.
- Volumen con nombre para que los datos sobrevivan a `docker compose down`
  (declara el volumen en la sección `volumes:` junto a `db-data`). Mira en la
  documentación de la imagen cuál es la ruta de datos correcta.
- Healthcheck, en el estilo de los otros servicios (interval/timeout/retries/
  start_period), contra la interfaz en el 3000 (`/api/health`).
  Comprueba que `wget` o `curl` existen en la imagen antes de usarlos.
- Estilo: mismo formato que el resto del fichero, comentarios en castellano,
  puertos entre comillas simples, sin `version:`.
- Actualiza el comentario de cabecera del fichero para mencionar el servicio
  nuevo y cómo se levanta.

No toques `db`, `db-test`, el `Makefile` ni el backend (`backend/otel.ts` y
`backend/config/otel.ts` ya están en el árbol de trabajo sin commitear; déjalos).

Verificación (hazla y enséñame la salida):
1. `docker compose config -q` sin errores.
2. `docker compose up -d observability` levanta solo ese contenedor
   (`docker compose ps` no muestra `db` ni `db-test`).
3. El servicio llega a `healthy`; `curl -sf http://localhost:3000/api/health` responde.
4. `curl -s -o /dev/null -w '%{http_code}\n' -X POST http://localhost:4318/v1/traces
   -H 'Content-Type: application/json' -d '{}'` devuelve 200.
5. Para lo que hayas levantado tú, párelo con `docker compose stop observability`.

Estás en la rama `slo-mtg` (rama de trabajo): sigue en ella. No hagas commit
hasta que te lo pida.
```

**Qué salió:** Ya había instalado manualmente el paquete otel por lo que esto no lo ha hecho, sólo ha instalado el servicio.
```
El servicio `observability` está añadido a `compose.yaml` y funciona. No he hecho commit y sigo en `slo-mtg`.

- **Imagen:** `grafana/otel-lgtm:0.43.0`. Es la última versión numerada (publicada el 2026-12-11), y el comentario explica por qué no uso `latest`.
- **Puertos:** `127.0.0.1:3000`, `127.0.0.1:4317` y `127.0.0.1:4318`, solo en loopback como `db`.
- **Dependencias:** no hay `depends_on` en ningún sentido.
- **Volumen:** `observability-data` montado en `/data`. Es la ruta donde la imagen guarda Grafana, Loki, Prometheus y Pyroscope, y la comprobé dentro de la imagen.
- **Healthcheck:** `curl -sf http://127.0.0.1:3000/api/health`. `curl` existe en la imagen y `wget` no.
- **Cabecera:** actualizada para mencionar el servicio y cómo se levanta.

Verificación:
1. `docker compose config -q` no dio errores.
2. `docker compose up -d observability` arrancó solo ese contenedor. `db` y `db-test` ya estaban en marcha de antes (llevaban 40 minutos) y no se tocaron.
3. El servicio llegó a `healthy` en unos 20 segundos. `/api/health` respondió `database: ok` con Grafana 13.3.2.
4. El POST a `http://localhost:4318/v1/traces` devolvió 200.
5. Paré `observability` con `docker compose stop observability`. El volumen `observability-data` y el contenedor siguen ahí, parado.

Antes de commitear, ten en cuenta que `compose.yaml` es el único fichero que he modificado. Los cambios previos de OpenTelemetry (`backend/otel.ts` y compañía) siguen sin commitear, como estaban.
```


---

## Prompt 3

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
no veo que esté trazando, ten en cuenta estas tres características:
  Tres cosas que muerden, y conviene saberlas antes y no después:

  La línea de importación va la primera. El instalador mete import '../otel.js' como primera línea de backend/bin/server.ts. Si el agente la mueve, o si algo se importa antes, la instrumentación no engancha, no hay error, y simplemente no llega nada.

  Tres variables nuevas, en todos los sitios donde arranca la aplicación. El instalador añade APP_NAME, APP_VERSION y APP_ENV a la validación de entorno, así que tienen que existir en backend/.env, en backend/.env.example y en backend/.env.test, o la aplicación se cae al arrancar con un error de variable que falta. El nombre del servicio es APP_NAME=flowsync-api: es lo que después buscas en el destino.

  El puerto. El destino se fija con OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318 en backend/.env. Es el puerto del protocolo por HTTP (la misma vía que usa un navegador): si lo apuntas al 4317, que es el de gRPC, no llega nada y tampoco hay error.
```

**Qué salió:** He conectado al grafana y he comprobado que no me trazaba, he vuelto a pedirle que tenga en cuenta las características específicas
```
Ya traza: tras arreglarlo, Tempo recibió trazas de `flowsync-api` (`GET /api/v1/account/profile`, el nombre del servicio sale bien). Las busqué por la API de Grafana en el puerto 3000, tras lanzar tres peticiones al backend.

Las tres características que me pasaste, comprobadas:

1. **Importación primera:** estaba bien. `import '../otel.js'` sigue siendo la primera línea de `backend/bin/server.ts`.
2. **Variables:** aquí estaba fallando una parte.
   - `APP_NAME` valía `adonisjs_app` en `.env` y `.env.example`. Ahora es `flowsync-api` en los dos.
   - `backend/.env.test` no tenía ninguna de las tres variables, así que la suite de tests habría fallado al arrancar. Añadí `APP_NAME`, `APP_VERSION` y `APP_ENV`. No ejecuté la suite de tests para comprobarlo.
3. **Puerto:** faltaba `OTEL_EXPORTER_OTLP_ENDPOINT`. Lo añadí con `http://localhost:4318` en `.env` y en `.env.example`.

Paré el servidor que arranqué para la prueba. `observability` ya estaba en marcha antes, y lo dejé como estaba.

Cambios sin commitear:
- `backend/.env.example` y `backend/.env.test`.
- `backend/.env` también cambió, pero está en `.gitignore`.
- `prompts.md` sigue pendiente, sin tocar por mí.

¿Hago el commit de los dos `.env`? Sería `fix(backend): variables de OpenTelemetry en .env.example y .env.test`.
```


---

## Prompt 4

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Puedes escribir el siguiente objetivo de nivel de servicio (Service Level Objective, SLO) escrito en docs/slo/api.md para las rutas de /api/v1/tasks, con estos números y no otros:

el indicador (Service Level Indicator, SLI): la fracción de peticiones a esas rutas contestadas con un código menor de 500 y en menos de 500 milisegundos;

el objetivo: el 99% de esa fracción, sobre una ventana móvil de 28 días;

el presupuesto de error en peticiones, no solo en porcentaje, calculado para un volumen supuesto de 20.000 peticiones en la ventana.

No elijas otra ruta ni otro número. Lo que se compara en el directo es tu resultado con el de la clase, y para eso los insumos tienen que ser los mismos.
```

**Qué salió:** Me había olvidado de meter el slo en los docs, lo meto ahora antes de hacer la parte B.
```
He escrito `docs/slo/api.md`, con solo los números que pediste.

- **SLI:** fracción de peticiones a `/api/v1/tasks` con código menor de 500 y duración menor de 500 ms. Una petición es mala si falla cualquiera de las dos condiciones. Los 4xx cuentan como buenas.
- **Objetivo:** 99 % sobre una ventana móvil de 28 días.
- **Presupuesto de error:** 20.000 × 1 % = **200 peticiones malas** en la ventana, unas 7,1 al día. La petición 201 incumple el SLO.

Las rutas de tareas existen en `backend/start/routes.ts` (grupo `tasks`, con auth). El documento las incluye todas, con cualquier método. Añadí un párrafo que aclara que los 20.000 son un supuesto y no una medida.

No he hecho commit. Pásame `/commit` cuando quieras.
```


---

## Prompt 5

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Necesito definir el objetivo de nivel de servicio en docs/slo/api.md usando los números indicados arriba. Comprueba que el archivo incluya estos cuatro elementos:
- El indicador expresado como fracción, con numerador y denominador calculados a partir de los datos que ya guarda la instrumentación de cada petición: ruta, código de respuesta y duración.
- El objetivo de servicio y su ventana.
- El presupuesto expresado en número de peticiones, indicando el volumen supuesto y dejando claro que debe sustituirse por el volumen real.
- Una sola alerta, formulada como un síntoma que percibe quien usa el producto, no como una causa interna. Debe activarse cuando el ritmo de consumo del presupuesto indique que se agotará antes de que termine la ventana.
Deja explícitamente fuera del objetivo la búsqueda de tareas por parecido: llama a un proveedor externo y debe tener un objetivo de servicio y un presupuesto propios.
```

**Qué salió:** Completo el SLO con los cuatro elementos y la frontera.
```
He reescrito `docs/slo/api.md` con los cuatro elementos y la exclusión. Los números siguen siendo los mismos: 99 %, 28 días, 500 ms, 20.000 peticiones y 200 malas.

- **Indicador:** es una fracción con numerador y denominador definidos sobre los datos que ya guarda la instrumentación.
  - Denominador: toda petición con `http.route` que empieza por `/api/v1/tasks`.
  - Numerador: las del denominador con `http.response.status_code` menor de 500 y duración menor de 500 ms.
  - También cuentan como malas las peticiones sin código de respuesta, por ejemplo una conexión cortada.
- **Objetivo y ventana:** 99 % sobre 28 días móviles.
- **Presupuesto:** 200 peticiones malas con el volumen supuesto de 20.000. Hay una nota destacada que dice que ese volumen debe sustituirse por el real y que el presupuesto es `volumen real × 0,01`.
- **Alerta única:** «Quien usa FlowSync está viendo fallos o lentitud al trabajar con sus tareas, a un ritmo que agotará el presupuesto antes de que acabe la ventana». Se activa cuando el ritmo de consumo es ≥ 6 durante 6 horas, lo que agota el presupuesto en unos 4,7 días.
- **Fuera del objetivo:** la búsqueda de tareas por parecido, porque llama a un proveedor externo. Tendrá su propio objetivo y presupuesto.

Esa ruta no existe hoy en `routes.ts`. Por eso el documento dice que, si se publica bajo `/api/v1/tasks`, hay que excluirla de numerador y denominador.

El umbral de 6× durante 6 horas lo elegí yo, porque pediste «se agotará antes de que termine la ventana» sin dar cifra. Un ritmo ≥ 1 cumpliría la frase al pie de la letra, pero alertaría con cualquier fluctuación. Si prefieres otro umbral, dime cuál y lo cambio.

No he hecho commit.
```


---

## Prompt 6

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Puedes cambiar el HALLAZGOS.md para que se ajuste  este enunciado (no lo rellenes):
  Parte C: las tres líneas
  En un HALLAZGOS.md en la raíz del repositorio:

  Cuántas trazas aparecieron y qué tramo se llevó el tiempo en la más lenta, con el número que apuntaste.

  Qué cambiaste para que llegaran. Si a la primera no llegó nada, qué era: casi siempre es una de las tres cosas que muerden, y decir cuál es el hallazgo. Si llegó a la primera, dilo también: es información.

  Cuánto presupuesto de error te salió, en peticiones, y si te parece mucho o poco para un mes de uso real de este proyecto.
```

**Qué salió:** Funcionó a la primera
```
He reescrito `HALLAZGOS.md` con el enunciado de la Parte C y lo he dejado sin rellenar. Sus tres puntos ahora son:

1. **Las trazas y el tramo lento:** cuántas trazas aparecieron y qué tramo se llevó el tiempo en la más lenta, con el número apuntado.
2. **Qué cambiaste para que llegaran:** si a la primera no llegó nada, qué era (una de las tres cosas que muerden). Si llegó a la primera, también se dice.
3. **El presupuesto de error:** cuántas peticiones salen y si te parece mucho o poco para un mes de uso real.

Se han ido los tres puntos del enunciado anterior (filas que cambian, lo que la batería no veía y tu duda). El fichero ya existía y lo sobrescribí entero, no solo los puntos.

No he hecho commit.
```



---

## Prompt 7

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Dale un vistazo a todos los cambios en la rama actual y prompts.md y Hallazgos.md y revísame si he hecho todo lo que se pedía en el readme.md como ejercicio. (Añade también este prompt y su salida a prompts.md después)
```

**Qué salió:** revisión del README contra la rama: el README es del ejercicio s13 (imagen y pipeline), distinto del que se ha hecho aquí (OpenTelemetry y SLO).

````
Resumen: lo que hay en la rama no cubre lo que pide el README.md, porque son dos ejercicios distintos. El README es el de la sesión 13 (imagen de la API y pipeline); en `slo-mtg` se ha hecho observabilidad (OpenTelemetry, Grafana, SLO).

**Partes A y B del README (imagen y pipeline)**
- Existen en el repositorio, pero de commits anteriores, no de esta rama: `backend/Dockerfile` (dos etapas, `node:24-alpine`, `USER node`, `EXPOSE 3333`, `CMD ["node", "bin/server.js"]`), `backend/.dockerignore`, los atajos `image`, `image-run`, `image-stop` y `ci-lint` del Makefile, y `.github/workflows/ci.yml` con los cinco trabajos y las acciones fijadas a SHA.
- No he ejecutado `make image`, `make ci-lint` ni el arranque sin variables, así que no confirmo que cumplan todos los puntos (tamaño, ningún `.env` dentro, silencio con código 0).
- `.railway/` existe, aunque el README dice que no se escriba en el ejercicio.

**Parte C (`HALLAZGOS.md`)**
- No coincide con el README. El README pide: (1) cuánto pesa la imagen y qué tuvo que declarar el Dockerfile; (2) la lista literal de variables que reclama el contenedor, cuántas son y cuáles son secreto o configuración; (3) qué NO comprueba el pipeline.
- El fichero actual tiene el enunciado de OpenTelemetry (trazas, qué cambiaste, presupuesto de error). Está relleno y es coherente: 13 trazas, `POST /api/v1/auth/signup` 430 ms (351,71 ms fuera de SQL y 78,99 ms de consultas), variables de entorno y 200 peticiones malas.

**`prompts.md`**
- Los cinco bloques llevan modelo y herramienta.
- En el Prompt 1 la línea «Qué salió» conserva el texto de la plantilla («funcionó a la primera tuve que insistir / me inventó una ruta…») y en el Prompt 5 sigue «(opcional, una línea) …». Hay que sustituirlas por lo que pasó de verdad.
- Faltan prompts que lanzaste: el que pide los cuatro elementos del SLO (SLI con numerador y denominador, presupuesto, alerta única, búsqueda por parecido fuera) y los de git (login, ver configuración, «haz los dos commits»).

**Entrega**
- La rama se llama `slo-mtg`, no `pipeline-<iniciales>`.
- `HALLAZGOS.md` y `prompts.md` siguen sin commitear, y no hay push ni pull request.

Decisión tuya: si lo que se corrige es el README, faltan las tres líneas de la sesión 13; si el criterio es el enunciado de OpenTelemetry que me pasaste, el README no aplica y lo pendiente es limpiar `prompts.md` y entregar.
````

---

## Prompt 8

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Te paso el enunciado real (como bien dices el README es de un ejercicio anterior). Sólo comentame, no toques nada y añade el prompt en la lista:
---


📋 La tarea
Instrumenta el backend con el estándar abierto de observabilidad, mándalo a un destino que corre en tu propia máquina, comprueba que una petición tuya llega como traza, y escribe el objetivo de nivel de servicio de la API con su ventana y su presupuesto.

Es el mismo encargo que se resuelve en el directo, con la misma unidad de trabajo y los mismos insumos. Los prompts los escribes tú, y son la mitad de lo que se entrega.

La unidad de trabajo es una y está nombrada: el backend de FlowSync (backend/), instrumentado con el paquete oficial del framework, @adonisjs/otel, que se instala con node ace add @adonisjs/otel desde backend/ y no con npm install; exportando al destino local grafana/otel-lgtm, levantado como un servicio más de compose.yaml; y un objetivo de nivel de servicio (Service Level Objective, SLO) escrito en docs/slo/api.md para las rutas de /api/v1/tasks, con estos números y no otros:

el indicador (Service Level Indicator, SLI): la fracción de peticiones a esas rutas contestadas con un código menor de 500 y en menos de 500 milisegundos;

el objetivo: el 99% de esa fracción, sobre una ventana móvil de 28 días;

el presupuesto de error en peticiones, no solo en porcentaje, calculado para un volumen supuesto de 20.000 peticiones en la ventana.

No elijas otra ruta ni otro número. Lo que se compara en el directo es tu resultado con el de la clase, y para eso los insumos tienen que ser los mismos.

✋ Y el corte es fijo: el ejercicio termina con el objetivo escrito. No conectes el agente al destino, no escribas ningún subagente auditor y no toques la integración continua. Eso se ve resuelto en el directo, y lo que se compara allí es tu resultado con el de la clase.

🅰 Parte A: instrumenta, y comprueba que llega
Abre el agente en la raíz del proyecto.

Pídele que instrumente el backend con el paquete oficial y que añada a compose.yaml un servicio llamado observability con la imagen grafana/otel-lgtm, publicando el 3000 (la interfaz), el 4317 y el 4318 (la recepción). El nombre del servicio importa: docker compose up -d observability es lo que lo levanta solo a él, sin tocar las bases de datos.

Levanta el destino, arranca la aplicación con make start después de instrumentarla, y genera tráfico desde el navegador: regístrate, crea dos tareas, cámbiale el estado a una.

Abre http://localhost:3000 (usuario admin, contraseña admin), entra en Explore, elige Tempo y busca por service.name = flowsync-api. Apunta cuántas trazas aparecen y, de la más lenta, en qué tramo se fue el tiempo: en la petición o en una consulta a la base de datos.

Tres cosas que muerden, y conviene saberlas antes y no después:

La línea de importación va la primera. El instalador mete import '../otel.js' como primera línea de backend/bin/server.ts. Si el agente la mueve, o si algo se importa antes, la instrumentación no engancha, no hay error, y simplemente no llega nada.

Tres variables nuevas, en todos los sitios donde arranca la aplicación. El instalador añade APP_NAME, APP_VERSION y APP_ENV a la validación de entorno, así que tienen que existir en backend/.env, en backend/.env.example y en backend/.env.test, o la aplicación se cae al arrancar con un error de variable que falta. El nombre del servicio es APP_NAME=flowsync-api: es lo que después buscas en el destino.

El puerto. El destino se fija con OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318 en backend/.env. Es el puerto del protocolo por HTTP (la misma vía que usa un navegador): si lo apuntas al 4317, que es el de gRPC, no llega nada y tampoco hay error.

Tres restricciones, y ninguna es decorativa:

Lo instala el comando del framework, no npm install. Si el agente lo instala a mano, no genera los archivos ni registra nada, y lo que sale es una instrumentación a medias.

No toques el frontend. El ejercicio es del backend.

No arregles a mano lo que salga. Si la traza no llega, pídele al agente que averigüe por qué, con tus palabras. Eso es un prompt más para prompts.md, y suele ser el más útil de leer.

🅱 Parte B: el objetivo, escrito
Pídele al agente el objetivo de nivel de servicio en docs/slo/api.md, con los números de arriba. Cuatro cosas tienen que estar, y las cuatro se pueden comprobar leyendo el archivo:

el indicador escrito como fracción, con numerador y denominador, a partir de lo que la instrumentación ya guarda de cada petición: su ruta, su código de respuesta y su duración;

el objetivo con su ventana;

el presupuesto en peticiones, con el volumen supuesto escrito como supuesto que se sustituye por el real;

una única alerta, escrita como síntoma que nota quien usa el producto y no como causa interna: se avisa cuando el ritmo al que se gasta el presupuesto lo agotaría antes de cerrar la ventana.

Y una cosa que tiene que quedar fuera, dicha explícitamente: la búsqueda de tareas por parecido, que llama a un proveedor externo y merece un objetivo aparte con su propio presupuesto.

Parte C: las tres líneas
En un HALLAZGOS.md en la raíz del repositorio:

Cuántas trazas aparecieron y qué tramo se llevó el tiempo en la más lenta, con el número que apuntaste.

Qué cambiaste para que llegaran. Si a la primera no llegó nada, qué era: casi siempre es una de las tres cosas que muerden, y decir cuál es el hallazgo. Si llegó a la primera, dilo también: es información.

Cuánto presupuesto de error te salió, en peticiones, y si te parece mucho o poco para un mes de uso real de este proyecto.

El entregable no es tener la instrumentación perfecta: son las tres líneas. Una parte A a medias con las tres líneas escritas vale más que lo contrario, porque lo que importa es dónde te chocaste.

Cómo saber que la has hecho bien
Viste trazas de verdad en el destino, buscando por el nombre del servicio, y tienes apuntado cuántas. Si no viste ninguna, la primera línea dice eso y qué probaste: también es entrega.

La línea de importación sigue siendo la primera del fichero de arranque del servidor. Si el agente la movió, no hay error y tampoco hay trazas.

Las tres variables nuevas están en los tres ficheros de entorno. Si falta en el de pruebas, la suite se cae al arrancar y no vas a entender por qué.

El objetivo tiene sus cuatro piezas escritas, y el presupuesto está en peticiones, no solo en porcentaje.

Dice explícitamente qué queda fuera. Un objetivo que no declara su frontera acaba cubriendo cosas que no puede sostener.

El frontend está sin tocar. Míralo con git diff --stat.
```

**Qué salió:** revisión contra el enunciado real; no se tocó ningún fichero salvo añadir este prompt.

````
Con el enunciado real, la rama cumple casi todo. Lo que queda son detalles de `prompts.md` y de la segunda línea de `HALLAZGOS.md`. No he tocado nada salvo añadir este prompt a la lista.

**Cumplido**
- Paquete oficial `@adonisjs/otel` instalado: están `otel.ts`, `config/otel.ts`, el proveedor en `adonisrc.ts` y el middleware en `kernel.ts`, que son los archivos que genera `node ace add`.
- `import '../otel.js'` sigue siendo la primera línea de `backend/bin/server.ts`.
- `APP_NAME=flowsync-api`, `APP_VERSION` y `APP_ENV` están en `.env`, `.env.example` y `.env.test`.
- `OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318` está en `.env` (y también lo añadí a `.env.example`).
- El servicio `observability` está en `compose.yaml` con `grafana/otel-lgtm` y los puertos 3000, 4317 y 4318. Comprobé que llegan trazas de `flowsync-api` a Tempo.
- `docs/slo/api.md` tiene las cuatro piezas:
  - SLI como fracción con numerador y denominador sobre ruta, código y duración.
  - 99 % sobre 28 días móviles.
  - 200 peticiones de presupuesto con los 20.000 marcados como supuesto.
  - Una alerta única por ritmo de consumo.
  - La búsqueda por parecido queda fuera de forma explícita.
- No se tocaron el frontend ni la integración continua, y no hay subagente auditor.

**Por pulir**
- **`HALLAZGOS.md`, línea 2:** dice que no habías cambiado las variables de entorno. Lo concreto fue esto:
  - La importación estaba bien.
  - `APP_NAME` valía `adonisjs_app` en lugar de `flowsync-api`.
  - Faltaba `OTEL_EXPORTER_OTLP_ENDPOINT`.
  - `.env.test` no tenía las tres variables.
  Nombrar cuáles de las tres cosas que muerden fueron (variables y puerto, y no la importación) es justo el hallazgo que pide el enunciado.
- **`prompts.md`, Prompts 1 y 5:** «Qué salió» conserva el texto de la plantilla («funcionó a la primera tuve que insistir…» y «(opcional, una línea)…»).
- **`prompts.md`, prompts que faltan:**
  - El del SLO con los cuatro elementos (SLI con numerador y denominador, presupuesto, alerta única y búsqueda por parecido fuera).
  - Los de git (login, ver la configuración, «haz los dos commits»).
  - Los `/commit`, si quieres que consten.
- **Pendiente de commit:** `HALLAZGOS.md` y `prompts.md`.
- **Sin comprobar:** no he verificado que ejecutaras `make start` ni generaras el tráfico desde el navegador. Las 13 trazas de `HALLAZGOS.md` salen de ti, no de mis peticiones de prueba.
- **Alerta:** el umbral de 6× durante 6 horas lo elegí yo. El enunciado solo fija el criterio («agotaría el presupuesto antes de cerrar la ventana»), así que es una decisión que puedes querer comentar en el directo.
````

---

## Prompt 9

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
He corregido Hallazgos y prompts. Mete el prompt del SLO en la posición correcta y vuelves a revisarlo. Añade este prompt tambien.
```

**Qué salió:** inserté el prompt del SLO como Prompt 5 (renumeré los siguientes) y repetí la revisión.

````
He metido el prompt del SLO como **Prompt 5**, justo después del que lo creó (Prompt 4) y antes del de `HALLAZGOS.md`. Los que seguían pasan a ser 6, 7 y 8, y este es el 9. El orden queda: instrumentación (1 a 3), SLO (4 y 5), hallazgos (6), revisiones (7 y 8).

Revisión tras tus correcciones: queda poco, y nada bloquea la entrega.

**Resuelto**
- Prompt 1 («funcionó a la primera») y Prompt 5, ahora 6, ya no conservan el texto de la plantilla.
- Todos los bloques llevan modelo y herramienta.
- `HALLAZGOS.md` sigue con las tres líneas rellenas, y la línea 2 ya recoge las variables y el puerto.

**Por pulir (opcional)**
- **`HALLAZGOS.md`, línea 2:** sigue siendo vaga («algunas de las tres variables en algunos de los archivos»). Lo concreto es que `.env.test` no tenía ninguna de las tres, `APP_NAME` valía `adonisjs_app` y faltaba `OTEL_EXPORTER_OTLP_ENDPOINT`. Con eso se ve cuáles de las tres cosas que muerden fueron (variables y puerto) y cuál no (la importación, que estaba bien).
- **`prompts.md`, Prompt 2:** «Ya había instalado manualmente el otel por lo que esto no lo hará» se lee como si el prompt no hubiera hecho nada, pero sí montó el servicio `observability`. Quizá convenga decir que lo que ya estaba hecho era la instalación del paquete.
- **`prompts.md`, Prompt 6:** «Qué salió:» está vacío, con la salida debajo.
- **`prompts.md`, Prompts 7 y 8:** sus salidas mencionan «Prompts 1 y 5» con la numeración antigua. Es texto registrado tal cual y lo he dejado así.
- **Prompts de git:** siguen sin estar (login, ver la configuración, «haz los dos commits») ni los `/commit`. El enunciado pide los prompts que lanzaste, pero son de proceso y no de la tarea, así que puedes dejarlos fuera.

**Pendiente**
- `HALLAZGOS.md` y `prompts.md` siguen sin commitear.
- Solo he tocado `prompts.md`.
````
