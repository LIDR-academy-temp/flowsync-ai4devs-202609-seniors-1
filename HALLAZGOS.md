# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- Llegaron 11 trazas distintas (58 tramos) de `flowsync-api` tras registrarme, crear dos tareas y cambiar el estado de una; la más lenta fue `POST /api/v1/auth/signup`, con 334,6 ms en el tramo `Server`, de los que sus tres consultas (insert de `auth_access_tokens` 26,4 ms, insert de `users` 25,5 ms y select de `users` 19,9 ms) suman solo 71,8 ms, así que el tiempo se fue dentro de la propia petición y no en la base de datos; en `/api/v1/tasks` la más lenta fue un `GET` de 208,8 ms.

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- Llegaron al primer intento: no hubo que cambiar nada para que aparecieran; el único tropiezo fue que el enum de `APP_ENV` que genera el instalador no admitía `test` para `.env.test` y `openapi.yml`, se añadió y la suite siguió en 70 de 70, pero eso afectaba al arranque de las pruebas, no a las trazas.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- Con 20.000 peticiones supuestas en 28 días y un objetivo del 99 %, el presupuesto es de 200 peticiones malas (unas 7 al día de unas 714); me parece holgado para un equipo pequeño, porque con lo medido hoy ninguna ruta de tareas pasó de 209 ms, lejos de los 500 ms, aunque con poco tráfico real unas pocas peticiones lentas seguidas ya se comerían una parte visible del presupuesto.
