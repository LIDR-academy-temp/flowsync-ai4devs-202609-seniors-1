import { defineConfig, destinations } from '@adonisjs/otel'
import env from '#start/env'

/**
 * Trazas de cada petición con OpenTelemetry (@adonisjs/otel).
 *
 * Este fichero lo carga `otel.ts` (la raíz del backend) antes de que arranque la
 * aplicación, así que solo puede depender de `#start/env`, que se basta solo.
 *
 * En `NODE_ENV=test` el paquete no arranca el SDK aunque esto esté aquí: la
 * suite no exporta nada. Para apagarlo en desarrollo sin tocar este fichero,
 * `OTEL_SDK_DISABLED=true` en el entorno del proceso.
 */
export default defineConfig({
  // Los tres son opcionales en `start/env.ts` para no romper los workflows de CI
  // ni `.env.test`, que no los declaran. Sin ellos, valen lo de aquí.
  serviceName: env.get('APP_NAME', 'flowsync-api'),
  serviceVersion: env.get('APP_VERSION', '0.0.0'),
  environment: env.get('APP_ENV', env.get('NODE_ENV')),

  /**
   * Un único destino: el servicio `observability` de `compose.yaml`
   * (grafana/otel-lgtm), que recibe OTLP por HTTP en el 4318. El paquete añade
   * `/v1/traces` al endpoint. Si el contenedor no está levantado, las trazas se
   * pierden y la API sigue funcionando igual.
   *
   * Solo trazas. Para mandar también métricas y logs, `signals: 'all'`.
   */
  destinations: {
    local: destinations.otlp({
      endpoint: env.get('OTEL_EXPORTER_OTLP_ENDPOINT', 'http://localhost:4318'),
      signals: ['traces'],
    }),
  },

  instrumentations: {
    /**
     * El paquete trae apagada la de `pg`; se enciende para que cada consulta de
     * Lucid salga como span dentro de su petición. El texto de la consulta viaja
     * con sus `$1, $2…`, no con los valores: no se activa
     * `enhancedDatabaseReporting`, que sí los mandaría.
     */
    '@opentelemetry/instrumentation-pg': { enabled: true },
  },

  /**
   * Por defecto el middleware pone en cada traza `id`, `email` y `role` de la
   * persona autenticada. El correo es un dato personal y no sale de la API (ver
   * INC-0412 y la regla de correos del hook `datos-que-no-salen.sh`): solo el id.
   */
  userContext: {
    resolver: (ctx) => {
      const user = ctx.auth?.user
      return user ? { id: user.id } : null
    },
  },
})
