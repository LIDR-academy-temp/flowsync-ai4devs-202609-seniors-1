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

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Quiero añadir observabilidad al backend de FlowSync utilizando OpenTelemetry, de forma que pueda seguir el recorrido de las peticiones HTTP y las consultas a PostgreSQL sin depender de un proveedor específico.

Antes de modificar nada, revisa cómo arranca actualmente el backend, cómo valida sus variables de entorno y cómo están definidos los servicios de Docker Compose.

Necesito que realices lo siguiente:

**1. Instrumentación del backend**

Instala el paquete oficial `@adonisjs/otel` desde `backend/`, utilizando el comando `node ace add @adonisjs/otel`.

No lo instales manualmente con `npm install`. Revisa los cambios que introduce el instalador y comprueba que son compatibles con la configuración actual del proyecto.

**2. Inicialización de OpenTelemetry**

Comprueba que la instrumentación se inicializa antes que el resto de la aplicación.

La importación `import '../otel.js'` debe quedar como primera línea de `backend/bin/server.ts`, respetando el orden necesario para capturar automáticamente las peticiones HTTP y las operaciones de base de datos.

Revisa también el archivo de inicialización generado por el instalador y evita introducir una segunda configuración que duplique la instrumentación.

**3. Variables de entorno y configuración**

Revisa la configuración utilizando únicamente los archivos de ejemplo accesibles, como `backend/.env.example`, `backend/.env.test.example` u otros equivalentes que existan en el proyecto, junto con el esquema de validación de variables.

No intentes leer, modificar ni mostrar el contenido de archivos `.env` reales o protegidos. Respeta las restricciones de acceso existentes.

Comprueba que `APP_NAME`, `APP_VERSION` y `APP_ENV` están documentadas y que el servicio se identifica como `flowsync-api`.

Prepara la configuración necesaria para exportar trazas mediante OTLP HTTP hacia `http://localhost:4318`, utilizando variables de entorno y sin introducir secretos ni direcciones fijas en el código.

Si alguna variable debe añadirse manualmente a un archivo `.env` protegido, indícame únicamente su nombre y el valor de ejemplo que debo configurar yo, sin intentar acceder al archivo.

**4. Servicio de observabilidad en Docker Compose**

Añade a `compose.yaml` un servicio llamado `observability` utilizando la imagen `grafana/otel-lgtm`.

Publica los siguientes puertos:

- `3000`, para acceder a Grafana.
- `4317`, para OTLP gRPC.
- `4318`, para OTLP HTTP.

El servicio debe poder levantarse de manera independiente mediante `docker compose up -d observability`, sin alterar el comportamiento de las bases de datos existentes.

**5. Independencia del destino**

Mantén separadas la instrumentación y la configuración del destino de las trazas.

El endpoint del exportador debe poder cambiarse mediante variables de entorno, sin modificar el código de aplicación ni depender de una biblioteca específica de Grafana.

**Restricciones**

- No modifiques el frontend ni la lógica de negocio.
- No modifiques los tests existentes ni los workflows de CI/CD.
- No crees herramientas de auditoría ni configuraciones de seguridad adicionales.
- No accedas a archivos `.env` protegidos.
- No introduzcas credenciales ni secretos en el repositorio.
- No añadas instrumentación manual innecesaria si el paquete oficial ya cubre las operaciones.
- Mantén los cambios limitados a los archivos necesarios.

**Comprobaciones y resultado**

Cuando termines:

1. Indícame qué archivos has creado o modificado.
2. Explica cómo y en qué orden se inicializa OpenTelemetry.
3. Indica qué operaciones deberían generar trazas automáticamente.
4. Explica cómo se configura el destino OTLP.
5. Enumera las variables que debo configurar manualmente en los archivos protegidos, si es necesario.
6. Señala cualquier limitación o comprobación que no hayas podido completar.

No arranques todavía la aplicación ni el contenedor de observabilidad y no hagas commit.

Quiero revisar primero los cambios y después ejecutar las comprobaciones en mi máquina.
```

**Qué salió:** El agente revisó el instalador oficial de `@adonisjs/otel` y detectó que modifica automáticamente `backend/.env`, entrando en conflicto con las restricciones de acceso. No realizó cambios y decidí ejecutar el instalador manualmente para mantener las protecciones y continuar después con la configuración de OpenTelemetry.

---

## Prompt 2

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Prefiero mantener las restricciones de acceso a los archivos `.env` y utilizar el instalador oficial, sin replicar manualmente su configuración.

Voy a ejecutar yo mismo `node ace add @adonisjs/otel` desde mi terminal para que el instalador pueda realizar los cambios necesarios sin que tengas que acceder a los archivos protegidos.

De momento no ejecutes ningún comando ni modifiques archivos.

Cuando termine la instalación, te avisaré para que revises únicamente los archivos de código y configuración accesibles, respetando las restricciones existentes, y continúes con la instrumentación y el servicio de observabilidad.
```

