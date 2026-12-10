
## Prompt 1

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Crea `backend/Dockerfile` en dos etapas y `backend/.dockerignore` en `backend/`, además de añadir los targets `image`, `image-run` y `image-stop` al `Makefile` de la raíz para empaquetar la API de FlowSync en Node 24.
Requisitos de la imagen:
- Etapa 1 (build): base Node 24, `npm ci` con todas las dependencias y `npm run build` (salida en `build/`).
- Etapa 2 (runtime): imagen base mínima de Node 24, copiar solo `build/` y ejecutar `npm ci --omit=dev` dentro de `build/`, sin código fuente de desarrollo, sin dependencias dev ni archivos `.env`, y sin valores de variables de entorno hardcodeados en el Dockerfile.
- Ejecutar como usuario sin privilegios, exponer el puerto `3333` y arrancar con `node bin/server.js`.
Requisitos de `backend/.dockerignore`:
- Excluir `node_modules`, `build`, `tmp` y cualquier `.env`.
Requisitos del `Makefile` raíz:
- `image`: construye `flowsync-api:local`.
- `image-run`: levanta en segundo plano el contenedor `flowsync-api-local` publicando `IMAGE_PORT` (por defecto `3334`) hacia `3333`, pasando `backend/.env` y sobrescribiendo `HOST=0.0.0.0`, `DB_HOST=host.docker.internal` y `APP_URL=http://localhost:<IMAGE_PORT>`, finalizando con `curl -s` contra el puerto publicado.
- `image-stop`: detiene y elimina `flowsync-api-local`.
No crees `.railway/` ni archivos de despliegue en plataforma.
```

**Qué salió:** (opcional, una línea) funcionó a la primera / tuve que insistir / me inventó una ruta que no existe.

## Prompt 2

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Crea `.github/workflows/ci.yml` y añade el target `ci-lint` al `Makefile` de la raíz siguiendo el estilo de `.github/workflows/`.
Requisitos de `ci-lint`:
- Valida todos los workflows en `.github/workflows/` usando Docker con la imagen oficial `rhysd/actionlint:1.7.12`, montando el repo y pasando `-color`, sin instalar `actionlint` en el host.
Requisitos de `.github/workflows/ci.yml`:
- Usa `concurrency` con `cancel-in-progress: true` por rama/ref.
- Declara permisos mínimos por job (nunca `write-all`).
- Fija toda acción de terceros a su SHA completo de commit, indicando la etiqueta de versión en un comentario al lado.
- Ejecuta en paralelo los jobs `test`, `image` y `lint-workflows`:
  1) `test`: servicio PostgreSQL con `pgvector/pgvector:pg17` en puerto `54411` (`POSTGRES_USER=flowsync`, `POSTGRES_PASSWORD=flowsync`, `POSTGRES_DB=flowsync_test`), healthcheck listo, variables requeridas por `backend/start/env.ts` ausentes en `.env.test` configuradas en el job, ejecuta `make test` y publica el resumen de tests en `$GITHUB_STEP_SUMMARY`.
  2) `image`: ejecuta `make image` sin arrancar contenedor, con un comentario explícito indicando que valida construcción de imagen y no arranque en runtime.
  3) `lint-workflows`: ejecuta `make ci-lint`.
- Añade `infra-plan` (solo en PRs que toquen `.railway/**` y NO vengan de un fork, usando `railwayapp/config` en `v1.2.0` fijada a SHA completo con `command: plan` y `RAILWAY_TOKEN` para comentar en el PR) y `infra-apply` (misma acción fijada a SHA con `command: apply` solo al fusionar el PR).
No pongas valores reales de secretos ni crees `.railway/`.
```

**Qué salió:** (opcional, una línea) funcionó a la primera / tuve que insistir / me inventó una ruta que no existe.