# Prompts

## Prompt 1

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Trabaja únicamente en el backend (backend/) y en compose.yaml; no toques frontend/.
Instala @adonisjs/otel usando el comando oficial del framework desde backend/ (`node ace add @adonisjs/otel`), no con `npm install`.
Asegúrate de que `import '../otel.js'` quede como primera línea de `backend/bin/server.ts`, de que `APP_NAME=flowsync-api`, `APP_VERSION` y `APP_ENV` existan en `backend/.env`, `backend/.env.example` y `backend/.env.test`, y de configurar `OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318` en `backend/.env`.
Añade a `compose.yaml` un servicio llamado `observability` con la imagen `grafana/otel-lgtm` exponiendo los puertos `3000`, `4317` y `4318`.
No conectes el agente al destino, no crees subagentes auditores ni modifiques CI/CD.
```

**Qué salió:** Salio a la primera. Pero las bases de datos no levantaron por el puerto restringido por Windows.


## Prompt 2

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```

Arranqué la aplicación con `make start` y generé tráfico en el frontend, pero en http://localhost:3000 (Explore -> Tempo) al buscar `service.name = flowsync-api` no aparecen trazas.
Investiga en el repositorio qué puede estar impidiendo que lleguen las trazas sin hacer cambios manuales por tu cuenta todavía: revisa el orden de importación en `backend/bin/server.ts`, las variables `APP_NAME`, `APP_VERSION` y `APP_ENV` en `.env`, `.env.example` y `.env.test`, `OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318`, y el servicio `observability` en `compose.yaml`. Dime qué falla y qué cambio concreto hace falta.

```

**Qué salió:** Salio a la primera. Pero las bases de datos no levantaron por el puerto restringido por Windows. Se reinicia servicio de WinNAT a mano para quelevanten las BD y se puedan realizar las pruebas.

## Prompt 3

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```

Crea `docs/slo/api.md` con el objetivo de nivel de servicio (SLO) para las rutas `/api/v1/tasks`, incluyendo estos elementos exactos:
1. El SLI como fracción (numerador y denominador) a partir de lo que ya registra cada petición: ruta `/api/v1/tasks`, código de respuesta menor a 500 y duración menor a 500 ms.
2. El objetivo del 99% sobre una ventana móvil de 28 días.
3. El presupuesto de error expresado en peticiones (200 peticiones sobre un volumen supuesto de 20.000 peticiones en la ventana), aclarando que es un volumen supuesto que debe sustituirse por el tráfico real.
4. Una única alerta redactada como síntoma que nota quien usa el producto (no como causa interna), cuando el ritmo de consumo del presupuesto lo agote antes de cerrar la ventana.
5. Exclusión explícita de la búsqueda de tareas por parecido, ya que llama a un proveedor externo y merece un objetivo aparte con su propio presupuesto.
No toques frontend/, no conectes el agente al destino ni modifiques CI/CD.

```

**Qué salió:** 

