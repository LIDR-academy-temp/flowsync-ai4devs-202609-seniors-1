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

**Modelo:** Sonnet 5.6
**Herramienta:** Claude Code

```
Anade una barra de progreso sobre la pantalla de tareas, encima del listado mostrando la cantida de tareas que se estan viendo estan en estado done con respecto al total de tareas listadas
```

**Qué salió:** antes de implementar preguntó qué debía medir la barra, porque sobre lo visible solo podía marcar 0 % o 100 %; se eligió medir las hechas sobre todas las tareas del equipo.

## Prompt 2

**Modelo:** Sonnet 5.6
**Herramienta:** Claude Code

```
Implementa lo siguiente:
Un hook que avise cuando se escriba un color a pelo en frontend/src/. Vive en .claude/hooks/, se registra en .claude/settings.json, y tienes un modelo ya escrito al lado: .claude/hooks/migracion-con-vuelta.sh, que hace exactamente esta forma de trabajo sobre otra cosa. Avisa, no bloquea, y frontend/src/index.css queda fuera, porque es la capa donde el valor literal sí se escribe.

Anade una regla en el CLAUDE.md del repositorio para que cada nueva pieza unitaria y reusable se construya en su propio archivo en src/frontend/src/components/ui, luego se utilizara en las diferentes capas de componentes y paginas

Anade este prompt al achivo prompts.md
```

**Qué salió:** el hook `color-a-pelo.sh` y la regla en `CLAUDE.md`. El modelo citado, `migracion-con-vuelta.sh`, no existe en el repositorio, así que se siguió el estilo de los otros hooks; la ruta `src/frontend/...` se escribió como `frontend/src/components/ui/`, que es la real.

## Prompt 3

**Modelo:** Sonnet 5.6
**Herramienta:** Claude Code

```
cambie el color de tu barra por un azul escrito a pelo, anade el promt a prompts.md
```

**Qué salió:** el relleno de la barra de progreso pasó de `bg-primary` a `bg-[#2563eb]`. El hook `color-a-pelo.sh` avisó al editar, sin bloquear, y el literal se dejó porque era lo pedido.
