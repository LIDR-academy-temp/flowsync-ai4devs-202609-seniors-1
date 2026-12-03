# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Las filas que cambian y la rama

Cuántas filas cambian de valor en tu cambio de esquema, medido con una consulta, y en qué rama del
árbol de reversibilidad cae. Si tu migración no toca datos, dilo tal cual: también es una respuesta.

La barra quedó en `frontend/src/components/task-progress.tsx`, fuera de las 5 piezas UI; los valores con nombre siguen en 59 y los colores escritos a pelo pasaron de 0 antes de la prueba a 1 después (`bg-blue-600`).

## 2. Lo que la batería de pruebas no podía ver

Una cosa que la batería de pruebas no podía ver. Si no encontraste ninguna, escribe qué buscaste y dónde.

Creo que quedó fuera porque la petición solo describía el resultado y no pedía reutilización, aunque el agente ya había visto el inventario y los valores del proyecto; aun así eligió crear el markup con `section` y `div`.

## 3. Tu duda

De qué dudaste, o qué no pudiste comprobar.

Al simular `PostToolUse`, el hook avisó de `bg-blue-600` y permitió seguir; solo revisa archivos recibidos por `Write|Edit` dentro de `frontend/src/` salvo `index.css`, así que no detecta `rgb()`/`hsl()`, valores dinámicos ni si debía reutilizarse una pieza.
