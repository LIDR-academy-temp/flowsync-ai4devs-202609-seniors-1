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

**Modelo:** Fable 5.2 x Extra
**Herramienta:** Claude Code

```


Instrument the FlowSync backend (`backend/`) with the framework's official package, `@adonisjs/otel`. Install it with `node ace add @adonisjs/otel` run from `backend/`, not with `npm install`.

Export the telemetry to a local `grafana/otel-lgtm` destination. Add it to `compose.yaml` as a service named exactly `observability`, using the `grafana/otel-lgtm` image and publishing ports 3000 (the UI), 4317 and 4318 (the OTLP receivers). The service name matters: `docker compose up -d observability` must bring up only that service, without touching the databases.

Write a Service Level Objective (SLO) in `docs/slo/api.md` for the `/api/v1/tasks` routes, using exactly these numbers and no others:

- Service Level Indicator (SLI): the fraction of requests to those routes answered with a status code below 500 and in under 500 milliseconds.
- Objective: 99% of that fraction, over a rolling 28-day window.
- Error budget: expressed in requests, not only as a percentage, calculated for an assumed volume of 20,000 requests in the window.
```

**Qué salió:** Funcionó al primer intento: `node ace add` instaló y registró el paquete, el servicio `observability` arrancó solo y llegaron trazas, métricas y logs de `flowsync-api` a LGTM, con el SLO escrito (presupuesto de 200 peticiones); el agente no aplicó la skill `backend-feature` ni su parada de plan por no haber Requirement, publicó los puertos solo en loopback, no tocó `openapi.yml` (las `APP_*` van en `.env.test`) y dejó fuera la alerta del README porque el prompt no la pedía; el login de prueba con la cuenta demo falló, así que solo verificó con peticiones sin sesión.

## Prompt 2

**Modelo:** Fable 5.2 x Extra
**Herramienta:** Claude Code

```


Now that requests are instrumented, I want an SLO for the tasks API written down in `docs/slo/api.md`. It covers the `/api/v1/tasks` routes.

The definition is fixed, so don't adjust the numbers:
- A request is good when it returns a status below 500 and takes less than 500 ms.
- The target is 99% good requests over a rolling 28-day window.

What the document needs to contain:
- The SLI as a real ratio. Spell out what counts in the numerator and what counts in the denominator, using only what the instrumentation already records for each request: route, status code and duration.
- The target and its window, stated together.
- The error budget as a number of requests, not just a percentage. We have no real traffic figures yet, so work it out for 20,000 requests in the window and mark that figure clearly as an assumption to replace with the real volume.
- Exactly one alert, based on burn rate: it fires when the budget is being spent fast enough to run out before the window ends. Describe it as what a user of the product would notice, not as an internal cause.

One thing stays out, and the document has to say so explicitly: the similarity search for tasks. It calls an external provider, so it should get its own SLO with its own budget and must not count towards this SLI.
```

**Qué salió:** Funcionó: reescribió `docs/slo/api.md` con el SLI como razón (numerador y denominador por ruta, código y duración), objetivo y ventana juntos, presupuesto de 200 peticiones con las 20.000 marcadas como suposición, una única alerta de burn rate > 1 descrita desde el usuario y la exclusión explícita de la búsqueda por similitud; avisó de que esa búsqueda no existe hoy en el repo y de que añadió por su cuenta un número que el prompt no daba, las 24 horas sobre las que se mide el ritmo de consumo.