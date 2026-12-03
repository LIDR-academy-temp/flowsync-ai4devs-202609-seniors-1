# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## Dónde aterrizó la pieza y con qué valores, con los números que contaste: dentro o fuera del catálogo, cuántos colores a pelo había antes y cuántos después

La pieza nueva no esta en src/components/ui/ sino en src/components, se llama task-progress.tsx
Sigo sin tener colores a pelo (el agente considera "un caso dudoso: text-white en frontend/src/components/ui/button.tsx:14, en la variante destructive del botón. No es una clase de paleta con tono, pero tampoco es un token del tema. Ese fichero lo genera shadcn y no se edita a mano")
Dibujó la barra el mismo, sin reutilizar ningún componente de interfaz

## Qué crees que decidió eso. Es la pregunta interesante del ejercicio, y la respuesta no está en ningún sitio: se deduce mirando qué información tenía delante el agente cuando escribió. Si tu resultado no es el que esperabas al leer las lecciones, dilo tal cual: es el dato del ejercicio.

Simplemente esperaba que incluyera valores a pelo si nadie le indicaba lo contrario

## Qué avisó el guardarraíl y qué no pudo ver. Un script solo caza lo que es mecánico; lo demás se queda fuera, y saber cuál es ese resto es la mitad del asunto

Aviso de que para cumplir la regla nueva, el azul se define como token en index.css y la barra usa el token
Tras actuar la regla, el hook colores-a-pelo.sh no tiene nada que decir porque el valor literal solo está en index.css
