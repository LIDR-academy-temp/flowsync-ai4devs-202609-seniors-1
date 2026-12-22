# Prompts

Sigo el `README.md` de la rama `s14/start` (destino: el recolector `otel/opentelemetry-collector-contrib:0.162.0` con el exportador `debug`, y las tres variables también en `openapi.yml`), no la lección de la plataforma: las dos no coinciden en el destino de las trazas.

Los tres prompts van en una misma conversación con el agente: el 2 y el 3 la continúan (`--continue`).

---

## Prompt 1

**Modelo:** Opus 5.5 (esfuerzo por defecto)
**Herramienta:** Claude Code 2.1.337, en la raíz de `~/flowsync-m14`, modo no interactivo (`claude -p`) aceptando ediciones y con una lista cerrada de comandos permitidos

```
Vamos a instrumentar el backend de FlowSync con OpenTelemetry para ver como trazas las peticiones que haga desde el navegador. Estoy en la rama slo-jmm y sigo el README.md de s14/start.

Esto no es una funcionalidad nueva sino instalar y configurar un paquete: no sigas el flujo de la skill backend-feature (sin plan que aprobar, sin test-writer, sin implementer, sin adversarial-reviewer). No hagas commit ni abras ningún pull request: eso lo hago yo.

1. Desde backend/, instala el paquete oficial con `node ace add @adonisjs/otel` (no con npm install: el instalador tiene que generar y registrar sus archivos).
2. Añade a compose.yaml un servicio llamado exactamente `observability`, con la imagen otel/opentelemetry-collector-contrib:0.162.0, que publique el 4317 y el 4318 y use un archivo de configuración propio: receptor otlp con gRPC y HTTP, y exportador debug con verbosity: detailed en la tubería de trazas. No toques db ni db-test.
3. Las variables APP_NAME, APP_VERSION y APP_ENV que añade el instalador van en backend/.env, backend/.env.example, backend/.env.test y en el bloque env: de .github/workflows/openapi.yml (nada más del CI). APP_NAME=flowsync-api; APP_VERSION, la de backend/package.json; APP_ENV=development en .env y .env.example, y test en .env.test y en openapi.yml.
4. En backend/.env, OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318 (OTLP por HTTP; el 4317 es gRPC).

Criterios de éxito: la importación de OpenTelemetry es la primera línea de backend/bin/server.ts y no se carga nada antes; las tres variables están en los cuatro sitios; frontend/ sin cambios; make test sigue pasando (ahora son 70 tests).

No arranques la aplicación ni el recolector y no mires las trazas: eso lo hago yo. Al terminar, dime qué archivos has tocado y qué ha generado el instalador. Si el instalador pide algo distinto de esto, para y dímelo en vez de improvisar.
```

**Qué salió:** instaló `@adonisjs/otel` con `node ace add` (la importación quedó la primera de `server.ts`), añadió el servicio `observability` con su configuración en `observability/otel-collector.yaml` y las variables en `.env` y `.env.example`, y se paró a preguntar: el enum de `APP_ENV` que genera el instalador (`development`, `staging`, `production`) no admite el `test` que le pedí para `.env.test` y `openapi.yml`.

## Prompt 2

**Modelo:** Opus 5.5 (esfuerzo por defecto)
**Herramienta:** Claude Code 2.1.337, en la raíz de `~/flowsync-m14`, modo no interactivo (`claude -p`) aceptando ediciones y con una lista cerrada de comandos permitidos

Respuesta a su pregunta: de las dos opciones que propuso, la A.

```
A. Añade 'test' al enum de APP_ENV en backend/start/env.ts y pon las tres variables en backend/.env.test y en el bloque env: de .github/workflows/openapi.yml, con APP_ENV=test en los dos. Vuelve a pasar make test y dime el recuento. Sigue sin commit y sin pull request.
```

**Qué salió:** añadió `'test'` al enum de `start/env.ts` y las tres variables en `.env.test` y en el `env:` de `openapi.yml`; `make test`, 70 de 70. Después, sin prompt: recolector, `make start`, registro, dos tareas y un cambio de estado; las trazas llegaron a la primera.

## Prompt 3

**Modelo:** Opus 5.5 (esfuerzo por defecto)
**Herramienta:** Claude Code 2.1.337, en la raíz de `~/flowsync-m14`, modo no interactivo (`claude -p`) aceptando ediciones y con una lista cerrada de comandos permitidos

```
Ahora escribe el objetivo de nivel de servicio de la API en docs/slo/api.md. Solo para las rutas de /api/v1/tasks y con estos números, que no puedes cambiar porque se comparan con los de clase:

- Indicador: la fracción de peticiones a esas rutas que responden con un código menor de 500 y en menos de 500 ms. Escríbelo como fracción, con numerador y denominador, usando lo que la instrumentación ya guarda de cada petición: la ruta, el código de respuesta y la duración (di qué atributo del tramo Server es cada uno).
- Objetivo: el 99 % sobre una ventana móvil de 28 días.
- Presupuesto de error en peticiones, no solo en porcentaje, para un volumen supuesto de 20.000 peticiones en la ventana. Deja escrito que es un supuesto y que se sustituirá por el volumen real.
- Una sola alerta, escrita como algo que nota quien usa FlowSync y no como una causa interna (nada de CPU o memoria): que avise cuando el ritmo al que se gasta el presupuesto lo agotaría antes de que termine la ventana.

Di explícitamente qué queda fuera: todas las rutas que no son /api/v1/tasks (registro, inicio de sesión, perfil, cierre de sesión, salud…), que necesitarían su propio objetivo y su propio presupuesto.

Solo ese archivo: no toques código, no escribas tests, no leas los registros del recolector, no hagas commit y no abras ningún pull request.
```

**Qué salió:** `docs/slo/api.md` con las cuatro piezas, el presupuesto en 200 peticiones y la frontera; el periodo de 24 horas para medir el ritmo de gasto de la alerta lo eligió el agente (no venía en el prompt) y lo dejó dicho.
