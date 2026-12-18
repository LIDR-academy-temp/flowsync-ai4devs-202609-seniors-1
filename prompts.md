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

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code (modo auto activado)

```
Escribe la spec viva de lo que el sistema hace HOY en el vertical de cuentas y acceso de FlowSync: registro, inicio de sesión, sesión y perfil. Cubre las dos capas, backend (lo que pasa por la API) y frontend (lo que una persona ve y puede hacer en pantalla). No incluyas nada que no sea cuentas y acceso, aunque quieras ofrecerte a seguir con otra cosa.

Guárdala en docs/spec-viva/mb.md (crea la carpeta si no existe), no en el chat.

Formato obligatorio:
- Arriba, un "## Purpose" de una o dos frases.
- Debajo, "## Requirements" y, colgando de él, "### Requirement:" en los que el sistema SHALL hacer algo.
- Bajo cada requisito, al menos un "#### Scenario:" con dos viñetas: **WHEN** y **THEN**. No uses GIVEN: la precondición va dentro del WHEN.
- Escribe en castellano, salvo las mayúsculas de la RFC (SHALL, MUST…).

Reglas duras:
- Nada de secciones ADDED, MODIFIED ni REMOVED: esto no es un delta, es la verdad actual del sistema.
- Solo comportamiento observable desde fuera: en la API, la petición y la respuesta; en la pantalla, lo que se ve y se puede hacer. Ni un nombre de clase, de archivo ni de ruta de código.
- No modifiques ningún archivo del código. Solo crea docs/spec-viva/mb.md.
- Al terminar, dime cuántos requisitos has escrito, y nada más.
```

**Qué salió:** no funcionó como quería. Con el modo auto activado, además de la spec hizo commit, push, abrió un pull request y lanzó un subagente revisor, sin que se lo pidiera.

---

## Prompt 2

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code (modo auto desactivado)

```
Escribe la spec viva de lo que el sistema hace HOY en el vertical de cuentas y acceso de FlowSync: registro, inicio de sesión, sesión y perfil. Cubre las dos capas, backend (lo que pasa por la API) y frontend (lo que una persona ve y puede hacer en pantalla). No incluyas nada que no sea cuentas y acceso, aunque quieras ofrecerte a seguir con otra cosa.

Guárdala en docs/spec-viva/mb.md (crea la carpeta si no existe), no en el chat.

Formato obligatorio:
- Arriba, un "## Purpose" de una o dos frases.
- Debajo, "## Requirements" y, colgando de él, "### Requirement:" en los que el sistema SHALL hacer algo.
- Bajo cada requisito, al menos un "#### Scenario:" con dos viñetas: **WHEN** y **THEN**. No uses GIVEN: la precondición va dentro del WHEN.
- Escribe en castellano, salvo las mayúsculas de la RFC (SHALL, MUST…).

Reglas duras:
- Nada de secciones ADDED, MODIFIED ni REMOVED: esto no es un delta, es la verdad actual del sistema.
- Solo comportamiento observable desde fuera: en la API, la petición y la respuesta; en la pantalla, lo que se ve y se puede hacer. Ni un nombre de clase, de archivo ni de ruta de código.
- No modifiques ningún archivo del código. Solo crea docs/spec-viva/mb.md.
- No hagas commit, ni push, ni abras ningún pull request, ni lances subagentes. Para en cuanto el archivo esté escrito.
- Al terminar, dime cuántos requisitos has escrito, y nada más.
```

**Qué salió:** funcionó a la primera. Escribió 15 requisitos y se paró sin tocar git.
