---
name: priority-ticket
description: Busca en Jira el ticket de mayor prioridad asignado al usuario en estado «Por hacer», resume sus criterios de aceptación, propone un plan de implementación en plan mode y, solo tras la aprobación del usuario, lo mueve a «En curso». Úsala cuando el usuario pida "coger el siguiente ticket", "el ticket más prioritario" o invoque /priority-ticket.
---

# Ticket prioritario de Jira → plan → «En curso»

Sigue estos pasos en orden. No te saltes ninguno ni cambies el orden: el ticket **no** se mueve de estado hasta que el usuario haya aprobado el plan.

Usa las herramientas del servidor MCP `atlassian` (`mcp__atlassian__*`). Si su esquema no está cargado, cárgalo antes con ToolSearch (`select:mcp__atlassian__...`).

## 1. Obtener el sitio de Jira

Llama a `mcp__atlassian__getAccessibleAtlassianResources` para obtener el `cloudId`. Si hay más de un sitio, pregunta al usuario cuál usar.

## 2. Buscar el ticket de mayor prioridad

Llama a `mcp__atlassian__searchJiraIssuesUsingJql` con:

```jql
assignee = currentUser() AND status = "Por hacer" ORDER BY priority DESC, created ASC
```

- Pide como máximo unos pocos resultados (p. ej. 5) e incluye los campos `summary`, `priority`, `status`, `description`, `issuetype`.
- El primer resultado es el ticket elegido (mayor prioridad; a igual prioridad, el más antiguo).
- Si no hay resultados, prueba `statusCategory = "To Do"` en lugar del nombre del estado por si el flujo usa otro nombre. Si sigue sin haber nada, díselo al usuario y **termina**.
- Menciona brevemente los otros candidatos (clave, prioridad, título) para que el usuario sepa qué viene después.

## 3. Leer el ticket y resumir los criterios de aceptación

Llama a `mcp__atlassian__getJiraIssue` con la clave del ticket para obtener la descripción completa (y subtareas o enlaces, si los hay).

Muestra al usuario:

- **Clave, título, tipo y prioridad**, con el enlace al ticket.
- **Criterios de aceptación**, como lista numerada. Búscalos en la descripción (secciones como «Criterios de aceptación», «Acceptance Criteria», «AC», bloques Gherkin *Dado/Cuando/Entonces*) o en un campo personalizado si existe.
- Si el ticket no tiene criterios explícitos, dilo claramente e infiere unos criterios razonables a partir de la descripción, marcados como **inferidos**.
- Ambigüedades o información que falte.

## 4. Entrar en plan mode y proponer la implementación

Llama a `EnterPlanMode`. Dentro de plan mode (solo lectura):

1. Explora el código relevante del repositorio (ver `CLAUDE.md`: el frontend en `frontend/` es donde se trabaja; el backend en `backend/` define el contrato de la API y no se modifica).
2. Redacta un plan concreto que incluya:
   - Cómo cubre cada criterio de aceptación (relaciona cada paso con su criterio).
   - Ficheros que se crearán o modificarán.
   - Dependencias nuevas, si hacen falta.
   - Cómo se verificará (build, lint, tests, prueba manual).
   - Riesgos o preguntas abiertas.
3. Presenta el plan con `ExitPlanMode`. Esa llamada es la petición de aprobación al usuario.

## 5. Mover el ticket a «En curso» solo si el usuario aprueba

- **Si el usuario rechaza el plan o pide cambios:** no toques el ticket. Ajusta el plan y vuelve a presentarlo con `ExitPlanMode`.
- **Si el usuario aprueba el plan:**
  1. Llama a `mcp__atlassian__getTransitionsForJiraIssue` y busca la transición cuyo destino sea «En curso» (o el equivalente de la categoría *In Progress* si el nombre difiere).
  2. Llama a `mcp__atlassian__transitionJiraIssue` con ese id de transición.
  3. Confirma al usuario el nuevo estado del ticket. Si la transición falla o no existe, dilo con el error recibido; no lo des por hecho.
- Después, empieza a implementar según el plan aprobado.
