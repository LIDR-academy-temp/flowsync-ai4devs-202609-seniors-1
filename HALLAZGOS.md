# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- El comando `grep "Trace ID"` me dio 0, pero no porque no llegaran trazas: el contenedor no las escribe en su log, las guarda en Tempo, que es de donde las lee Grafana. En Grafana, buscando por `service.name = flowsync-api`, vi 23 trazas. La más lenta fue un `POST /api/v1/auth/login` fallido (400) de 198,9 ms. Al abrirla, la consulta a la base de datos ocupa solo 3,7 ms y el resto del tiempo se va dentro de la propia petición, probablemente en comprobar la contraseña. En el `signup` (136,8 ms) pasa lo mismo: la base apenas suma 14 ms.

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- Llegaron a la primera. Lo que hizo falta fue el propio cambio que ya hizo la instrumentación: cambiar `APP_NAME` de `adonisjs_app` (lo que deja `node ace add`) a `flowsync-api` y declarar el destino `lgtm` al 4318. La importación de `otel.ts` quedó la primera de `bin/server.ts`. Después pedí añadir las variables a `backend/.env.test`, que faltaban. No bloqueaban nada, pero sin ellas fallaría en un entorno sin `.env`, como CI. Lo único que se cruzó fue que mi servidor de desarrollo ya estaba arrancado en el 3333 antes de instrumentar. Se recargó solo, pero lo reinicié con make start para que OTel se activara desde el arranque, y las trazas de la web (`signup, GET /api/v1/tasks…`) llegaron con él.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- Con un objetivo del 99 % sobre una ventana móvil de 28 días y un volumen supuesto de 20.000 peticiones, el presupuesto es el 1 %: 200 peticiones malas, unas 7 al día. Para el volumen supuesto me parece holgado, porque la petición más lenta que medí fue de 198 ms, lejos del umbral de 500 ms. Pero el volumen real de un equipo de cinco personas seguramente esté muy por debajo de 20.000. Con 2.000 peticiones reales serían 20 malas al mes, menos de una al día, y unos pocos 5xx seguidos lo agotarían.
