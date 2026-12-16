# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: una Parte A a medias con estas tres líneas escritas vale más que lo contrario, porque
lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- 23 trazas 
- La mas lenta es una POST /api/v1/auth/signup que tomo 144 ms
- El tiempo no se fue ni en una petición HTTP ni, sobre todo, en la base de datos. La mayor parte se fue en el propio código de flowsync-api, en tramos que no tienen ningún span hijo. Lo más probable en un signup: el hueco de ~80 ms está justo entre "comprobar si el usuario existe" (select) y "crear el usuario" (insert). Ahí es donde se suele hashear la contraseña (bcrypt, argon2, scrypt)

-

## 2. Qué cambiaste para que llegaran

Qué cambiaste para conseguir que llegaran. Si al principio no aparecieron, explica cuál era el
problema. Si funcionó al primer intento, indícalo también.

Funciono al primero intento

-

## 3. Tu presupuesto de error

Cuánto presupuesto de error obtuviste, en peticiones, y si te parece mucho o poco para un mes de uso real de FlowSync.

presupuesto = volumen de la ventana × (1 − objetivo)
            = 20.000 × (1 − 0,99)
            = 200 peticiones

Para errores sueltos en un equipo pequeño (5 personas) parece razonablemente suficiente, saldrian 10 errores al dia, 2 por persona. Para caidas, ya es mas justo, en hora y media de caida continua se iria el presupuesto del mes. Teniendo en cuenta que es una herramienta interna, se podria empezar asi

-
