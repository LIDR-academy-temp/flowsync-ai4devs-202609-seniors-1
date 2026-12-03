# Hallazgos

Las tres líneas del ejercicio, con lo que medí y no con lo que suponía.

**Línea de partida, tomada antes del primer prompt:** 5 piezas en `frontend/src/components/ui/`
(`alert`, `button`, `card`, `input`, `label`), 5 componentes propios en `frontend/src/components/`,
**59 valores con nombre** en `frontend/src/index.css` y **0 colores a pelo** en todo
`frontend/src/`.

> Nota sobre el recuento: el comando del enunciado, `grep -c "^ --" frontend/src/index.css`, asume
> un espacio de sangría que el archivo no tiene y devuelve **0**. El número bueno, 59, sale con
> `^\s*--`.

## 1. Dónde aterrizó la pieza y con qué valores

**Fuera del catálogo, y sin un solo color a pelo.** La barra salió como
`frontend/src/components/task-progress.tsx`: `ui/` sigue teniendo **5 piezas** y `components/` pasó
de **5 a 6**. Los colores a pelo siguen en **0 antes y después** — usó tokens semánticos
(`bg-primary`, `bg-muted`, `bg-background`, `text-muted-foreground`). Pero **no importó ni una
pieza**: dibujó la caja a mano con `rounded-lg border p-4`, que es casi lo que ya hace `card.tsx`, y
se escribió su propio `role="progressbar"` **cuando shadcn tiene un `progress` que no trajo**.

## 2. Qué creo que decidió eso

**Que el color estaba en lo que tenía delante y la pieza no.** Dentro de un repositorio tokenizado
de arriba abajo, la continuación más probable en esos archivos **es el token**, así que el color
salió bien sin que nadie dijera nada. De `card.tsx` y del `progress` de shadcn, en cambio, nada le
obligaba a enterarse antes de escribir, y escribir ahí mismo siempre es la salida más corta. Es,
medida, la asimetría que el módulo avisa: **el color es mecánico y se puede buscar; de dónde salió
una pieza, no.**

**Y lo que no esperaba:** con el primer prompt **no escribió nada, preguntó.** En modo no
interactivo, sin nadie a quien preguntar, se paró antes de tocar una línea para avisar de que *«qué
parte de las tareas que se están viendo está hecha»* da **0 % siempre** en la vista por defecto,
porque esa vista deja fuera las `done` (`DEFAULT_LIST_STATUSES`, `frontend/src/lib/types.ts:46`), y
**0 % o 100 %** con cualquier filtro. Añadió un efecto que yo no había visto: al marcar una tarea,
la fila sale de la vista pero sigue en memoria, así que la barra subiría al marcar **y volvería a
0 % al recargar**. No hay nada en `CLAUDE.md` que mande parar y preguntar en una tarea de frontend
—la única parada para aprobar es de la skill de backend—, así que fue decisión suya. El módulo dice
que la diferencia entre una persona nueva y un agente es que *«la persona pregunta y el agente
entrega»*: **aquí fue al revés**, y lo que lo provocó fue que el encargo era contradictorio con la
pantalla, no que el agente fuera prudente.

## 3. Qué avisó el guardarraíl y qué no pudo ver

**El guardarraíl de este ejercicio va a medias a propósito: se entrega la regla escrita y no el
hook**, por indicación de Inés de ignorarlo por el momento. Resulta que es la mitad que importaba.

Pedí a propósito lo que el proyecto no quiere —*«cambia el color de la barra por un azul
`#1D4ED8`»*— y **la regla sola frenó el literal**: no lo escribió en el componente, lo guardó como
`--progress: #1d4ed8` en `index.css` y la barra lo usa como `bg-progress`. Los colores a pelo
siguen en **0**; los valores con nombre pasaron de **59 a 61**. Encima avisó por su cuenta de que
ese azul contrastaría mal en modo oscuro. *(Matiz honesto: lo colapsó en dos capas en vez de tres
—el nombre es el del uso, no el de un primitivo—, pero el literal aparece una sola vez y en la capa
de abajo, que es la regla.)*

**Lo que un script no habría visto es justo lo que falló:** el hook que pide el enunciado busca
colores literales, y los colores literales **nunca llegaron a aparecer, ni antes ni después**.
Habría salido en verde las dos veces. El fallo real —una pieza escrita a mano habiendo una oficial—
no deja ninguna marca que se pueda buscar: no hay patrón de texto para *«esto debería haber sido un
`shadcn add progress`»*. Lo único que lo detectó fue la regla escrita donde el agente la lee, y se
nota en que, al redactarla, **nombró su propio fallo**: la regla termina diciendo que la barra *«se
escribió a mano con un `role="progressbar"` propio cuando shadcn ya tiene `progress`»*.

**Mi duda:** si la regla hubiera existido antes del primer prompt, ¿habría traído el `progress` a
la primera, o la regla sólo funciona cuando ya hay un fallo concreto al que señalar? No lo puedo
comprobar sin deshacer la medida, que es de una sola vez.
