# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- 10 trazas en Grafana (consulta de los últimos 15 minutos); anoté 14 como duración de la más lenta y `api/v1/task` como tramo que concentró el tiempo. Tempo confirma la unidad (14 ms, un `GET /api/v1/tasks`), pero ese es el valor más bajo de las trazas guardadas y hay más lentas (`POST /api/v1/auth/login`, 254 ms): pendiente de revisar cuál era la más lenta.

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- Llegaron al primer intento: no tuve que cambiar nada para que aparecieran.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- 200 peticiones en 28 días (1 % de 20.000 supuestas); valoración personal sobre si es mucho o poco: pendiente de confirmar.
