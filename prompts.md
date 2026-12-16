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
Instrumenta el backend con OpenTelemetry, usando el paquete @adonisjs/otel (que se instala con node ace add @adonisjs/otel desde backend/)
No uses instalador con npm install.

Debe exportar las trazas al destino local grafana/otel-lgtm. El servicio de grafana se levantará como un servicio más de compose.yaml El servicio se llamará observability y publicará el puerto 3000 para la interfaz, y los puertos  4317 y el 4318 para la recepción de datos.

Solo aplica sobre el backend.
```

**Qué salió:**  Presenta plan. Advierte que faltan variables de railway.


## Prompt 2

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
No añadas las variables a railway. Tampoco modifiques los worklows de CI
```

**Qué salió:**  Dice que está funcoinando y todo verde.

## Prompt 3

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Verifica que la importación de otel.js sea la primera línea de backend/bin/server.ts
Que las tres variables APP_NAME, APP_VERSION y APP_ENV esten en todos los ficheros .env desde donde arranca la aplicación (backend/.env, en backend/.env.example y en backend/.env.test)
Que el nombre de servicio configurado es APP_NAME=flowsync-api
Que el puerto fijado es OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318 en backend/.env
```

**Qué salió:**  Confirma funcionamiento.

## Prompt 4

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```

Define un nivel de servicio objetivo (SLO) documentado en docs/slo/api.md para las rutas de /api/v1/tasks.

      - El indicador será la fracción de rutas que contestan con un código inferior a 500 en menos de 500milisegundos.
      - El objetivo es el 99% sobre una ventana móvil de los últimos 28 días.
      - el presupuesto de error en peticiones, no solo en porcentaje, calculado para un volumen supuesto de 20.000 peticiones en la ventana.

  La búsqueda de tareas por parecido (que llama a un proveedor externo) queda fuera del objetivo.

```

**Qué salió:**  Docuementó SLO, consulta y justificación.


## Prompt 5

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Crea una alerta del SLO basada en lo que percibe el usuario (peticiones erróneas o lentas).
Avisa cuando el ritmo de consumo del presupuesto indique que se agotará antes de terminar la ventana.
```

**Qué salió:**  Documenta en docs/slo/api.md

## Prompt 6

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Puedes darme indicaciones de como configurar la alerta en grafana?
```

