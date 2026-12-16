/**
 * Arranque de OpenTelemetry (@adonisjs/otel).
 *
 * IMPORTANTE: tiene que ser el PRIMER import de `bin/server.ts`. Registra el
 * hook de carga de ESM que instrumenta `http`, `pg`, etc., y eso solo funciona
 * si ocurre antes de que nadie importe esos módulos.
 *
 * La configuración está en `config/otel.ts`. Con `OTEL_SDK_DISABLED=true` en el
 * entorno del proceso no se registra nada.
 */
import { init } from '@adonisjs/otel/init'

await init(import.meta.dirname)
