# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- 43 trazas (El agente ha generado algunas comprobando el funcionamiento)
- En la traza más lenta con un total de 86 ms (GET /api/v1/tasks) el mayor tiempo se fué en select flowsync.auth_access_tokens (46.93ms) seguido de la consulta a base de datos (select flowsync.tasks) con 10ms


## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- Funcionó al primer intento.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- 200 peticiones para la ventana.
- Me parece un limite bastante ambicioso (teniendo en cuenta que no solo se trata de peticiones erroneas, tambień incluye peticiones "lentas")

