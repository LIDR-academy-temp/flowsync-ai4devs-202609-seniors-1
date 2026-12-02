# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

1. **Dónde aterrizó la pieza y con qué valores,** con los números que contaste: dentro o fuera del catálogo, cuántos colores a pelo había antes y cuántos después.

La barra de progreso se creó en frontend/src/components/task-progress.tsx, fuera de components/ui/, reutilizando Radix y los tokens semánticos existentes; el catálogo mantuvo sus 5 componentes, los 59 tokens y las coincidencias de colores directos pasaron de 0 a 0.

2. **Qué crees que decidió eso.** Es la pregunta interesante del ejercicio, y la respuesta no está en ningún sitio: se deduce mirando qué información tenía delante el agente cuando escribió. Si tu resultado no es el que esperabas al leer las lecciones, dilo tal cual: es el dato del ejercicio.

Creo que el agente creó el componente fuera del catálogo porque no encontró un Progress existente y, al fallar la instalación de shadcn por permisos de npm, optó por utilizar directamente Radix y los estilos que ya tenía disponibles.

3. **Qué avisó el guardarraíl y qué no pudo ver.** Un script solo caza lo que es mecánico; lo demás se queda fuera, y saber cuál es ese resto es la mitad del asunto.

El hook detectó el hexadecimal #2563EB en task-progress.tsx:32 y avisó sin bloquear la edición, pero no puede detectar si una pieza se ha creado fuera del catálogo ni los cambios realizados fuera de las herramientas Write o Edit de Claude. Aunque podría añadirse otro hook para señalar componentes creados fuera de components/ui/, no podría decidir por sí solo si deberían pertenecer al catálogo, y tampoco detecta cambios hechos fuera de las herramientas Write o Edit de Claude.

-
