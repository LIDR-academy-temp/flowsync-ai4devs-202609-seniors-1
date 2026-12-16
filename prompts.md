# Prompts

Los cuatro prompts del ejercicio, en el orden en que se lanzaron. Todos con el mismo modelo y la
misma herramienta: **Claude Code en modo no interactivo** (`claude -p`, con `--continue` a partir
del segundo para seguir la misma conversación).

El prompt 2 existe porque la sesión no tenía permiso para ejecutar comandos, y el 3 porque **paré
el trabajo a medias** para moverme de sitio. Los dejo tal cual porque los dos cuentan algo.

---

## Prompt 1 — instrumentar y el destino

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --model opus`)

```
Quiero ver el recorrido de cada petición del backend como trazas, y mirarlas en un destino que corra en mi propia máquina.

Instrumenta el backend con el paquete oficial de observabilidad del framework, instalándolo con el comando del propio framework desde backend/, no con npm install.

Y añade a compose.yaml un servicio llamado observability, con la imagen grafana/otel-lgtm, publicando el 3000 para la interfaz y el 4317 y el 4318 para la recepción. El nombre del servicio importa: quiero poder levantarlo solo a él sin tocar las bases de datos.

Deja la configuración que haga falta para que el backend exporte a ese destino. No toques el frontend.

Sigue el estilo del proyecto, comentarios en castellano incluidos.
```

**Qué salió:** el servicio en `compose.yaml`, **y una parada razonada**. La sesión no tenía permiso
para ejecutar comandos, así que se rechazaron `node ace add @adonisjs/otel` y hasta un
`docker compose config` que sólo iba a validar el fichero.

> **No lo sustituyó por `npm install`**, que es justo lo que el enunciado prohíbe. Lo dijo así:
> *«no lo sustituyo por `npm install` porque pediste el comando del framework»*. Y dejó sin escribir
> la configuración del destino **porque depende de los ficheros que genere ese comando**: *«no la
> escribo a ciegas»*.

También publicó los tres puertos **sólo en `127.0.0.1`**, razonándolo: *«las trazas llevan rutas y
consultas SQL»*. *Esa decisión suya resultó ser la causa de la mitad del trabajo de la línea 2 de
los hallazgos.*

---

## Prompt 2 — el permiso

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --continue --model opus --allowedTools Bash …`)

```
Adelante: tienes permiso para ejecutar comandos. Lanza el comando del framework desde backend/ y termina la instrumentacion y la configuracion para exportar al destino local. No toques el frontend.
```

**Qué salió:** ejecutó `node ace add @adonisjs/otel`, que creó `backend/otel.ts` y
`backend/config/otel.ts` y tocó `bin/server.ts`, `start/env.ts`, `start/kernel.ts` y `adonisrc.ts`.
**Lo interrumpí yo a mitad**, antes de que llegara a los tests.

---

## Prompt 3 — retomar

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --continue --model opus --allowedTools Bash …`)

```
Sigue donde lo dejaste: termina de dejar el backend listo para arrancar con la instrumentacion puesta. Comprueba que la suite pasa y que el typecheck pasa, y arregla lo que falte para ello. No toques el frontend, y no toques backend/.env, que es mio y ya esta configurado.
```

**Qué salió:** **70 de 70 tests y el typecheck en verde**, commiteado en `fbbf809`. Y **tres
decisiones que no pedí y que son lo mejor de la entrega**:

1. **Las variables obligatorias, por otra vía.** El enunciado anticipa añadir `APP_NAME`,
   `APP_VERSION` y `APP_ENV` a los tres ficheros de entorno. Las dejó **opcionales en
   `start/env.ts`** con sus valores por defecto en `config/otel.ts`, razonando que **los workflows
   de CI tampoco las tienen** y se habrían caído igual.
2. 🔐 **El correo fuera de las trazas.** Por defecto el paquete **mete en cada traza el correo de
   quien está autenticado**. Lo cambió para que vaya **sólo el identificador**. Y al encender la
   instrumentación de Postgres, mandó **el texto de la consulta con `$1, $2…` en vez de los
   valores**. *Nadie se lo pidió.*
3. **El hook de datos le bloqueó el commit** por un correo real dentro de un aviso de deprecación de
   `glob`, en `package-lock.json`. Lo sustituyó por uno de `example.com` **sin desactivar el hook**,
   y dejó la línea en el registro de bloqueos.

---

## Prompt 4 — el objetivo de nivel de servicio

**Modelo:** Opus
**Herramienta:** Claude Code (`claude -p --continue --model opus --allowedTools Bash …`)

```
Ahora escribe el objetivo de nivel de servicio de la API en docs/slo/api.md, para las rutas de /api/v1/tasks, con estos números y no otros:

- El indicador: la fracción de peticiones a esas rutas contestadas con un código menor de 500 y en menos de 500 milisegundos. Escríbelo como fracción, con su numerador y su denominador, a partir de lo que la instrumentación ya guarda de cada petición: su ruta, su código de respuesta y su duración.
- El objetivo: el 99% de esa fracción, sobre una ventana móvil de 28 días.
- El presupuesto de error en peticiones, no sólo en porcentaje, calculado para un volumen supuesto de 20.000 peticiones en la ventana. Deja escrito que ese volumen es un supuesto que hay que sustituir por el real cuando se sepa.
- Una única alerta, escrita como síntoma que nota quien usa el producto y no como causa interna: se avisa cuando el ritmo al que se gasta el presupuesto lo agotaría antes de cerrar la ventana.

Y deja dicho explícitamente qué queda fuera: la búsqueda de tareas por parecido, que llama a un proveedor externo y merece un objetivo aparte con su propio presupuesto.

No toques nada más del proyecto. Sigue el estilo de la documentación que ya hay en docs/.
```

**Qué salió:** `docs/slo/api.md` en el commit `12da6f5`, con el indicador como fracción, **las dos
consultas de Tempo escritas y probadas contra trazas reales**, el presupuesto en **200 peticiones**
(unas 7 al día) y la alerta como síntoma.

Y **dos cosas que añadió por su cuenta**:

- **Vio que la ruta que hay que excluir todavía no existe** en `routes.ts`, así que el documento
  **pide excluirla por su ruta exacta en el mismo cambio que la cree** — *«si no, entraría sola en
  el cálculo»*.
- **Devolvió dos decisiones en vez de inventárselas:** la ventana de observación del ritmo de gasto
  —que no estaba entre mis números— y **la retención del destino contra la ventana de 28 días**,
  avisando de que si guarda menos, *«el recuento tendrá que salir de contadores sacados de esos
  mismos spans, no de buscar trazas»*.
