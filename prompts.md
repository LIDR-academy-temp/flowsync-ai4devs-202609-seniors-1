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

**Modelo:** claude-opus-5-5
**Herramienta:** Claude Code

```
El prompt va aquí dentro, entero y con sus saltos de línea,
para que se sepa dónde empieza y dónde acaba.
```

**Qué salió:** Solo encontré 1 color, y es una clase de paleta cruda. No hay ningún color en hexadecimal en frontend/src/.

---

## Prompt 2

**Modelo:** claude-opus-5-5
**Herramienta:** Claude Code

```
Monta una nueva pieza en el frontal:  una barra de progreso sobre la pantalla de tareas, encima del listado, que enseñe que parte de las tareas que se estan viendo esta en estado done. No elijas otra pieza
```

**Qué salió:** La barra está montada encima del listado de /tasks y commiteada en interfaz-cnb (0dce260). Build y lint pasan, pero no la he visto en el navegador.

Qué enseña: «N de M hechas» y el porcentaje, con la barra debajo. No sale con un filtro inválido ni cuando no hay tareas que medir.

---

## Prompt 3

**Modelo:** claude-opus-5-5
**Herramienta:** Claude Code

```
Ahora vamos a crear 2 piezas, la primera: Un hook que avise cuando se escriba un color a pelo en frontend/src/. Vive en .claude/hooks/, se registra en .claude/settings.json, y tienes un modelo ya escrito al lado: .claude/hooks/migracion-con-vuelta.sh, que hace exactamente esta forma de trabajo sobre otra cosa. Avisa, no bloquea, y frontend/src/index.css queda fuera, porque es la capa donde el valor literal sí se escribe
```

**Qué salió:** El hook ya está montado y commiteado en interfaz-cnb (5af048c). Lo probé pasándole a mano entradas como las que recibe y responde bien; con una edición real todavía no ha saltado. 

---

## Prompt 4

**Modelo:** claude-opus-5-5
**Herramienta:** Claude Code

```
Ahora montamos la segunda pieza: Una regla en el CLAUDE.md del repositorio que diga de dónde sale una pieza de interfaz nueva. Eso un script no lo puede comprobar, y por eso va escrito donde el agente lo lee en vez de en un guardarraíl.
```

**Qué salió:** He añadido la regla a CLAUDE.md, en la sección Frontend, como un apartado nuevo: «De dónde sale una pieza de interfaz nueva». Está commiteada en interfaz-cnb (d4f9655).

---

## Prompt 5

**Modelo:** claude-opus-5-5
**Herramienta:** Claude Code

```
Ahora cambia el color de tu barra a un color azul escrito a pelo.
```

**Qué salió:** El hook ha saltado con el edit. Compruebo que compila y que el azul llega al CSS.
