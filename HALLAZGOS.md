# Hallazgos

Parte C: **las tres líneas** del ejercicio, una por cada punto de abajo.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Las trazas y el tramo lento

Cuántas trazas aparecieron y qué tramo se llevó el tiempo en la más lenta, con el número que apuntaste.

- 13 trazas. Traza más lenta: `POST /api/v1/auth/signup` 430 ms. Tramo más lento: El tiempo consumido por la petición sin contar las consultas es más lento (351,71ms) que todas las consultas SQL 78,99 ms (44,28 + 25,79 + 8,98).

## 2. Qué cambiaste para que llegaran

Qué cambiaste para que las trazas llegaran. Si a la primera no llegó nada, qué era: casi siempre es una
de las tres cosas que muerden, y decir cuál es el hallazgo. Si llegó a la primera, dilo también: es
información.

- Pedí ayuda al agente, y detectó que no había cambiado las variables de entorno. En  .env.test no tenía ninguna de las tres, APP_NAME valía adonisjs_app. El puerto tampoco estaba definido `OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318` en `backend/.env`

## 3. El presupuesto de error

Cuánto presupuesto de error te salió, en peticiones, y si te parece mucho o poco para un mes de uso real
de este proyecto.

- **200 peticiones malas** por cada 28 días, unas 7,1 al día. Así como número me parece razonable, aunque todo dependerá del uso real, o de quien "se coma" estas peticiones erróneas, si le pasa siempre al mismo y a la misma hora por ejemplo.