**Qué salió:** El agente confirmó los archivos y configuraciones que añadirá el instalador oficial de OpenTelemetry y dejó definidos los pasos posteriores para configurar OTLP y Docker Compose. No realizó cambios y quedó a la espera de que ejecute manualmente la instalación, respetando las restricciones de acceso a los archivos `.env`.

---

## Prompt 3

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Ya he ejecutado manualmente `node ace add @adonisjs/otel` desde `backend/` y la instalación ha terminado. También he actualizado `APP_NAME=flowsync-api` en mi archivo `.env`.

Puedes continuar con la configuración de OpenTelemetry.

Primero revisa los cambios que ha introducido el instalador, sin acceder a archivos `.env` reales o protegidos.

Necesito que compruebes y completes lo siguiente:

1. Verifica que `import '../otel.js'` es la primera importación de `backend/bin/server.ts` y que la inicialización de OpenTelemetry ocurre antes de cargar el resto de la aplicación.

2. Revisa `backend/otel.ts`, `backend/config/otel.ts`, `backend/adonisrc.ts`, `backend/start/kernel.ts` y `backend/start/env.ts` para confirmar que la instrumentación está correctamente registrada. Evita duplicar configuraciones que ya haya generado el instalador oficial.

3. Actualiza únicamente los archivos de ejemplo accesibles para documentar `APP_NAME=flowsync-api`, `APP_VERSION`, `APP_ENV` y las variables necesarias para exportar trazas por OTLP HTTP hacia `http://localhost:4318`.

   Respeta las variables que utiliza realmente esta versión de `@adonisjs/otel`. No presupongas que utiliza un protocolo determinado sin revisar su configuración.

4. Añade a `compose.yaml` un servicio `observability` utilizando `grafana/otel-lgtm`, con los puertos 3000, 4317 y 4318 publicados, sin alterar los servicios PostgreSQL existentes.

5. Comprueba que el destino de las trazas se puede cambiar mediante variables de entorno sin modificar el código y que el servicio de observabilidad puede levantarse independientemente.

No modifiques el frontend, la lógica de negocio, los tests ni los workflows de CI/CD. No accedas a archivos `.env` protegidos y no introduzcas secretos en el repositorio.

Al terminar, indícame qué archivos has revisado o modificado, qué configuración debo añadir manualmente a mi `.env` y cómo puedo verificar que las trazas llegan correctamente a Grafana.

No arranques contenedores ni la aplicación y no hagas commit. Quiero comprobar el resultado en mi máquina antes de continuar.
```

**Qué salió:** El agente completó la configuración de OpenTelemetry, activó la instrumentación de PostgreSQL y añadió el servicio `observability` a Docker Compose. También ajustó las variables de configuración para mantener la compatibilidad con CI. El typecheck, el lint y la validación de Compose pasaron, pero quedó pendiente comprobar que las trazas llegan realmente a Grafana.

Levanté Grafana y OpenTelemetry Collector y comprobé en Tempo que `flowsync-api` exporta trazas correctamente: apareció una petición `GET /` con HTTP 200 y una duración de 21,93 ms. Quedó pendiente generar operaciones sobre tareas y verificar los spans de PostgreSQL.

---

## Prompt 4

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Ya he comprobado en Grafana Tempo que la instrumentación de OpenTelemetry funciona y que las peticiones a la API de tareas generan trazas HTTP con spans anidados de Knex y PostgreSQL.

Quiero definir ahora el SLO de la API de tareas de FlowSync en `docs/slo/api.md`.

Antes de escribirlo, revisa las rutas existentes de tareas y la configuración de observabilidad para que el documento refleje el comportamiento real del proyecto.

Necesito que el documento incluya:

1. Un SLI que mida el porcentaje de peticiones HTTP a `/api/v1/tasks` que cumplen simultáneamente estas condiciones:
   - Código de respuesta inferior a 500.
   - Duración inferior a 500 ms.

2. Un objetivo SLO del 99 % sobre una ventana móvil de 28 días.

3. El cálculo del presupuesto de error suponiendo 20.000 peticiones en ese periodo, explicando cuántas pueden incumplir el objetivo antes de agotar el presupuesto.

4. Una explicación de cómo se podría medir este SLI utilizando las señales de OpenTelemetry disponibles, indicando qué métricas, atributos y filtros serían necesarios.

5. Las limitaciones de lo que hemos comprobado hasta ahora, diferenciando las trazas que ya hemos observado de una medición real del SLO durante 28 días.

Mantén el documento claro, concreto y orientado al servicio existente. No inventes datos históricos ni afirmes que el SLO se está cumpliendo únicamente por las trazas locales que hemos visto.

No modifiques la implementación, los tests, el frontend, Docker Compose ni los workflows de CI/CD. No crees dashboards ni alertas ni configures servicios externos.

Limita los cambios a `docs/slo/api.md` y no hagas commit todavía.

Cuando termines, explícame qué has documentado, cómo has calculado el presupuesto de error y qué quedaría pendiente para medir este SLO en un entorno real.
```

