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
