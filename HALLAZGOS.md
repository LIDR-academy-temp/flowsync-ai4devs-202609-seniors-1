# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- Llegaron 45 trazas, lo he comprobado manualmente con  `docker compose logs observability | grep "Trace ID" | sort -u | wc -l` tras haber hecho `docker compose logs observability` en el terminal.
- El tramo más lento es el registro de usuario (`POST /api/v1/auth/signup`), con unos 201 ms.

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

- Funcionó al primer intento: con el prompt de la Parte A las trazas llegaron sin arreglar nada; solo tuve que reiniciar la aplicación con `make start`, porque el `npm run dev` que tenía abierto arrancó con el `APP_NAME=adonisjs_app` que puso el instalador.

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de
uso real de FlowSync.

- 200 peticiones en 28 días (1 % de 20.000, unas 7 al día); me parece mucho para FlowSync, porque un equipo pequeño no llegaría a 20.000 peticiones al mes y con el volumen real el presupuesto bajaría.