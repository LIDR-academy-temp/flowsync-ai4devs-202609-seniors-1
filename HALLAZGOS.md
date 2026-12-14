# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- El comando del enunciado me da 0, porque mi destino es `grafana/otel-lgtm` y no escribe las trazas en sus logs; en Grafana (http://localhost:3000/explore) sí están: 36 trazas de `flowsync-api`, 3 de ellas de las peticiones de prueba del agente. Ninguna es especialmente lenta: la más lenta de las mías fue un `GET /api/v1/account/profile` de 50,57 ms, y lo curioso es que nada concreto explica la «demora»: sus tres consultas (dos a `auth_access_tokens` y una a `users`) suman unos 3 ms, la más larga 1,26 ms, así que casi todo el tiempo es del propio tramo de la petición, con unos 40 ms antes de la primera consulta sin ningún tramo hijo.

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- No tuve que cambiar nada: funcionó al primer intento y las trazas aparecieron en Grafana enseguida. Solo tuve que refrescar el navegador una vez, y seguramente no era un problema: el backend exporta los tramos por lotes cada pocos segundos y Grafana Explore no se refresca solo.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- El presupuesto es el 1 % de 20.000, o sea 200 peticiones, y crece con el tráfico (con 50.000 serían 500). No es mi área, pero me parece poco frente a un solo incidente: con el volumen supuesto son unas 30 peticiones por hora, así que 200 equivalen a menos de siete horas con la API de tareas caída, y un despliegue roto que se quede toda una noche se lo come entero. Para el día a día, en cambio, sobraría: mi petición más lenta tardó 50 ms, una décima parte del umbral.
