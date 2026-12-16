# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- Llegaron 12 trazas con `service.name=flowsync-api`, contadas en Tempo porque el servicio `observability` es `grafana/otel-lgtm` y no un colector con exportador `debug` (7 `GET /api/v1/tasks`, 2 `POST /api/v1/tasks`, 1 `POST /api/v1/auth/signup`, 1 `PATCH /api/v1/tasks/:id/status` y 1 `GET /`); la más lenta fue `POST /api/v1/auth/signup` con 335 ms, de los que las consultas a la base solo suman unos 75 ms (`select users` 36, `insert users` 29, `insert auth_access_tokens` 10), así que el tiempo se fue en la propia petición y no en la base: que sea el hash de la contraseña es una inferencia mía, no una medida, porque la traza no tiene un tramo propio para el hash; además dos `GET /api/v1/tasks` rondaron los 290 ms, casi todo en un único tramo de 218 ms.

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- Llegaron a la primera, sin arreglar nada para que la traza apareciera; lo que chocó fue lo de alrededor: el puerto 3000 lo ocupaba otro proyecto mío, la instalación hizo obligatorias `APP_NAME`, `APP_VERSION` y `APP_ENV` y eso habría roto la CI y la imagen de producción (las dejamos opcionales en `start/env.ts`), `backend/.env.test` no las tenía y la suite seguía en verde sin ellas (así que no avisaba de nada), en `.env.test` quedó `APP_ENV=development` porque el enum no admite `test`, y el hook `datos-que-no-salen` bloqueó un commit por un correo real que venía en un aviso `deprecated` de `package-lock.json`.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- 200 peticiones malas en 28 días sobre 20.000 supuestas (no medidas), unas 7 al día: en peticiones parece poco, pero con un tráfico como el que generé, de unas 30 peticiones por hora, esas 200 se gastan con unas 6–7 horas de caída total en el mes, y eso para una herramienta que un equipo usa a diario me parece mucho margen en tiempo; a la vez es frágil por el otro lado, porque con tan poco volumen un solo incidente corto se come una parte grande del presupuesto y dos `GET /api/v1/tasks` ya rondaban los 290 ms en local y sin carga, a menos del doble del umbral de 500 ms, así que la latencia, más que los 5xx, es lo que puede gastarlo; hasta tener el volumen real, el 99 % me vale como punto de partida, no como compromiso.
