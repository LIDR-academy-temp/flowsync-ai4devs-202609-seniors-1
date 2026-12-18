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

---

## Prompt 1

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
instrumenta el backend con el paquete oficial y añade un servicio `observability` basado en `grafana/otel-lgtm` a `compose.yml` publicando el 3000 para la interfaz y 4317 y 4318 para recibir eventos.
```

**Qué salió:** cargó la skill `backend-feature`, exploró el repo y presentó un plan por capas sin tocar nada. Declaró innecesarias todas las capas salvo dependencia, variables de entorno, servicio compose y documentación. Señaló que el fichero real es `compose.yaml` y propuso cinco decisiones: puertos solo en loopback, sin volumen, versión de imagen fijada, instrumentación apagada en tests y sin atajo de Makefile.

## Prompt 2

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Aprobado, adelante con tus recomendaciones. Dato importante: el import de otel.js debe ir en la primera linea del server.ts. Si no no funcionará y no habrá error.
```

**Qué salió:** instaló `@adonisjs/otel` 2.0.0 y lo configuró; `import '../otel.js'` quedó como primera sentencia de `bin/server.ts`. Añadió el servicio `observability` con `grafana/otel-lgtm:0.43.0`. Un primer reemplazo en `compose.yaml` cayó en el `volumes:` equivocado y lo rehízo. El puerto 3000 estaba ocupado por un proceso ajeno, así que verificó con un override temporal en el 3001. Las trazas llegaron a Tempo con `make test` en verde (70/70), y añadió una sección «Observabilidad» a `CLAUDE.md`.

## Prompt 3

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Comprueba otra vez el puerto y ajusta la configuración para que sea lo que se pidió. Otras cosas a tener en cuenta:
* El instalador añade APP_NAME, APP_VERSION y APP_ENV a la validación de entorno, así que tienen que existir en backend/.env, en backend/.env.example y en backend/.env.test, o la aplicación se cae al arrancar con un error de variable que falta. El nombre del servicio es APP_NAME=flowsync-api
* El destino se fija con OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318 en backend/.env. Es el puerto del protocolo por HTTP (la misma vía que usa un navegador): si lo apuntas al 4317, que es el de gRPC, no llega nada y tampoco hay error
```

**Qué salió:** el 3000 ya estaba libre y levantó el compose real con 3000, 4317 y 4318. Puso `APP_NAME=flowsync-api` en `.env` y `.env.example`, y añadió las tres variables que faltaban a `.env.test`. El endpoint ya apuntaba al 4318. Tempo devolvió `service.name=flowsync-api` y `make test` siguió en verde.

## Prompt 4

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
El hay que documentar el objetivo del nivel de servicio de las rutas de `api/v1/tasks` en `docs/slo/api.md` con estos números: 
* el indicador (Service Level Indicator, SLI): la fracción de peticiones a esas rutas contestadas con un código menor de 500 y en menos de 500 milisegundos
* el objetivo: el 99% de esa fracción, sobre una ventana móvil de 28 días
* el presupuesto de error en peticiones, no solo en porcentaje, calculado para un volumen supuesto de 20.000 peticiones en la ventana
```

**Qué salió:** creó `docs/slo/api.md` con las diez rutas de `/api/v1/tasks`, el SLI, el SLO y el presupuesto: 20.000 × 1 % = 200 peticiones malas, unas 7,1 al día. Dejó escrito que un 4xx rápido cuenta como bueno y que el volumen es una suposición. No inventó nombres de métricas.

## Prompt 5

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
haz peticiones al backend para ver datos en grafana. Dime también la URL donde puedo verlos
```

**Qué salió:** el 3333 estaba ocupado por un proceso ajeno, así que arrancó el backend en el 3334. Creó un usuario con correo `example.com` y lanzó unas 140 peticiones a `/api/v1/tasks` y sus subrutas. Llegaron 96 trazas y métricas por código de respuesta (53 × 200, 6 × 201, 35 × 422, 2 × 401). Dio la URL de Explore en `http://localhost:3000` y avisó de que `GET /api/v1/tasks/:id` respondía 422, algo que no investigó.

## Prompt 6

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Escribe todos los prompts así como sus resultados en `prompts.md`. Contiene instrucciones y algún ejemplo. Bórralos y escribe los prompts que hemos usado en esta sesión.
```

**Qué salió:** este fichero. Quitó el ejemplo y dejó la cabecera con las instrucciones. Copió los prompts literalmente, con sus faltas (por ejemplo, «El hay que documentar» en el Prompt 4), y añadió una línea de resultado a cada uno.
