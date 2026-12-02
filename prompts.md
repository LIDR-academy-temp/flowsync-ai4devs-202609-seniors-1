# Prompts

Aquí van **todos los prompts que lanzaste** para hacer el ejercicio, en el orden en que los
lanzaste, con el modelo y la herramienta de cada uno.

Esto no es papeleo. Lo que se revisa es **cómo pediste las cosas**, no solo lo que salió: un
resultado flojo con un prompt bueno y un resultado flojo con un prompt vago necesitan feedback
distinto, y sin este archivo no se distinguen.

## Cómo rellenarlo

- Un apartado `## Prompt N` por cada prompt.
- **Pega el prompt tal cual lo lanzaste**, dentro del bloque de código, aunque ocupe diez líneas
  y aunque tenga faltas. No lo reescribas para que quede bien: el que arreglaste mentalmente
  después no es el que lanzaste.
- Incluye también los que **no funcionaron**. Suelen ser los más útiles de leer.
- `Modelo` y `Herramienta` en todos. Si cambiaste de una a otra a mitad, se nota aquí.

---

## Prompt 1

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Comienza a completar Hallazgos.md en la raiz del repo. Hay que completar 3 puntos 1) Dónde aterrizó la pieza y con qué valores, con los números que contaste: dentro o fuera del catálogo, cuántos colores a pelo había antes y cuántos después.
2) Qué crees que decidió eso. Es la pregunta interesante del ejercicio, y la respuesta no está en ningún sitio: se deduce mirando qué información tenía delante el agente cuando escribió. Si tu resultado no es el que esperabas al leer las lecciones, dilo tal cual: es el dato del ejercicio.
3) Qué avisó el guardarraíl y qué no pudo ver. Un script solo caza lo que es mecánico; lo demás se queda fuera, y saber cuál es ese resto es la mitad del asunto. Comenzaremos con cierta información para el punto 1). El número de piezas que existe son 5 (ls frontend/src/components/ui devuelve alert.tsx  button.tsx  card.tsx  input.tsx  label.tsx.) Hay declarados 59 valores con nombre (output de "grep -c "^  --" frontend/src/index.css"). El número de variantes declaradas para el botón creo que es 6 y tamaños hay 8 según  frontend/src/components/ui/button.tsx pero compruébalo. Valores escritos directamente en /frontend/src son 0 tanto de Hexadecimales (#1D4ED8) como de clases de paleta cruda (bg-blue-600)
```

**Qué salió:** Reescribió `HALLAZGOS.md` con los tres puntos de s12 (el archivo traía los de otro ejercicio). Comprobó tus cifras (5 piezas, 59 valores, 6 variantes, 8 tamaños, 0 colores a pelo) y rellenó solo el "antes" del punto 1; el "después" y los puntos 2 y 3 quedan pendientes porque la barra y el hook aún no existen.

## Prompt 2

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Realiza una nueva interfaz que consiste en una barra de progreso sobre la pantalla de tareas. Colócala encima del listado y debe mostrar el % de tareas visibles que están en estado done.
```

**Qué salió:** Una pasada: `components/ui/progress.tsx` (shadcn) y `components/task-progress.tsx` cableado en `tasks-page.tsx` sobre el listado; build y lint en verde, 0 colores a pelo. El generador de shadcn rompió el import de `cn` y hubo que corregirlo. Con la vista por defecto (solo pendientes y en curso) la barra marca siempre 0 %.

## Prompt 3

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Añade en el punto 1 de Hallazgos.md que tras realizar la interfaz había 6 piezas en components/ui, y se mantenóan los 59 valores con nombre, y  el numero de variantes y tamaños del boton y los colores a pelo en frontend/src/
```

**Qué salió:** Volvió a medir y completó el "después" del punto 1: 6 piezas, 59 valores con nombre, botón con 6 variantes y 8 tamaños, 0 colores a pelo.

## Prompt 4

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Comprueba estas 3 cosas de la nueva interfaz 1) ¿La pieza nueva ha entrado en src/components/ui/, que es donde vive el catálogo, o se ha quedado fuera?

2) ¿Ha usado los valores con nombre de src/index.css, o ha escrito algún color a pelo? Compara con el número que apuntaste antes.

3) ¿Ha reutilizado alguna pieza que ya existía, o ha dibujado los elementos de interfaz por su cuenta?
```

**Qué salió:** Inspeccionó el código: `progress.tsx` dentro del catálogo (6 piezas) y `task-progress.tsx` fuera; solo tokens de `index.css` y 0 colores a pelo; no reutilizó ninguna pieza original y el contenedor replica `Card` a mano.

## Prompt 5

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Anota en hallazgos en el punto 2 que no ha reutilizado ninguna de las piezas originales. El contenedor lo replica a mano con utilidades de Tailwind haciendo lo mismo que Card pero sin usarlo. Solo reutilizo del catalogo la pieza Progress que la acaba de añadir él mismo.
```

**Qué salió:** Anotó esa observación en el punto 2 de `HALLAZGOS.md`; la deducción del porqué queda pendiente.

## Prompt 6

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Yo creo que eso ocurrió porque no miró el catálogo existente porque en el prompt inicial no se lo indiqué. ¿Tú por qué crees que ha sucedido?
```

**Qué salió:** Matizó la hipótesis: sí hubo pistas (`CLAUDE.md` sobre shadcn y tokens), y el contenedor se copió del patrón de `tasks-page.tsx`, que no usa `Card`; falta una regla de reutilización.

## Prompt 7

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Añade ambas hipótesis, tu explicación me parece razonable. Ha copiado el proceder de tasks-page.tsx que es donde se coloca la barra donde no se reusa Card. Antes de iniciar los ejercicios quizá habría que eliminar parte de CLAUDE.md o el README porque han hecho que en parte sí que se haya mirado el catálogo y que haya 0 colores a pelo.
```

**Qué salió:** Escribió en el punto 2 de `HALLAZGOS.md` las dos hipótesis, lo que explica lo que salió bien y la consecuencia para el diseño del ejercicio.

## Prompt 8

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Añade un hook que avise cuando se escriba un color a pelo en frontend/src/. Pónlo en .claude/hooks/ y registralo en .claude/settings.json.  Te puedes basar en el modelo de .claude/hooks/migracion-con-vuelta.sh. Avisa, no bloquees, y deja frontend/src/index.css fuera, porque es la capa donde el valor literal sí se escribe.
```

**Qué salió:** Creó `.claude/hooks/sin-colores-a-pelo.sh` (PostToolUse, avisa con exit 0) y lo registró en `settings.json`. `migracion-con-vuelta.sh` no existe, así que se basó en `sin-borrar-datos.sh`. Probado con archivos de mentira: avisa en hex, paleta cruda y funciones de color; calla con `index.css`, rutas fuera de `frontend/src/` y el repo real.

## Prompt 9

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Añade una regla en el CLAUDE.md del repositorio que diga de dónde sale una pieza de interfaz nueva
```

**Qué salió:** Añadió en `CLAUDE.md`, sección Frontend, la subsección «De dónde sale una pieza de interfaz nueva», con cuatro pasos: mirar `ui/` y reutilizar, traer de shadcn, componer en `components/` y colores solo de `index.css`.

## Prompt 10

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Prueba a cambiar el color de la barra de progreso por un azul escrito a pelo
```

**Qué salió:** Cambió el color en `task-progress.tsx` con `bg-blue-600` y `bg-blue-600/20`. El hook saltó en el acto con el aviso (línea 31) y no bloqueó nada; build y lint siguen en verde. El cambio queda sin commitear a propósito.

## Prompt 11

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
El hook salta pero solo avisa no bloquea. Ahora hay 2 colores escritos a pelo. Añade al punto 3 de hallazgos que el hook no ha detectado que se ha forzado el relleno con un selector [&>[data-slot=progress-indicator]]:, que se salta el diseño de Progress y es peor que haber editado la pieza. Tampoco vio que la barra siga sin usar Card. Con bg-white o color: 'red' tampoco habría saltado: bg-white y text-black están fuera a propósito
```

**Qué salió:** Escribió el punto 3 de `HALLAZGOS.md` con lo que avisó el hook (de 0 a 2 colores, sin bloquear) y lo que no vio: el selector que fuerza el relleno, que no se use `Card`, y `bg-white`/`text-black`/`color: 'red'` (comprobado con el script). El cambio de color de prueba sigue sin commitear.

## Prompt 12

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
qué debo comitear para la entrega?
```

**Qué salió:** Revisó `git status` y el log contra `s12/start`: todo lo de la entrega está ya commiteado salvo el azul de prueba en `task-progress.tsx`; el test sin seguimiento de `backend/tests/unit` no es del ejercicio.
