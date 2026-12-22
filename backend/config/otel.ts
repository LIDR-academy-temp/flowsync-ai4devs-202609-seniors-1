import { defineConfig } from '@adonisjs/otel'
import env from '#start/env'

export default defineConfig({
  serviceName: env.get('APP_NAME'),
  serviceVersion: env.get('APP_VERSION'),
  environment: env.get('APP_ENV'),
  // El paquete puede añadir a las trazas el id y el correo de quien ha iniciado
  // sesión. Hoy no lo hace porque su middleware corre antes que el de auth
  // (`start/kernel.ts`); así sigue sin hacerlo aunque cambie ese orden.
  userContext: false,
})
