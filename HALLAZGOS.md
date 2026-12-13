# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- Aparecieron 10 trazas de `flowsync-api` en Tempo (1 registro, 6 listados, 2 altas de tarea y 1 cambio de estado), y la más lenta fue `POST /api/v1/auth/signup` con 257 ms, donde el tiempo se fue en la propia petición y no en la base de datos: sus 3 consultas a PostgreSQL suman unos 19 ms y los ~238 ms restantes no tienen un tramo propio en la traza; el comando de la plantilla da 0 porque esa imagen no escribe las trazas en sus registros, así que las conté en Tempo.

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- No cambié nada: llegaron a la primera, solo levanté `observability`, arranqué con `make start` y generé tráfico desde el navegador; creo que fue porque mi prompt ya llevaba las tres cosas que suelen morder (`import '../otel.js'` como primera línea de `bin/server.ts`, las tres variables nuevas en `.env`, `.env.example` y `.env.test`, y el puerto 4318 y no el 4317), y el agente las dejó así en el commit.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- Me salieron 200 peticiones malas en 28 días (el 1 % de un volumen supuesto de 20.000, unas 7 al día, sin tráfico real medido); me parece razonable para un proyecto de este tamaño, porque a unas 30 peticiones por hora equivale a unas 6,7 horas de caída total, pero solo vale para ese supuesto: el presupuesto es el 1 % del volumen real, así que con menos tráfico sería bastante menor y el umbral de la alerta (unas 11 malas en 6 h) habría que revisarlo.
