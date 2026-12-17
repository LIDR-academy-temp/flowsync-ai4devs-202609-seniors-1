# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- 24 trazas de `flowsync-api` en las últimas 24 h (incluidas mis peticiones de prueba con curl). La más lenta fue `GET /api/v1/account/profile` con 51,8 ms: 11,9 ms en tres consultas a PostgreSQL (la mayor, 9,1 ms, es el `update` de `auth_access_tokens`) y unos 40 ms sin span propio, que no he podido atribuir.

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- No llegó nada al primer intento, y no fue ninguna de las tres trampas (el import de OpenTelemetry es la primera sentencia de `server.ts`, las variables están en los tres ficheros y el puerto de `.env` es el 4318, comprobado). El puerto 3333 lo servía un `npm run dev` de la semana pasada (PID 2694480, arrancado a las 00:50) y el arranque nuevo no lo obtenía. Al parar los procesos viejos y dejar uno solo, las trazas llegaron a la primera. No he comprobado si el proceso viejo tenía la instrumentación cargada.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- 200 peticiones fallidas (1 % de las 20.000 supuestas) en 28 días. Con el volumen real de un equipo pequeño, probablemente muy inferior, el 1 % da muy poco margen: con 2.000 peticiones serían 20 fallos, y un despliegue malo los consume en una tarde. Me parece poco, y habrá que recalcularlo con el volumen real antes de fijar la alerta.
