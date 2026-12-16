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

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Instrumenta el backend de FlowSync (`backend/`) con OpenTelemetry usando el paquete oficial de AdonisJS, `@adonisjs/otel`, y envía las trazas a un recolector local.

Qué hay que hacer:

1. Instala el paquete desde `backend/` con `node ace add @adonisjs/otel`, no con `npm install`: la instalación manual no genera ni registra todos los componentes.

2. Añade a `compose.yaml` un servicio llamado `observability`:
   - imagen `otel/opentelemetry-collector-contrib:0.162.0`
   - publica los puertos 4317 y 4318
   - con un archivo de configuración que tenga un receptor `otlp` para ambos protocolos y un exportador `debug` con `verbosity: detailed` en la tubería de trazas.

3. Variables de entorno:
   - El instalador añade `APP_NAME`, `APP_VERSION` y `APP_ENV` a la validación. Deben estar en `backend/.env`, `backend/.env.example`, `backend/.env.test` y en el bloque `env:` de `.github/workflows/openapi.yml`, que arranca la aplicación en cada pull request. Si falta alguna, el arranque falla y la comprobación del PR sale en rojo. Usa `APP_NAME=flowsync-api`.
   - Configura `OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318` en `backend/.env`. El 4318 es OTLP sobre HTTP; el 4317 es gRPC.

Restricciones:

- La importación de OpenTelemetry debe ser lo primero que se carga. El instalador añade `import '../otel.js'` al principio de `backend/bin/server.ts`: no la muevas ni cargues otros módulos antes.
- No modifiques el frontend.
- No modifiques la integración continua más allá de las tres variables en `openapi.yml`.
- No uses `backend/Dockerfile`, `make image` ni `make image-run`.
```

**Qué salió:** funcionó a la primera: `node ace add` creó `otel.ts` y `config/otel.ts`, registró provider y middleware y dejó `import '../otel.js'` como primera línea de `bin/server.ts`; se añadió el servicio `observability` a `compose.yaml` con su configuración en `observability/otel-collector.yaml`, y las variables en los tres `.env` y en `openapi.yml`. El instalador puso `APP_NAME=adonisjs_app` y hubo que cambiarlo a `flowsync-api`; como su enum de `APP_ENV` no admite `test`, en `.env.test` y en CI se usó `development` (decisión del agente). Verificado de punta a punta: la traza `GET /api/v1/account/profile` llega al recolector con `service.name: flowsync-api`. Tests 70/70, `openapi:check` y typecheck en verde; el lint falla con 4 errores de Prettier en los ficheros que generó el instalador, que no se corrigieron. Sin commit.

## Prompt 2

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Escribe el objetivo de nivel de servicio (SLO) de la API de FlowSync en `docs/slo/api.md`, exclusivamente para las rutas de `/api/v1/tasks`. Usa estos valores sin cambiarlos:

- Indicador (SLI): fracción de peticiones a esas rutas que responden con un código inferior a 500 y tardan menos de 500 milisegundos.
- Objetivo: al menos el 99 % de esas peticiones cumplen el indicador durante una ventana móvil de 28 días.
- Presupuesto de error: cuántas peticiones pueden incumplir el objetivo, suponiendo 20.000 peticiones en la ventana.

El documento debe incluir:

1. El indicador como fracción, con numerador y denominador, usando la ruta, el código de respuesta y la duración de cada petición.
2. El objetivo del 99 % y su ventana móvil de 28 días.
3. El presupuesto de error en peticiones, calculado con el volumen supuesto de 20.000. Debe quedar claro que ese volumen se sustituirá por el real.
4. Una única alerta basada en un problema que percibe el usuario, no en una causa interna. Avisa cuando el ritmo de consumo del presupuesto indique que se agotará antes de terminar la ventana.

Indica también qué rutas quedan fuera del objetivo: todas las que no pertenezcan a `/api/v1/tasks`, como el registro y el inicio de sesión. Si hubiera que medirlas, necesitarían su propio objetivo y presupuesto.
```

**Qué salió:** funcionó a la primera: `docs/slo/api.md` con el alcance (las 10 rutas de `/api/v1/tasks` sacadas de `node ace list:routes`) y las rutas que quedan fuera, el SLI como fracción (numerador: ruta en `/api/v1/tasks`, código < 500 y duración < 500 ms del tramo `Kind: Server`; denominador: todas las peticiones a esas rutas), el objetivo del 99 % en ventana móvil de 28 días y un presupuesto de 200 peticiones (0,01 × 20.000), con la nota de que el volumen se sustituirá por el real. Una única alerta por ritmo de consumo > 1. Dos decisiones del agente que el enunciado no fijaba: medir el ritmo sobre las últimas 24 horas (≈ 7 peticiones malas al día) y aclarar que los 4xx rápidos cuentan como buenos. Sin commit.

## Prompt 3

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Encuentra el tramo que consumio mas tiempo en los logs de observabilidad `docker compose logs observability | grep "Trace ID" | sort -u | wc -l`  Para ello, utiliza el Start y End time de cada Span. Ejecuta el comando, lee el output y encuentra el tramo mas lento. No toques nada mas, solo lee y busca, luego dime que Span fue para que lo compruebe a mano.
```

**Qué salió:** el comando dado solo cuenta trazas (53 distintas), así que el agente leyó además los registros completos del recolector (291 tramos), restó `End time` − `Start time` en cada uno y los ordenó. El más lento: `POST /api/v1/auth/signup` (`Kind: Server`, código 200), ≈ 201,03 ms, Trace ID `3cc7f4689fe059d15fa1bff9aee684dd`, span `432aed904b946706`. Los siguientes: dos `GET /api/v1/account/profile` (188 y 125 ms) y `GET /api/v1/tasks` (105 ms, el más lento dentro del SLO). No tocó el repositorio; solo dejó una copia temporal de los registros en `/tmp/otel-logs.txt`.
