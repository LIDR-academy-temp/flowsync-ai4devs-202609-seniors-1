# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario, porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Las filas que cambian y la rama

Cuántas filas cambian de valor en tu cambio de esquema, medido con una consulta, y en qué rama del árbol de reversibilidad cae. Si tu migración no toca datos, dilo tal cual: también es una respuesta.
```
En mi caso, git diff upstream/s10/start  -- ./backend/database/schema.ts sale vacío. Sin embargo, hay impacto al cambiar el motor:

1. due_date llega como Date, no como texto: las tareas vencidas nunca se marcan como vencidas. La API devuelve dueDate en otro formato, y según el huso del servidor puede salir un día antes.
2. Ahora se aplica la longitud de varchar: un full_name de más de 255 caracteres da 500, porque el validador no tiene maxLength.
3. Ids enteros de 32 bits y tipo estricto: un :id que no sea número o que pase de 2³¹−1 da 500 en vez de 404, en los tres endpoints con :id.
```
## 2. Lo que la batería de pruebas no podía ver

Una cosa que la batería de pruebas no podía ver. Si no encontraste ninguna, escribe qué buscaste y dónde.

```
Las pruebas no pueden ver ninguno de los tres efectos, porque no hay ninguna que pase por esos caminos. Las de tareas se reducen a tests/functional/tasks/assignee.spec.ts, que solo comprueba el responsable de la tarea.

1. due_date llega como Date. Ninguna prueba crea una tarea con fecha, la vuelve a leer y mira dueDate o isOverdue. Solo se ve al leer de la base: el PUT /due-date responde bien porque devuelve el texto que se acaba de escribir. El desfase de un día tampoco aparecería aunque hubiera prueba, porque las pruebas corren en UTC.
2. Longitud de varchar. Ninguna prueba manda un fullName de más de 255 caracteres. Las de signup solo usan nombres cortos o null.
3. Ids inválidos o fuera de rango. Ninguna prueba pide /tasks/abc, /tasks/99999999999 ni un id que no exista. Las de assignee.spec.ts solo usan ids reales.
```


## 3. Tu duda

De qué dudaste, o qué no pudiste comprobar.

```
Me apoye en Claude Code para hacer el análisis, validando las respuestas (human in the loop). Siempre me queda la duda si la IA tendrá todo cubierto, aún con prompts detallados con suficiente contexto. Reconozco que es un sesgo y que debo de apalancarme en su uso, ya que en estos momentos no hay ninguna otra fuente o herramienta que consolide el conocimiento de manera tan rápida y precisa como los LLMs si se utilizan correctamente (en este caso, impacto de migración de SQLite a Postgre).
```
