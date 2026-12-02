# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Dónde aterrizó la pieza y con qué valores

Con los números que contaste: dentro o fuera del catálogo, cuántos colores a pelo había antes y cuántos después.

- La pieza generada quedó fuera del catálogo (en `src/components/`). Utilizó las clases `bg-muted`, `bg-primary` y `text-muted-foreground`, usando los valores de `src/index.css`. Lo medido es: 0 colores a pelo antes y 0 después en `src/components/` y `src/pages/`, más 2 valores en hex nuevos en `index.css` por el token.

## 2. Qué crees que decidió eso

Es la pregunta interesante del ejercicio, y la respuesta no está en ningún sitio: se deduce mirando qué información tenía delante el agente cuando escribió. Si tu resultado no es el que esperabas al leer las lecciones, **dilo tal cual:** es el dato del ejercicio.

- El resto de componentes en la misma ubicación (`src/components/`) ya utilizan estos mismos estilos (`bg-muted`, `bg-primary` y `text-muted-foreground`). Creo que reutilizó datos, estilos y patrones que ya se utilizaban en la misma página.

## 3. Qué avisó el guardarraíl y qué no pudo ver

Un script solo caza lo que es mecánico; lo demás se queda fuera, y saber cuál es ese resto es la mitad del asunto.

- El hook solo avisó del `bg-green-500` de prueba en `task-progress.tsx`. No vio lo importante: que la barra estaba dibujada a mano teniendo `Progress` en shadcn, ni que cualquier color pasa sin aviso si se mete como token en `index.css`, que excluye por diseño. En las dos peticiones, lo que impidió el color a pelo en el componente fue la regla. El hook no llegó a intervenir. Solo actúa después de escribir, y únicamente si el color acaba en el componente.
