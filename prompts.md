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

**Modelo:** Opus 5.5
**Herramienta:** Claude Code

```
Añade una barra de progreso encima del listado en la pantalla de tareas que muestre qué parte de las tareas que se están viendo está en estado done.
```

**Qué salió:** antes de escribir código, el agente se paró a preguntar. Pidiendo exactamente lo que
decía el prompt, la barra marcaría siempre 0 % o 100 %: la vista por defecto deja fuera las
hechas a propósito y cada filtro enseña un solo estado. La pregunta fue: «¿Sobre qué conjunto calculo
el progreso?», con tres opciones:

1. **Ámbito de la vista** (la que recomendaba): en la vista por defecto, hechas / (pendientes + en
   curso + hechas), con una consulta extra a `?status=done`, y sin barra cuando hay un filtro de
   estado.
2. **Literal, lo visible**: hechas / lo que se pinta en la lista. En la práctica, 0 % o 100 %.
3. **Todo el equipo siempre**: hechas / total, igual en todas las vistas.

Elegí la 1. Con eso implementó la barra (componente `TaskProgress` y el `Progress` de shadcn), que
avanza en el acto al marcar una tarea como hecha y retrocede si el cambio falla. De paso arregló un
fallo que ya existía: al marcar como hecha la última tarea abierta, la pantalla se quedaba para siempre
en «Comprobando si hay tareas hechas…». La CLI de shadcn instaló por error el paquete de npm `cn`;
el agente lo quitó y corrigió el import. Lo probó en el navegador (15 de 40 → 37 %; tras marcar
una, 16 de 40 → 40 %; con el filtro «Hecho» la barra no aparece) y lo commiteó (`2428410`).
