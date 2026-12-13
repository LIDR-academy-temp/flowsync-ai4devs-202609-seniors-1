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

**Modelo:** Sonnet Medium
**Herramienta:** Claude Code

```
Instrumenta el backend de FlowSync (backend/) con el paquete oficial del framework, @adonisjs/otel, y manda las trazas a un destino que corra en mi máquina.

Qué quiero:
1. Instálalo con `node ace add @adonisjs/otel` desde backend/, no con npm install: si se instala a mano no genera los archivos ni registra nada y la instrumentación queda a medias.
2. La línea `import '../otel.js'` que mete el instalador tiene que ser la PRIMERA de backend/bin/server.ts. Si algo se importa antes, la instrumentación no engancha y no hay ningún error.
3. El instalador añade APP_NAME, APP_VERSION y APP_ENV a la validación de entorno. Tienen que existir en backend/.env, backend/.env.example y backend/.env.test, o la aplicación (y la suite de pruebas) se cae al arrancar. APP_NAME=flowsync-api. En backend/.env y en backend/.env.example pon también OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318 (el puerto del protocolo por HTTP; el 4317 es gRPC y no valdría).
4. En compose.yaml añade un servicio llamado `observability` con la imagen grafana/otel-lgtm, publicando el 3000 (la interfaz), el 4317 y el 4318 (la recepción), solo en 127.0.0.1 como hace la base de desarrollo. El nombre importa: `docker compose up -d observability` tiene que levantarlo solo a él, sin tocar las bases de datos.

Qué NO hacer:
- No toques el frontend, ni .github/, ni el CI.
- No commitees backend/.env: está ignorado y así debe seguir.
- No levantes el destino ni arranques la aplicación: lo hago yo.
- Al terminar, ejecuta `make test` y dime cuántos tests dan, para comprobar que las variables nuevas no rompen la suite.

Dime qué archivos ha tocado el instalador y qué has añadido tú que yo no te haya pedido.

No hagas push ni abras PR. Cierra con commit como manda el proyecto.
```

**Qué salió:**
Funcionó a la primera en la forma (commit `5267e41`): `node ace add @adonisjs/otel` generó `otel.ts` y `config/otel.ts`, con `import '../otel.js'` como primera línea de `bin/server.ts`; las tres variables están en los tres ficheros de entorno y el servicio `observability` en `compose.yaml`. `make test` dio 70 en verde. Extras que listó el agente: `APP_ENV=development` en `.env.test`, un texto `deprecated` de `package-lock.json` editado a mano tras dos bloqueos del hook de datos y el `manifest.d.ts` regenerado. Luego levanté `observability`, arranqué la aplicación y generé tráfico: las trazas llegaron a la primera, sin cambiar nada (10 en Tempo).

---

## Prompt 2

**Modelo:** Sonnet Medium
**Herramienta:** Claude Code

```
Escribe el objetivo de nivel de servicio (SLO) de la API de FlowSync en docs/slo/api.md, en castellano, para las rutas de /api/v1/tasks (lee backend/start/routes.ts para enumerarlas exactamente). Con estos números y no otros:

- Indicador (SLI): la fracción de peticiones a esas rutas contestadas con un código menor de 500 y en menos de 500 milisegundos.
- Objetivo: el 99 % de esa fracción, sobre una ventana móvil de 28 días.
- Presupuesto de error en PETICIONES (no solo en porcentaje), calculado para un volumen supuesto de 20.000 peticiones en la ventana. Escribe la cuenta.

El documento tiene que tener estas cuatro cosas:
1. El indicador escrito como fracción, con numerador y denominador explícitos, a partir de lo que la instrumentación ya guarda de cada petición en el span de servidor de cada traza: http.route, http.response.status_code y la duración del span. Di qué cuenta en el denominador y qué cuenta en el numerador, y qué pasa con los 4xx.
2. El objetivo con su ventana.
3. El presupuesto en peticiones, con el volumen supuesto escrito como SUPUESTO que se sustituye por el real.
4. UNA única alerta, escrita como síntoma que nota quien usa el producto (no como causa interna como la CPU o la base de datos): se avisa cuando el ritmo al que se gasta el presupuesto lo agotaría antes de cerrar la ventana. Indica el ritmo de consumo y la ventana de observación que la disparan, y justifica con números que ese umbral tiene sentido con el presupuesto de arriba.

Y una frontera que tiene que quedar FUERA, dicha explícitamente: la búsqueda de tareas por parecido, que llama a un proveedor externo y merece un objetivo aparte con su propio presupuesto. Ten en cuenta que esa ruta todavía no existe en el backend: dilo así.

No escribas nada más que ese archivo: no toques el backend, el frontend, el compose ni el CI, y no configures ninguna alerta en ninguna herramienta. No inventes datos de tráfico real: todo lo que no esté medido va marcado como supuesto.

No hagas push ni abras PR. Cierra con commit como manda el proyecto.
```

**Qué salió:**
Funcionó a la primera: `docs/slo/api.md` (commit `ed9376e`, único archivo) con las diez rutas de `/api/v1/tasks`, el indicador como fracción con numerador y denominador, el 99 % en 28 días, el presupuesto en peticiones (20.000 × 0,01 = 200, con el volumen marcado como supuesto) y una única alerta por ritmo de consumo (6× o más en 6 horas), con las cuentas justificadas. Dejó fuera, y lo dice, la búsqueda por parecido, que aún no existe en el backend, y reconoció que un consumo entre 1× y 6× no avisa. Los nombres `http.route` y `http.response.status_code` se los di yo tras mirar las trazas reales; el agente no los había comprobado.
