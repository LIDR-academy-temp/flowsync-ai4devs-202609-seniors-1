# Revisión adversarial del ejercicio

Revisión de solo lectura ejecutada con un subagente de Codex siguiendo el Prompt 9 y las instrucciones de `.claude/agents/adversarial-reviewer.md`. Esta sesión no lanzó Claude Sonnet. No hay una especificación de OpenSpec para la barra ni para el guardarraíl, así que los contrastes usan el README del ejercicio y las instrucciones del repositorio.

## Hallazgos

### Alto — Falta el prompt literal de la Parte A

`prompts.md:66-85` contiene un borrador posterior marcado como no ejecutado, no el prompt de una frase usado para pedir la barra. El README exige conservar el prompt literal y verificar que no dio pistas y que se hizo una sola pasada (`README.md:135`, `README.md:142-144`, `README.md:188`, `README.md:212`). Al revisar la entrega no se puede comprobar cómo se pidió la pieza, que es el dato central del ejercicio.

### Medio — La barra actual incumple la regla nueva para piezas de interfaz

La barra dibuja su estructura con `section` y `div` en `frontend/src/components/task-progress.tsx:9-30`, fuera de las piezas compartidas. La regla de `CLAUDE.md:149` exige componer piezas nuevas desde `frontend/src/components/ui/` o añadir allí una base adecuada con shadcn. El hallazgo queda reflejado en `HALLAZGOS.md:14-20`; la regla se añadió después de crear la barra, por lo que el árbol actual presenta ambas cosas en conflicto.

### Medio — El hook no detecta todas las formas de color literal

El patrón de `.claude/hooks/avisa-colores-crudos.sh:34-35` reconoce códigos hexadecimales y algunas clases de paleta Tailwind, pero no `rgb()` ni `hsl()`. Si se escribe, por ejemplo, `style={{ color: 'rgb(0, 0, 255)' }}` en un archivo de `frontend/src/`, el hook se ejecuta y no avisa, aunque el README pide detectar colores escritos a pelo (`README.md:156`). `HALLAZGOS.md:26` reconoce esta limitación.

### Medio — Un error al cargar tareas puede mostrar un progreso engañoso

Cuando falla la carga, `frontend/src/pages/tasks-page.tsx:98-113` asigna una lista vacía y muestra el error. Después, `:213-215` produce `visibleTasks = []` y `:298-303` renderiza la barra porque la lista está definida y el filtro no es inválido. Si la API falla, la pantalla muestra el error junto con un progreso de 0 de 0 como si la vista se hubiera cargado correctamente.

### Medio — La prueba no verifica el hook dentro del flujo real de Claude

La configuración registra el hook en `PostToolUse` para `Write|Edit` (`.claude/settings.json:32-47`), pero el registro de la prueba dice que se simuló el evento ejecutando el script directamente (`prompts.md:132-143`). Esto verifica el script, pero no que Claude entregue la ruta con la forma esperada ni que la configuración lo invoque tras una edición real; la integración queda sin verificar frente al requisito de probarlo pidiendo el cambio (`README.md:159`).
