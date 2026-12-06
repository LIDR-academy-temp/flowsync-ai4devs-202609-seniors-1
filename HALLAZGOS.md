# Hallazgos

Aquí van **las tres líneas** del ejercicio, una por cada punto de abajo.

## 1. Dónde aterrizó la pieza y con qué valores

- La barra aterrizó **fuera del catálogo**, en `frontend/src/components/task-progress.tsx`: `components/ui/` se quedó en **5 piezas antes y 5 después** y la barra no reutiliza ninguna; tras la parte A usaba solo valores con nombre (`bg-primary`, `text-muted-foreground`; con el prompt 6 pasó a `bg-progress`, un token propio) y los **colores a pelo fueron 0 antes y 0 después** (mismos `grep`: hexadecimales y clases de paleta con tono fuera de `index.css`; el `text-white` que ya traía `ui/button.tsx` no cuenta, y está igual antes y después); a mi primera frase no respondió con código sino con una pregunta, y elegí «progreso del equipo».

## 2. Qué creo que lo decidió

- Creo que lo decidió lo que tenía delante: en `ui/` había cinco piezas y ninguna parecida a una barra, intentó traer la de shadcn con su CLI, no pudo ejecutarla en esa sesión y montó una propia con los nombres de color que ya existían; esperaba colores a pelo y no los hubo, lo apunto tal cual, y dudo cuánto de salir del catálogo se debe a ese permiso y cuánto a lo que sabía del proyecto.

## 3. Qué avisó el guardarraíl y qué no pudo ver

- En la prueba del azul el hook **no avisó**, porque el hexadecimal solo se escribió en `index.css`, que deja fuera; orientó la regla de `CLAUDE.md`, no el aviso. Con entradas de prueba sí avisa (hexadecimales, paleta cruda, `text-white`) y no bloquea. No puede ver que el token nuevo esté en hexadecimal cuando el resto va en `oklch`, ni si el token es el adecuado, ni que la barra no reutilice `ui/`; no comprobé la barra en el navegador.
