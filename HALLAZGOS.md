# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Dónde aterrizó la pieza y con qué valores

Con los números que contaste: dentro o fuera del catálogo, cuántos colores a pelo había antes y cuántos después.

- La pieza se creó en `frontend/src/components/ui`. Piezas en el catálogo: 5 -> 6. Colores a pelo: 1 (`text-white`) -> 3 (`text-white`, `bg-[#1D4ED8]` y `bg-[#1D4ED8]/20`). Valores con nombre:eran 0 y siguen a 0.

## 2. Qué crees que decidió eso

Es la pregunta interesante del ejercicio, y la respuesta no está en ningún sitio: se deduce mirando qué información tenía delante el agente cuando escribió. Si tu resultado no es el que esperabas al leer las lecciones, dilo tal cual: es el dato del ejercicio.

- Quizás mi palabra de "crear un componente" sugestionó hacerlo así. Pero la propia respuesta me está indicando el por qué "Lo traje con npx shadcn@latest add progress, que es como pide CLAUDE.md". En el mismo CLAUDE.md también indica que "componentes generados en src/components/ui/ — se traen con npx shadcn@latest add <componente>".

## 3. Qué avisó el guardarraíl y qué no pudo ver

Un script solo caza lo que es mecánico; lo demás se queda fuera, y saber cuál es ese resto es la mitad del asunto.

- Realmente no me avisó el guardarraíl, porque se hizo mediante una tool que no controlaba el hook. En el prompt 7, el agente cambió el color a #1D4ED8 con sed desde Bash y el hook solo escucha Write|Edit, así que no avisó. El agente afirmó que "debería avisar" sin comprobarlo. Simulándolo por Edit, sí que da el aviso.


## Observaciones

Para no mezclarlo con los hallazgos concretos solicitados, me he encontrado con varias incoherencias que debo dejar anotadas:
1. En la web solicitaba sólo una progress-bar, y yo en mi contexto mental pensé en un componente para usar después. Hasta el momento de la revisión final, con todo hecho no vi que en el README.md solicitaba una feature para la pantalla de tareas.
2. Tampoco se explicitaba lo que se debía subir en el push y en el posterior PR, y como el propio agente no me hizo commit, entendía (como en otros casos) que sólo eran necesarios el HALLAZGOS.md y el prompts.md.
3. Al no aceptarse esta solución por parte del agente revisor he seguido tal y como tenía la aplicación, con lo que la barra me la ha montado sobre el componente ya creado (no era el aprendizaje del ejercicio pero sí el objetivo para el revisor).