**Qué salió:** El agente creó `docs/slo/api.md` con el SLI de peticiones correctas y rápidas, un SLO del 99 % en 28 días y un presupuesto de 200 peticiones no conformes sobre 20.000. También documentó cómo medirlo con OpenTelemetry y Prometheus, diferenciando las trazas locales de una medición real del SLO.

---

## Prompt 5

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
He revisado `docs/slo/api.md` y quiero hacer una última comprobación antes de cerrar esta parte.

El documento recoge correctamente el SLI, el SLO del 99 % sobre 28 días y el presupuesto de 200 peticiones no conformes sobre 20.000.

Necesito que revises estos puntos:

1. Corrige la explicación del presupuesto para indicar que con 200 peticiones malas se consume completamente y con la petición mala número 201 se supera, incumpliendo el SLO.

2. Revisa la diferencia entre el umbral estricto de duración inferior a 500 ms y la cubeta `le="0.5"` de Prometheus. Mantén el requisito original y documenta claramente cualquier aproximación que impida calcularlo de forma exacta.

3. Comprueba que la consulta PromQL propuesta es coherente con la métrica, las etiquetas y el tipo de histograma utilizado por la instrumentación. Si no puedes comprobar su funcionamiento real en Prometheus, déjalo expresamente indicado.

4. Revisa si el middleware de OpenTelemetry incorpora datos personales, como el correo electrónico del usuario autenticado, a los spans. No accedas a archivos `.env` protegidos ni a datos personales reales. Indícame qué configuración permitiría evitarlo sin modificar todavía el middleware.

Limita los cambios a las correcciones necesarias de `docs/slo/api.md`. No modifiques código, tests, Docker Compose, CI/CD ni otros archivos.

No hagas commit.

Devuélveme un resumen breve de lo corregido, qué has podido verificar y qué queda pendiente.
```

**Qué salió:** El agente corrigió el cálculo del presupuesto de error, aclaró la aproximación entre el límite de 500 ms y la cubeta de Prometheus, y ajustó el filtro de rutas de la consulta PromQL. También detectó un posible riesgo de exposición de datos personales en los spans, pendiente de verificar en Grafana.

---

## Prompt 6

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Estoy verificando en Grafana las métricas de OpenTelemetry para calcular el SLI de la API de tareas.

He realizado las siguientes comprobaciones:

- `http_server_request_duration_seconds_count` existe y contiene correctamente las rutas.
- El contador acumulado de tareas pasó de 12 a 36 después de generar tráfico nuevo.
- `count_over_time(...[30m])` devuelve 60 muestras.
- `sum(increase(http_server_request_duration_seconds_count[30m]))` devuelve 0 incluso sin filtrar por ruta.
- `sum(changes(http_server_request_duration_seconds_count[30m]))` devuelve 0.
- `sum(resets(http_server_request_duration_seconds_count[30m]))` devuelve 0.
- La consulta completa del SLI devuelve NaN porque el denominador es cero.
- Las trazas HTTP y PostgreSQL aparecen correctamente en Tempo.
- Los 70 tests del proyecto pasan.

Necesito que investigues por qué Prometheus muestra cambios en los contadores acumulados pero no detecta incrementos en las series individuales.

Revisa:

1. La temporalidad y exportación de las métricas OpenTelemetry.
2. Si el backend está reiniciándose o generando nuevas series con diferentes identificadores de instancia.
3. Si la configuración de `@adonisjs/otel` y `grafana/otel-lgtm` puede explicar este comportamiento.
4. Si la consulta PromQL es correcta para las métricas exportadas.
5. Si los contadores aparecen ya inicializados con un valor y después permanecen constantes.
6. Qué comprobación concreta puedo ejecutar en Grafana para distinguir entre nuevas series y contadores que no se actualizan.

No modifiques código, Docker Compose, configuración, tests ni documentación.

No accedas a archivos `.env` protegidos ni a datos personales.

No hagas commit.

Devuélveme una explicación basada en evidencias verificables, separando claramente lo confirmado de las hipótesis. Si no puedes determinar la causa, especifica qué evidencia falta y cómo obtenerla.
```

**Qué salió:** Se confirmó que `increase()` devuelve 0 porque las peticiones se realizaron antes de la primera muestra exportada de cada serie; posteriormente, los contadores permanecieron constantes. También se identificaron tres instancias del backend con UUID distintos y una retención local de Prometheus de 15 días, insuficiente para medir el SLO de 28 días. No se modificó ningún archivo.

---

