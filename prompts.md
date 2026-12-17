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

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
Mira backend/bin/server.ts treinta segundos antes de empezar: es el archivo cuya primera línea va a cambiar, y conviene saber cómo estaba.
```

**Qué salió:** leído el archivo completo (46 líneas). La primera línea es el inicio de un comentario de bloque `/*` (cabecera "HTTP server entrypoint"); después vienen `await import('reflect-metadata')`, el `Ignitor` de AdonisJS con su importer, el hook `booting` que carga `#start/env` y el manejo de SIGTERM/SIGINT. No se modificó nada.

## Prompt 2

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
Instrumenta el backend de flowsync (backend/) con el paquete oficial del framework (@adonisjs/otel). Instalalo con 'node ace add @adonisjs/otel' desde backend/ y no con 'npm install'. Añade al compose.yaml un servicio llamado 'observability' con la imagen grafana/otel-lgtm, publicando el 3000 (la interfaz), el 4317 y el 4318 (la recepción). 'docker compose up -d observability' debe levantar el servicio de instrumentacion sin tocar las bases de datos. No toques el frontend todo el ejercicio es sobre backend. Alugnos tips adicionales: 1) La línea de importación va la primera. El instalador mete import '../otel.js' como primera línea de backend/bin/server.ts. Si el agente la mueve, o si algo se importa antes, la instrumentación no engancha, no hay error, y simplemente no llega nada.

2) Tres variables nuevas, en todos los sitios donde arranca la aplicación. El instalador añade APP_NAME, APP_VERSION y APP_ENV a la validación de entorno, así que tienen que existir en backend/.env, en backend/.env.example y en backend/.env.test, o la aplicación se cae al arrancar con un error de variable que falta. El nombre del servicio es APP_NAME=flowsync-api: es lo que después buscas en el destino.

4) El puerto. El destino se fija con OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318 en backend/.env. Es el puerto del protocolo por HTTP (la misma vía que usa un navegador): si lo apuntas al 4317, que es el de gRPC, no llega nada y tampoco hay error.
```

**Qué salió:** no se hizo ningún cambio. La primera llamada para leer el estado del repo (ramas, `compose.yaml`, `backend/.env*`, `start/env.ts`, `adonisrc.ts`) fue denegada por el clasificador del modo automático, y el usuario interrumpió la llamada. Al repetir el pedido, la misma lectura volvió a denegarse, así que no se ha instalado `@adonisjs/otel`, ni se ha tocado `server.ts`, `compose.yaml` ni los `.env`.

## Prompt 3

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
tell me the commands to run and I will do it
```

**Qué salió:** di la secuencia de comandos (rama `feat/otel-observabilidad`, `node ace add @adonisjs/otel`, comprobaciones y bloques de `.env` y `compose.yaml`). No los ejecuté yo.

## Prompt 4

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
instalada integracion oficial y la linea de server.ts sigue estando ahi.
```

**Qué salió:** confirmada la línea `import '../otel.js'` en la primera línea de `server.ts`. El instalador ya había añadido `APP_NAME`, `APP_VERSION` y `APP_ENV` a `start/env.ts` y `.env.example`. Corregí `APP_NAME` en `.env.example` (`flowsync-api`), añadí las tres variables a `.env.test` (con `APP_ENV=development`, porque el enum no admite `test`) y el servicio `observability` a `compose.yaml`. No leí ni toqué `backend/.env`: falta que añadas `OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318` y que `APP_NAME=flowsync-api` ahí.

## Prompt 5

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
En backend/.env, comprueba que están estas líneas:
APP_NAME=flowsync-api
OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318
   Si APP_NAME existe con otro valor (el instalador pudo dejar adonisjs_app), cámbialo.
```

**Qué salió:** en `backend/.env` `APP_NAME` estaba en `adonisjs_app` y `OTEL_EXPORTER_OTLP_ENDPOINT` no existía. Cambié `APP_NAME` a `flowsync-api` y añadí la línea del endpoint (`http://localhost:4318`). Comprobado solo con las líneas de nombre y endpoint, sin imprimir secretos.

## Prompt 6

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
docker compose up -d observability,
```

**Qué salió:** `no such service: observability,`. Era la coma final: el nombre del servicio llevaba una coma. Se volvió a lanzar sin ella.

## Prompt 7

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
docker compose up -d observability
```

**Qué salió:** descargada la imagen `grafana/otel-lgtm` y arrancado el contenedor `flowsync-ai4devs-202609-seniors-1-observability-1`. No se tocó ninguna base de datos.

## Prompt 8

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
curl -s http://localhost:3333/api/v1/auth/login -o /dev/null -w "%{http_code}\n"
```

**Qué salió:** `404`. La ruta de login es solo POST (tabla de CLAUDE.md), así que un GET devuelve 404 aunque la API esté arriba. No indica un fallo de la instrumentación.

## Prompt 9

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
curl -s -X POST http://localhost:3333/api/v1/auth/login \
  -H 'Content-Type: application/json' -d '{}' \
  -o /dev/null -w "%{http_code}\n"
```

**Qué salió:** `422`, como se esperaba: la API procesa el POST y rechaza el cuerpo vacío por validación.

## Prompt 10

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
Puedes comprobar todo esto (import primero, tres variables en .env, .env.example y .env.test, puerto 4318 en .env)?
```

**Qué salió:** la configuración está bien: `import '../otel.js'` es la primera sentencia de `server.ts`; `APP_NAME`, `APP_VERSION` y `APP_ENV` están en los tres archivos y en `start/env.ts`; y `OTEL_EXPORTER_OTLP_ENDPOINT` apunta a 4318 en `.env`. Pero Tempo no tiene ninguna traza, ni filtrando por `flowsync-api` ni sin filtro, y el contenedor no muestra actividad OTLP. El puerto 3333 lo sirve un proceso arrancado a las 00:50 (hijo de un `ace serve` de la semana pasada, PID 2694480), y hay otro `npm run dev` lanzado a las 00:56 que no tiene el puerto. No he parado ningún proceso: no son míos.

## Prompt 11

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
Para todos los npm run dev que tengas abiertos (Ctrl+C en cada terminal). Si alguno no se puede parar así, es el PID 2694480 y su hijo.
```

**Qué salió:** los procesos 2694480, 543183, 560912 y 560913 no salieron con SIGTERM, pero sí con SIGINT (el equivalente a Ctrl+C). El puerto 3333 quedó libre. No he arrancado el servidor de nuevo.

## Prompt 12

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
[Image #4] la salida de npm run dev. Sigue sin salir flowsync-api en graphana
```

**Qué salió:** el servidor arranca en `localhost:3333` con el nombre `flowsync-api` en el log, y el receptor OTLP HTTP en 4318 responde. Al repetir la petición de login, Tempo ya tiene una traza con `rootServiceName=flowsync-api` y `POST /api/v1/auth/login`. Las comprobaciones anteriores fueron con un servidor distinto (el de las 00:50), así que se resolvió al quedar solo el arranque nuevo.

## Prompt 13

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
[Image #5] [Image #6] Lo más lento ha sido signup y login. Tambien la primer carga de tasks
```

**Qué salió:** la captura confirma lo que dices, con matices. Signup tarda 47 ms y el primer login 40 ms (01:02:34). Los logins siguientes tardan 4–5 ms, así que el primer login es un arranque en frío. La primera carga de `GET /api/v1/tasks` (01:07:15) tarda 32 ms y el resto, entre 4 y 16 ms. Son duraciones de la traza completa (span raíz); el desglose por span no se ha mirado.

## Prompt 14

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
Hame una propuesta en HALLAZGOS.md para estos putnos "

Cuántas trazas aparecieron y qué tramo se llevó el tiempo en la más lenta, con el número que apuntaste.

Qué cambiaste para que llegaran. Si a la primera no llegó nada, qué era: casi siempre es una de las tres cosas que muerden, y decir cuál es el hallazgo. Si llegó a la primera, dilo también: es información.

Cuánto presupuesto de error te salió, en peticiones, y si te parece mucho o poco para un mes de uso real de este proyecto.
```

**Qué salió:** escritas las tres líneas en `HALLAZGOS.md`. Hay 24 trazas en 24 h, no la más lenta que dijiste: es `GET /api/v1/account/profile` (51,8 ms), con unos 40 ms sin span propio. El fallo a la primera fue un proceso viejo que tenía el puerto 3333, no ninguna de las tres trampas. El presupuesto es 200 fallos (1 % de 20.000). La rama actual es `slo-raul-martin`, la que pide el README; no he cambiado de rama.

## Prompt 15

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
Crea un objetivo de nivel de servicio (Service Level Objective, SLO) escrito en docs/slo/api.md para las rutas de /api/v1/tasks, con estos números y no otros:

- el indicador (Service Level Indicator, SLI): la fracción de peticiones a esas rutas contestadas con un código menor de 500 y en menos de 500 milisegundos;
- el objetivo: el 99% de esa fracción, sobre una ventana móvil de 28 días;
- el presupuesto de error en peticiones, no solo en porcentaje, calculado para un volumen supuesto de 20.000 peticiones en la ventana. Deber comprobar 4 cosas en el archivo: 1) el indicador escrito como fracción, con numerador y denominador, a partir de lo que la instrumentación ya guarda de cada petición: su ruta, su código de respuesta y su duración;
2) el objetivo con su ventana;
3) el presupuesto en peticiones, con el volumen supuesto escrito como supuesto que se sustituye por el real;
4) una única alerta, escrita como síntoma que nota quien usa el producto y no como causa interna: se avisa cuando el ritmo al que se gasta el presupuesto lo agotaría antes de cerrar la ventana. Deja fuera explícitamente la búsqueda de tareas por parecido, que llama a un proveedor externo
```

**Qué salió:** creado `docs/slo/api.md` con el SLI como fracción (numerador y denominador, con `http.route`, `http.response.status_code` y la duración del span de servidor, atributos que comprobé en una traza real), el objetivo del 99 % con ventana móvil de 28 días, el presupuesto de 200 peticiones sobre 20.000 marcadas como supuesto, una alerta de ritmo de consumo mayor que 1, y las rutas fuera del objetivo. Dato a tener en cuenta: la búsqueda por parecido con proveedor externo no existe en el código; el análisis de amenazas la marca como fuera de alcance. La dejo fuera por escrito, como pediste, pero lo indico en el documento.

## Prompt 16

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
Propon la linea 3 de hallazgos de nuvo
```

**Qué salió:** propuesta nueva de la línea 3 de `HALLAZGOS.md` (presupuesto de error), sin escribirla en el archivo, a la espera de que el usuario la acepte.

## Prompt 17

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
Comprube estos puntos antes de entregar (trazas por nombre de servicio, import primero, tres variables en los tres ficheros, SLO con sus cuatro piezas y frontera explícita, frontend sin tocar con git diff --stat)
```

**Qué salió:** las comprobaciones pasan. Tempo tiene 24 trazas de `flowsync-api` en 24 h. `server.ts` empieza por `import '../otel.js'`. Las tres variables están en `.env`, `.env.example` y `.env.test`. `docs/slo/api.md` tiene el SLI, el objetivo, el presupuesto de 200 peticiones marcado como supuesto, la alerta y la frontera. No hay cambios en `frontend/`. No he ejecutado la suite de pruebas.

## Prompt 18

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
make test funciona y devuelve todo en verde
```

**Qué salió:** el usuario confirma que `make test` pasa en verde tras los cambios de instrumentación, así que las tres variables en `.env.test` son suficientes para arrancar la suite. Lo ha ejecutado él; no lo he repetido.

## Prompt 19

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
el cambio de kernel.ts puedes comprobar si lo hizo el instalador de otel?
```

**Qué salió:** sí, lo hizo el instalador. El `configure.js` de `@adonisjs/otel` registra el middleware con `registerMiddleware('router', ..., position: 'before')`, y el diff de `kernel.ts` es esa línea (`() => import('@adonisjs/otel/otel_middleware')`) al principio de `router.use`. Lo mismo ocurre con el resto de cambios de integración (otel.ts, config/otel.ts, el provider en adonisrc.ts y las variables de entorno). No lo he tocado a mano.

## Prompt 20

**Modelo:** Haiku 5.5
**Herramienta:** Claude Code

```
No incluyas backend/.env. Debes incluir HALLAZGOS.md, docs/slo/api.md y prompts.md
```

**Qué salió:** commit `d91036b` en `slo-raul-martin` con esos tres ficheros (306 inserciones, 8 borrados). `backend/.env` no está en el índice. Quedan sin commitear los cambios de instrumentación (`backend/`, `compose.yaml`, `backend/otel.ts`, `backend/config/otel.ts`).
