# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Ninguna. Las trazas no salían en los logs de grafana, pero sí en el datasource `Tempo`. La traza más lenta fue `GET /api/v1/account/profile` con 119 ms, seguida de \`POST /api/v1/auth/login\`, con 57ms.

## 2. Qué cambiaste para que llegaran

No cambié nada. Le di al agente las advertencias para que fuera a tiro hecho. Simplemente tuve que buscar en el datasource `Tempo`.

## 3. Tu presupuesto de error

SLO del 99 % con un volumen supuesto de 20.000 peticiones en 28 días, así que el presupuesto es de 200 peticiones malas (unas 7 al día). Para hacer una aplicación cutre me parece más que aceptable. Si esperas ganar dinero con esa calidad creo que es ser demasiado conformista.