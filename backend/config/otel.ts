import { defineConfig } from '@adonisjs/otel'
import env from '#start/env'

/**
 * Qué se instrumenta y cómo se identifica el servicio. El DESTINO de la
 * telemetría no se configura aquí: no hay `destinations` a propósito, así que
 * el SDK de OpenTelemetry lo toma de las variables estándar
 * (`OTEL_EXPORTER_OTLP_ENDPOINT`, `OTEL_EXPORTER_OTLP_PROTOCOL`...), que
 * AdonisJS ya ha volcado desde `.env` a `process.env` al cargar este archivo.
 * Cambiar de backend de observabilidad es cambiar esas variables, no el código.
 */
export default defineConfig({
  serviceName: env.get('APP_NAME', 'flowsync-api'),
  serviceVersion: env.get('APP_VERSION', '0.0.1'),
  environment: env.get('APP_ENV', 'development'),

  // Sin datos del usuario en los spans. Por defecto el middleware de
  // @adonisjs/otel añadiría `user.id`, `user.email` y `user.roles` de
  // `ctx.auth.user`. Hoy no llega a hacerlo porque corre antes que el de auth,
  // pero eso depende del orden de `start/kernel.ts`; esto lo apaga de forma
  // explícita. Si algún día hace falta correlacionar por usuario, mejor un
  // `resolver` que devuelva solo el `id`.
  userContext: false,

  instrumentations: {
    // @adonisjs/otel 2.x la trae desactivada por defecto; sin ella las
    // consultas a PostgreSQL no generan spans propios (con el SQL).
    '@opentelemetry/instrumentation-pg': { enabled: true },
  },
})
