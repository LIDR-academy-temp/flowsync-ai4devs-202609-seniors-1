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
Actúa como un DevOps experto. La tarea consiste en instrumentar el backend con el estándar abierto de observabilidad, mandarlo a un destino que corre en ésta máquina y comprobar que una petición llega como traza.

Para comenzar, vamos a instrumentar el backend de FlowSync (backend/) con el paquete oficial del framework, @adonisjs/otel, que se instala con "node ace add @adonisjs/otel" desde backend/ y no con "npm install".

Después, exporta al destino local grafana/otel-lgtm, y añade a compose.yaml un servicio llamado observability con la imagen grafana/otel-lgtm, publicando el 3000 (la interfaz), el 4317 y el 4318 (la recepción). El nombre del servicio importa: docker compose up -d observability es lo que lo levanta solo a él, sin tocar las bases de datos.

Restricciones:
- El nombre del servicio es APP_NAME=flowsync-api.
- No toques nada del frontend. El ejercicio es solo del backend.
- No abras PR.
```

**Qué salió:** instaló y comprobó todo de punta a punta, pero no añadió las variables a `backend/.env.test`.

## Prompt 2

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Las variables APP_NAME, APP_VERSION y APP_ENV; y el puerto de destino OTEL_EXPORTER_OTLP_ENDPOINT no se han añadido a backend/.env.test. Añade estas variables al archivo backend/.env.test para que quede igual que backend/.env.example. No cambies nada más ni hagas PR.
```

**Qué salió:** esta vez sí generó las variables en `backend/.env.test` y realizó el commit pertinente.

## Prompt 3

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Ahora que ya tenemos la instrumentación, escribe el objetivo de nivel de servicio (Service Level Objective, SLO) de la API en docs/slo/api.md para las rutas de /api/v1/tasks, con su ventana y su presupuesto.

Los números son estos números y no otros:
- El indicador (Service Level Indicator, SLI): la fracción de peticiones a esas rutas contestadas con un código menor de 500 y en menos de 500 milisegundos;
- El objetivo: el 99% de esa fracción, sobre una ventana móvil de 28 días;
- El presupuesto de error en peticiones, no solo en porcentaje, calculado para un volumen supuesto de 20.000 peticiones en la ventana.

El archivo debe contener:
- El indicador escrito como fracción, con numerador y denominador, a partir de lo que la instrumentación ya guarda de cada petición: su ruta, su código de respuesta y su duración;
- El objetivo con su ventana;
- El presupuesto en peticiones, con el volumen supuesto escrito como supuesto que se sustituye por el real;
- Una única alerta, escrita como síntoma que nota quien usa el producto y no como causa interna: se avisa cuando el ritmo al que se gasta el presupuesto lo agotaría antes de cerrar la ventana.

Restricciones:
- Una cosa que tiene que quedar fuera, dicha explícitamente: la búsqueda de tareas por parecido, que llama a un proveedor externo y merece un objetivo aparte con su propio presupuesto.
- No toques nada del frontend.
- No abras PR.
```

**Qué salió:** escribió el SLO en `docs/slo/api.md`. Probó que las consultas de Prometheus que trae funcionaban contra el Prometheus real del contenedor observability.
