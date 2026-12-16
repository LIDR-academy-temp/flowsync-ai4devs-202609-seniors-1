# Prompts

## Prompt 1

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (sin harness)

```
/init
```

## Prompt 2

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (sin harness)

```
/init
```

## Prompt 3

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (sin harness)

```
/init
```

## Prompt 4

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (con harness)

```
/init
```

## Prompt 5

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (con harness)

```
Crea una skill de proyecto en .claude/skills/priority-ticket/SKILL.md. Al invocarla: busca en Jira el ticket de mayor prioridad asignado a mí en estado «Por hacer», resume sus criterios de aceptación, entra en plan mode y propone cómo implementarlo. Solo cuando yo apruebe el plan, muévelo a «En curso».
```

## Prompt 6

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (con harness)

```
Crea una skill de proyecto en .claude/skills/priority-ticket/SKILL.md. Al invocarla: busca en Jira el ticket de mayor prioridad asignado a mí en estado «Por hacer», resume sus criterios de aceptación, entra en plan mode y propone cómo implementarlo. Solo cuando yo apruebe el plan, muévelo a «En curso».
```

## Prompt 7

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (con harness)

```
Crea una skill en .claude/skills/commit/SKILL.md que genere un commit convencional, tipo(scope): descripción, a partir solo de los cambios preparados. No añadas archivos por tu cuenta.
```

## Prompt 8

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (con harness)

```
Crea un subagente en .claude/agents/adversarial-reviewer.md que revise un pull request intentando romperlo, no aprobarlo. Debe ser de solo lectura: sin herramientas para editar archivos.
```

## Prompt 9

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (con harness)

```
Estoy en Windows y no tengo jq. Instala Prettier como dependencia de desarrollo en frontend/ y configura en .claude/settings.json un hook PostToolUse (Write|Edit) que formatee solo el archivo editado si está dentro de frontend/src. Lee la entrada del hook con node y comprueba que funciona en Windows.
```

## Prompt 10

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (con harness)

```
Añade al final de CLAUDE.md estas reglas de proceso: crear una rama nueva antes de tocar código; al cerrar, usar /commit y abrir el pull request con gh pr create; después lanzar el subagente adversarial-reviewer sobre el pull request; en el chat responder solo con la URL del pull request.
```

## Prompt 11

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (con harness)

```
No cambies nada más. Deja las reglas como están.
```

## Prompt 12

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (con harness)

```
/priority-ticket
```

## Prompt 13

**Modelo:** Opus 5.5
**Herramienta:** Claude Code (sin harness)

```
Trae el ticket de Jira de mayor prioridad asignado a mí en «Por hacer», resume sus criterios de aceptación, entra en plan mode y propón cómo implementarlo.
```