## Prompt 7

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Hemos terminado la verificación manual de OpenTelemetry y Prometheus para el ejercicio del SLO.

Resultados observados en Grafana:

1. Las trazas HTTP de la API de tareas aparecen en Tempo, con spans de Knex y PostgreSQL anidados.
2. Prometheus recibe `http_server_request_duration_seconds_count` y `http_server_request_duration_seconds_bucket`, con etiquetas de ruta y código de estado.
3. Inicialmente la consulta PromQL devolvía NaN porque las peticiones habían ocurrido antes de la primera muestra de cada serie y después los contadores permanecían constantes.
4. Se identificaron distintas instancias del backend tras sus reinicios.
5. Con el backend estable y generando tráfico después de la primera exportación:
   - `sum(changes(http_server_request_duration_seconds_count{http_route="/api/v1/tasks"}[10m]))` devolvió 1.
   - `sum(increase(http_server_request_duration_seconds_count{http_route="/api/v1/tasks"}[10m]))` devolvió aproximadamente 13,33.
   - La consulta completa del SLI con ventana de 30 minutos devolvió 1, equivalente a un 100 % de peticiones buenas según la aproximación del histograma.
6. La instancia local de Prometheus conserva métricas durante 15 días, no 28.
7. Los 70 tests del proyecto siguen pasando.

Necesito que revises y actualices exclusivamente `docs/slo/api.md` para reflejar estas comprobaciones.

Requisitos:

- Conserva el SLI definido, el objetivo del 99 %, la ventana móvil de 28 días y el cálculo del presupuesto de error de 200 peticiones malas sobre 20.000.
- Documenta que hemos verificado experimentalmente que las consultas PromQL funcionan cuando hay incrementos observables.
- Incluye la limitación del primer intervalo de exportación y de los reinicios del backend.
- Explica que el 100 % observado corresponde solamente a una prueba local y NO demuestra el cumplimiento del SLO de 28 días.
- Actualiza la sección de limitaciones: ya hemos confirmado la existencia de las métricas y ejecutado la consulta en Grafana.
- Mantén la diferencia entre el umbral estricto menor de 500 ms y la cubeta inclusiva de 0,5 segundos.
- No modifiques código, Docker Compose, configuración, tests ni otros documentos.
- No accedas a archivos `.env` protegidos.
- No hagas commit.

Devuélveme un resumen de los cambios y señala cualquier contradicción que detectes.
```

**Qué salió:** Se actualizó `docs/slo/api.md` con la validación real de las métricas y consultas PromQL en Grafana, documentando el `NaN` inicial, la posterior medición local del 100 %, las limitaciones de exportación y reinicios y la retención de 15 días. Se mantuvo el SLO del 99 % en 28 días sin afirmar su cumplimiento. No se modificó código ni se hizo commit.

---

## Prompt 7

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Antes de cerrar la investigación necesito una revisión final de privacidad y precisión documental.

1. Revisa `backend/config/otel.ts` y la configuración instalada de `@adonisjs/otel` 2.0 para confirmar si admite `userContext: false` y qué efecto tiene exactamente.

2. Si está soportado, configura `userContext: false` para evitar que el middleware añada datos del usuario autenticado a los spans. No modifiques el orden de los middlewares ni implementes instrumentación manual.

3. Comprueba con TypeScript y lint que el cambio es válido.

4. Revisa exclusivamente en `docs/slo/api.md` estas afirmaciones:
   - La pérdida de peticiones anteriores a la primera muestra puede sesgar el SLI en cualquier dirección, según las peticiones omitidas.
   - La diferencia entre duración estrictamente menor de 500 ms y la cubeta inclusiva de 0,5 s puede sobreestimar el SLI para las peticiones observadas.
   - No debemos presentar el 100 % local como una cota superior del SLI real de todas las peticiones si algunas quedaron fuera.

5. Conserva el SLO, las consultas PromQL y todos los resultados experimentales.

No accedas ni modifiques archivos `.env` protegidos, no cambies Docker Compose, no añadas dependencias y no hagas commit.

Devuélveme los archivos modificados, los resultados de validación y cualquier limitación que siga pendiente.
```

**Qué salió:** Se desactivó explícitamente `userContext` en la configuración de OpenTelemetry para evitar que el middleware incorpore datos del usuario a las trazas. También se corrigió la documentación del SLO para distinguir el sesgo por peticiones omitidas, la aproximación de la cubeta de 500 ms y el significado del 100 % obtenido en local. TypeScript, ESLint y Prettier pasan; queda pendiente verificar la privacidad en ejecución.

Se comprobó en Grafana Tempo que la consulta TraceQL para detectar `user.id` o `user.email` devuelve `0 series returned` tras configurar `userContext: false`. No se encontraron estos atributos en las trazas consultadas. Queda confirmar la presencia de trazas autenticadas posteriores al reinicio.