import { defineConfig, destinations } from '@adonisjs/otel'
import env from '#start/env'

/**
 * Destino de las trazas. Sin él no se instrumenta nada: es lo que pasa en
 * producción mientras no se le dé un valor, y evita que el SDK recurra a su
 * destino por defecto (localhost:4318), donde allí no escucha nadie.
 */
const endpoint = env.get('OTEL_EXPORTER_OTLP_ENDPOINT')

const otelConfig = defineConfig({
  enabled: !!endpoint && env.get('NODE_ENV') !== 'test',

  serviceName: env.get('APP_NAME', 'flowsync-api'),
  serviceVersion: env.get('APP_VERSION'),
  environment: env.get('APP_ENV'),

  /**
   * OTLP sobre HTTP (puerto 4318) y solo trazas: ni métricas ni logs.
   */
  destinations: {
    observability: destinations.otlp({ endpoint, signals: ['traces'] }),
  },
  metricReaders: [],
  logRecordProcessors: [],

  /**
   * Por defecto el middleware copia a la traza el identificador y el correo de
   * quien hace la petición. Las trazas no llevan datos personales.
   */
  userContext: false,
})

export default otelConfig
