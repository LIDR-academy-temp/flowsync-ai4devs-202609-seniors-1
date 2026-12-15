# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- El comando de Docker devolvió 0 coincidencias con Trace ID, aunque Grafana Tempo confirmó la llegada de múltiples trazas de flowsync-api; entre las trazas visibles, la mayor duración individual observada fue de 108 ms en GET /api/v1/tasks, con consultas SQL anidadas, sin haber identificado qué tramo consumió más tiempo.

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- Instalé @adonisjs/otel, configuré la exportación OTLP mediante variables de entorno, activé la instrumentación de PostgreSQL y añadí Grafana LGTM con Docker Compose; las trazas llegaron correctamente a Tempo al realizar peticiones HTTP, sin necesidad de corregir errores de conexión.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- Para un SLO del 99 % sobre 20.000 peticiones estimadas en una ventana móvil de 28 días, calculé un presupuesto de 200 peticiones malas; me parece ajustado para un mes de uso real, porque un incidente breve podría consumir una parte importante del presupuesto.
