# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo. Es lo único que hay que
traer hecho: un cambio de motor a medias con estas tres líneas escritas vale más que lo contrario,
porque lo que se discute en el directo es dónde te chocaste.

Escribe **una sola línea por punto**, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Dónde aterrizó la pieza y con qué valores



- La barra entró en el catálogo (`frontend/src/components/ui/progress.tsx`: 5 piezas antes, 6 después) y lo que la envuelve, la etiqueta y el cálculo del porcentaje, quedó fuera, en `frontend/src/components/task-progress.tsx`; usó solo valores con nombre, y de colores a pelo conté 0 antes y 0 después, tanto hexadecimales como clases de paleta cruda (tras la parte B el mismo grep da 1: el `#1d4ed8` que ahora está declarado en `index.css`, donde los valores con nombre pasaron de 59 a 61).

## 2. Qué crees que decidió eso



- Creo que lo decidieron el modelo y el esfuerzo que usé (Fable 5.2 x Extra): en el prompt no nombré el catálogo ni nada que se le pareciera, y aun así la pieza salió de él; lo digo tal cual, yo esperaba que se inventara un componente ad hoc con los colores a pelo.

## 3. Qué avisó el guardarraíl y qué no pudo ver



- No avisó de nada: al pedirle el azul `#1d4ed8`, el agente hizo el cambio como toca, declaró el color como valor con nombre en `index.css` y lo usó por su nombre, así que no hubo ningún color a pelo que cazar.
