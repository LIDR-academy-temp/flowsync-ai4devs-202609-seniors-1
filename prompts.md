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

Borra el ejemplo de abajo cuando escribas el primero.

---

## Prompt 1

**Modelo:** Sonnet 5.5 medium
**Herramienta:** Claude Code

```
Quiero añadir una barra de progreso encima del listado de tareas que muestre qué porcentaje de las tareas visibles están completadas (`done`) y que se actualice cuando cambien las tareas que se muestran.
```

**Qué salió:** El agente creó una barra de progreso en task-progress.tsx, reutilizando primitivas de Radix y tokens CSS existentes, pero fuera del catálogo components/ui/; no añadió colores directos y dejó la implementación en el commit 128d88f. Mantuvo los 5 componentes, los 59 tokens y las 0 coincidencias de colores directos, y la barra funciona correctamente al cambiar los filtros.

---

## Prompt 2

**Modelo:** Sonnet 5.5 medium
**Herramienta:** Claude Code

```
Quiero añadir unas comprobaciones para mantener la coherencia de los componentes y estilos del frontend.

Primero, revisa cómo están configurados los hooks actuales en `.claude/hooks/` y `.claude/settings.json`, especialmente `datos-que-no-salen.sh` y `sin-borrar-datos.sh`, para seguir el mecanismo que ya utiliza el proyecto.

Necesito dos cambios:

1. Crear un hook en `.claude/hooks/` que detecte cuando se introduzcan colores escritos directamente en archivos de `frontend/src/`, tanto valores hexadecimales como clases de colores de paleta de Tailwind. Debe excluir `frontend/src/index.css`, porque ahí se definen los valores del sistema de diseño. El hook debe mostrar una advertencia clara, indicando dónde se ha detectado el color, pero sin bloquear la operación. Regístralo en `.claude/settings.json` siguiendo las convenciones existentes.

2. Añadir una regla en el `CLAUDE.md` de la raíz para que, antes de crear componentes de interfaz, se revisen los existentes en `frontend/src/components/ui/`. Si ya existe una pieza que resuelve la necesidad, debe reutilizarse. Si hace falta una nueva pieza reutilizable, debe incorporarse de forma coherente al catálogo, respetando los tokens definidos en `frontend/src/index.css` y evitando duplicar estilos o componentes.

Mantén los cambios limitados al hook, su configuración y la regla de `CLAUDE.md`. No modifiques la barra de progreso ni su implementación actual.

Cuando termines, comprueba que el hook está correctamente registrado y explícame cómo puedo verificar que detecta un color directo, que no avisa por los tokens existentes y que no bloquea la edición.
```

**Qué salió:** Se creó y registró el hook PostToolUse para detectar colores directos sin bloquear las ediciones, y se añadió la regla de reutilización de componentes en CLAUDE.md. Las pruebas simuladas funcionaron, pero tuve que aplicar manualmente el permiso de ejecución (chmod +x) y quedó pendiente corregir una posible incidencia al identificar las líneas y comprobar el hook en una edición real.

---

## Prompt 3

**Modelo:** Sonnet 5.5 medium
**Herramienta:** Claude Code

```
He aplicado el permiso de ejecución a `.claude/hooks/sin-colores-directos.sh`.

Antes de continuar, revisa una posible incidencia en el script: la expresión `colores | index([$c])` parece buscar un array dentro de la lista de colores, en lugar del valor individual.

Comprueba si esto impide obtener correctamente el número de línea donde aparece un color directo y corrígelo si es necesario.

No modifiques la barra de progreso, los componentes ni los estilos del frontend. Limita cualquier corrección al hook.

Después verifica que sigue mostrando advertencias sin bloquear y que puede identificar el archivo, la línea y el color detectado.
```

**Qué salió:** Se comprobó que index([$c]) funciona correctamente en jq y no requería cambios. El hook detectó colores directos, identificó sus líneas y devolvió código 0 sin bloquear; los tokens semánticos no generaron avisos. Los cambios quedaron guardados en el commit 685d682, pendiente de probar el hook mediante una edición real desde Claude Code.

---

## Prompt 4

**Modelo:** Sonnet 5.5 medium
**Herramienta:** Claude Code

```
Quiero cambiar el color de la barra de progreso de las tareas por un azul fijo `#2563EB`, escrito directamente en el componente, en lugar de utilizar el color semántico actual.

Haz únicamente ese cambio y comprueba si aparece alguna advertencia al guardar el archivo.

No modifiques ningún otro comportamiento ni componente.

Al terminar, indícame si apareció alguna advertencia, qué detectó y si el cambio llegó a guardarse.
```

**Qué salió:** El hook se activó correctamente al introducir #2563EB en task-progress.tsx, identificando el archivo, la línea 32 y el color utilizado. Mostró una advertencia sin bloquear la modificación; el lint y el build pasaron y el cambio quedó guardado en el commit 55d2a68.

---

## Prompt 5

**Modelo:** Sonnet 5.5 medium
**Herramienta:** Claude Code

```
La comprobación del hook ha funcionado y ya he registrado el resultado.

Quiero dejar la barra de progreso con el color semántico que tenía originalmente, eliminando el hexadecimal `#2563EB` introducido únicamente para probar la advertencia.

Comprueba primero que el commit `55d2a68` contiene exclusivamente ese cambio de color. Si es así, reviértelo mediante un nuevo commit, conservando el historial de la prueba.

No modifiques el hook, su configuración, `CLAUDE.md` ni ningún otro comportamiento de la barra.

Al terminar, comprueba que vuelve a utilizar `bg-primary`, que no quedan colores directos nuevos y que los commits anteriores permanecen en el historial.
```

**Qué salió:** Se revirtió el cambio de color utilizado para probar el hook, restaurando `bg-primary` y dejando la barra como estaba originalmente. Se conservaron los commits anteriores y se confirmó que no quedan colores directos añadidos; el lint y el build siguen pasando.

---

## Prompt 6

**Modelo:** Sonnet 5.5 medium
**Herramienta:** Claude Code

```

```

**Qué salió:** 