# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Cuántos de tus casos nuevos fallaron y cuántos de los que ya había siguieron en verde, con la cifra que te dio la pantalla.

- Pruebas unitarias (todas nuevas, no existía ninguna): Fallaron 2 de los 8 casos que se contruyeron para «Cuándo una tarea está vencida»
- Pruebas funcionales (7 escenarios nuevos): Fallaron 3 de los 7 escenarios que se contruyeron para «Cuándo una tarea está vencida». Las pruebas funcionales que ya existian siguieron en verde.

## 2. Cuál de tus casos nuevos PASÓ, si alguno pasó, y por qué crees que pasó. Es la pregunta más interesante del ejercicio, y la respuesta no está en ningún sitio: se deduce mirando qué tienen en común los que fallaron.

- Pasaron 10 de las 15 pruebas nuevas: 4 funcionales y 6 unitarias. Solo 4 pasan porque la regla lo cumple de verdad; las otras 6 pasan por casualidad. La causa de las casualidades es que la base de datos entrega la fecha como objeto `Date`, y al compararlo con el texto del día el resultado es siempre `false`. Por eso cualquier prueba que espera «no vencida» sale verde, cumpla la regla o no.

## 3. Tu duda

De qué dudaste, o qué no pudiste comprobar.

-

