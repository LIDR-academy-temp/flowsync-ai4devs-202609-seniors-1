import { defineConfig, destinations } from '@adonisjs/otel'
import env from '#start/env'

export default defineConfig({
  serviceName: env.get('APP_NAME'),
  serviceVersion: env.get('APP_VERSION'),
  environment: env.get('APP_ENV'),

  /**
   * Destino local: el contenedor grafana/otel-lgtm del servicio `observability`
   * de compose.yaml (`docker compose up -d observability`). Se exporta por
   * OTLP/HTTP al 4318; el paquete añade /v1/traces, /v1/metrics y /v1/logs.
   */
  destinations: {
    lgtm: destinations.otlp({
      endpoint: env.get('OTEL_EXPORTER_OTLP_ENDPOINT', 'http://localhost:4318'),
      signals: 'all',
    }),
  },

  /**
   * Por defecto el middleware copia `id`, `email` y `role` del usuario
   * autenticado en cada span. El correo es un dato personal y no debe salir
   * hacia el backend de observabilidad: solo viaja el id.
   */
  userContext: {
    resolver: (ctx) => {
      const user = ctx.auth?.user
      return user ? { id: user.id } : null
    },
  },
})
