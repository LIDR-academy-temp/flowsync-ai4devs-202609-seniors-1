# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- Primera observación (Grafana, últimos 15 min): 10 trazas. Segunda observación (Tempo, revisión posterior): 11; la más lenta es `POST /api/v1/auth/login` con 254 ms, y el `GET /api/v1/tasks` de 14 ms que anoté al principio era la más rápida. En la de 254 ms, el tramo `insert flowsync.auth_access_tokens` (knex) ocupa 137,7 ms (54 %), el `select flowsync.users` 9,1 ms y unos 107 ms no tienen tramo hijo (76 ms entre las dos consultas); los tramos de knex se miden desde el cliente, así que no separan espera de conexión, red y ejecución en PostgreSQL.

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- Llegaron al primer intento: no hizo falta ninguna corrección para que se exportaran.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- 200 peticiones sobre 20.000 en 28 días (1 %): me parece razonable para la madurez actual de FlowSync, exigente sin imponer infraestructura desproporcionada; habrá que reevaluarlo cuando crezcan el uso y la criticidad del servicio.
