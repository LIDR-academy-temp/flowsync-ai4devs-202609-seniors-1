# Prompts

Modelo y herramienta en todos: Sonnet 5.5, Claude Code.

## Prompt 1: terreno existente

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
in proponer nada todavía: dime en 3-5 líneas qué capacidades hay ya construidas en este proyecto y cómo es el modelo de datos actual, en lenguaje de producto. No modifiques ningún archivo.
```

**Qué salió:** solo existe la identidad (registro, login, perfil y logout). Nada de tareas ni equipos.

## Prompt 2: las cinco preguntas

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Partimos de esta idea: «Quiero que FlowSync sea una herramienta para que los equipos remotos sepan en qué está trabajando cada uno sin tener que hacer reuniones de sincronización. Algo tipo tareas compartidas pero más en tiempo real y menos rollo que Jira.» Antes de proponer nada, hazme las cinco preguntas que más reduzcan la incertidumbre sobre problema, usuarios y alcance. Una sola ronda. No bajes a modelo de datos ni a endpoints. No modifiques ningún archivo.
```

**Qué salió:** cinco preguntas, sin propuestas.

## Prompt 3: respuestas con la ficha (falló, lanzado dos veces)

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Responde a tus preguntas usando solo la ficha que pego debajo. Si algo no está, decide tú y márcalo como SUPUESTO. Todavía no propongas el alcance ni modifiques archivos.
```

**Qué salió:** la ficha no llegó a pegarse. El agente avisó en lugar de inventar las respuestas.

## Prompt 4: respuestas con la ficha (corregido)

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Lee en README.md la sección «El interrogatorio». Responde a tus cinco preguntas usando solo la ficha de hechos y la línea «Fuera del MVP» de esa sección. Si algo no está, decide tú y márcalo como SUPUESTO. Todavía no propongas el alcance ni modifiques archivos.
```

**Qué salió:** en lugar de pegar la ficha, le pedí que la leyera del repositorio. Tres supuestos declarados y una tensión señalada.

## Prompt 5: alcance

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Escribe en docs/prd/alcance-mvp-mb.md (crea la carpeta si no existe): primero el terreno que ya existe en 3-5 líneas, y después problema, usuarios, propuesta de valor, alcance y NO-alcance. Sé agresivo recortando y justifica cada exclusión diciendo qué hipótesis del producto no ayuda a validar. Sin tablas de base de datos, endpoints, arquitectura, casos de uso ni requisitos numerados. No toques ningún otro archivo. Al terminar, dime cuántas funcionalidades propones dentro.
```

**Qué salió:** 4 funcionalidades dentro y 14 exclusiones.

## Prompt 6: mi recorte

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Modifica solo docs/prd/alcance-mvp-mb.md. Toda tarea nace con responsable obligatorio: título y responsable son obligatorios. Añade al NO-alcance las tareas sin responsable, indicando que renunciamos a ver "qué está libre" y que no ayuda a validar la hipótesis de duplicidad. La fecha de vencimiento se mantiene porque la ficha la da por decidida. No cambies nada más.
```

**Qué salió:** responsable obligatorio y una exclusión nueva (15 en total).